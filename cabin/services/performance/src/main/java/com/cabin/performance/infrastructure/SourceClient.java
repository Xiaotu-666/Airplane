package com.cabin.performance.infrastructure;

import com.cabin.performance.application.CalculationException;
import com.cabin.performance.application.SnapshotStore.InputSnapshot;
import com.cabin.performance.domain.PerformanceCalculator;
import com.cabin.performance.domain.PerformanceCalculator.Attendance;
import com.cabin.performance.domain.PerformanceCalculator.Employee;
import com.cabin.performance.domain.PerformanceCalculator.Event;
import com.cabin.performance.domain.PerformanceCalculator.Qualification;
import com.cabin.performance.domain.PerformanceCalculator.SourceType;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.context.annotation.Conditional;
import org.springframework.http.HttpMethod;
import org.springframework.http.MediaType;
import org.springframework.http.client.JdkClientHttpRequestFactory;
import org.springframework.stereotype.Component;
import org.springframework.web.client.RestClient;
import org.springframework.web.client.RestClientException;
import org.springframework.web.client.RestClientResponseException;
import tools.jackson.core.JacksonException;
import tools.jackson.databind.JsonNode;
import tools.jackson.databind.ObjectMapper;

import java.math.BigDecimal;
import java.net.http.HttpClient;
import java.security.MessageDigest;
import java.security.NoSuchAlgorithmException;
import java.time.Duration;
import java.time.LocalDate;
import java.time.YearMonth;
import java.time.format.DateTimeParseException;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.HexFormat;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;
import java.util.TreeMap;

/** The two sources use independent snapshot IDs and a common employee-level paging contract. */
@Component
@Conditional(RemoteSourcesEnabled.class)
public class SourceClient {
    public record EmployeeRef(String employeeId, String baseId, String teamId, Qualification qualification) {}
    public record Source(String snapshotId, String sourceVersion, String hash, int count, String watermarks) {}
    public record EventRevision(String revisionId, String ruleId, String ruleVersion, String appealId, String category) {}
    public record Input(InputSnapshot snapshot, Source personnel, Source event, Map<String, String> teams,
                        Map<String, String> attendanceRevisions, Map<String, EventRevision> eventRevisions) {}

    private static final int PAGE_SIZE = 100;
    private static final String VERSIONS = "/internal/v1/input-versions?period_id={period}&scope_type={type}&scope_id={id}";
    private final RestClient.Builder builder;
    private final ObjectMapper json;
    private final HttpClient http;
    private final SourceLoadBalancer loadBalancer;
    private final String personnelService;
    private final String eventService;

    public SourceClient(SourceLoadBalancer loadBalancer, ObjectMapper json,
                        @Value("${performance.sources.personnel-service}") String personnelService,
                        @Value("${performance.sources.event-service}") String eventService,
                        @Value("${performance.sources.token}") String token) {
        if (token.isBlank() || personnelService.isBlank() || eventService.isBlank()) {
            throw new IllegalArgumentException("人员、事件服务名和绩效服务凭据不能为空");
        }
        this.json = json;
        this.loadBalancer = loadBalancer;
        this.personnelService = personnelService;
        this.eventService = eventService;
        this.http = HttpClient.newBuilder().connectTimeout(Duration.ofSeconds(2))
                .version(HttpClient.Version.HTTP_1_1).build();
        this.builder = RestClient.builder()
                .defaultHeaders(headers -> headers.setBearerAuth(token))
                .defaultHeader("X-Service-Name", "performance");
    }

    private String resolve(String service) {
        return loadBalancer.resolve(service);
    }

    public List<EmployeeRef> employees(String traceId, String periodId) {
        // Monthly snapshots exclude employees who had not joined by the end of the period.
        String path = "/internal/v1/employee-references";
        JsonNode response = periodId == null
                ? request(resolve(personnelService), traceId, deadline(), null, null, path)
                : request(resolve(personnelService), traceId, deadline(), null, null, path + "?period_id={period}", periodId);
        return List.copyOf(roster(items(response)).values());
    }

    public Input fetch(String taskId, String operatorId, String periodId, String scopeType, String scopeId,
                       String ruleSetVersion, String traceId) {
        if (!"BASE".equals(scopeType) && !("ALL".equals(scopeType) && "CO-SIM".equals(scopeId))) {
            throw invalid("快照请求必须指定完整基地或全公司");
        }
        long deadline = deadline();
        Map<String, String> body = Map.of("task_id", taskId, "operator_id", operatorId, "period_id", periodId,
                "scope_type", scopeType, "scope_id", scopeId, "rule_set_version", ruleSetVersion);
        // Pin each immutable snapshot to one service instance for creation and all subsequent pages.
        String personnelUrl = resolve(personnelService);
        String eventUrl = resolve(eventService);
        Source personnel = create(personnelUrl, "personnel", body, traceId, deadline);
        Source event = create(eventUrl, "event", body, traceId, deadline);
        List<JsonNode> people = pages(personnelUrl, "personnel", personnel, traceId, deadline);
        List<JsonNode> eventRows = pages(eventUrl, "event", event, traceId, deadline);
        Map<String, EmployeeRef> roster = roster(people);
        if (roster.isEmpty() || !roster.equals(roster(eventRows))) {
            throw invalid("人员和事件快照的员工、基地、队别或资格不一致");
        }
        if ("BASE".equals(scopeType) && roster.values().stream().anyMatch(p -> !scopeId.equals(p.baseId()))) {
            throw invalid("快照中包含其他基地的员工");
        }
        YearMonth period = YearMonth.parse(periodId);
        List<Employee> employees = new ArrayList<>(roster.size());
        Map<String, String> teams = new LinkedHashMap<>();
        for (EmployeeRef ref : roster.values()) {
            employees.add(new Employee(ref.employeeId(), ref.baseId(), ref.qualification()));
            teams.put(ref.employeeId(), ref.teamId());
        }
        List<Attendance> attendance = new ArrayList<>();
        Map<String, String> attendanceRevisions = new HashMap<>();
        for (JsonNode person : people) {
            readAttendance(person, period, attendance, attendanceRevisions);
        }
        List<Event> events = new ArrayList<>();
        Map<String, EventRevision> eventRevisions = new HashMap<>();
        for (JsonNode row : eventRows) {
            String employeeId = text(row, "employee_id");
            JsonNode entries = row.path("events");
            if (!entries.isArray()) {
                throw invalid("员工事件清单缺失");
            }
            for (JsonNode entry : entries) {
                events.add(readEvent(entry, employeeId, period, eventRevisions));
            }
        }
        var snapshot = new InputSnapshot(taskId, periodId, scopeType, scopeId, personnel.sourceVersion(),
                event.sourceVersion(), List.copyOf(employees), List.copyOf(attendance), List.copyOf(events));
        return new Input(snapshot, personnel, event, Map.copyOf(teams), Map.copyOf(attendanceRevisions),
                Map.copyOf(eventRevisions));
    }

    public void verify(String periodId, String scopeType, String scopeId, String personnelVersion,
                       String eventVersion, String traceId) {
        long deadline = deadline();
        JsonNode people = request(resolve(personnelService), traceId, deadline, null, null, VERSIONS, periodId, scopeType, scopeId);
        JsonNode events = request(resolve(eventService), traceId, deadline, null, null, VERSIONS, periodId, scopeType, scopeId);
        if (!periodId.equals(text(people, "period_id")) || !periodId.equals(text(events, "period_id"))) {
            throw invalid("来源版本响应的考核月不匹配");
        }
        String peopleRevision = text(people, "source_version");
        String eventRevision = text(events, "source_version");
        if (!personnelVersion.equals(peopleRevision) || !eventVersion.equals(eventRevision)) {
            throw new CalculationException(409, "SOURCE_STALE", "人员或事件来源版本已变化，请重新核算");
        }
    }

    private Source create(String url, String service, Map<String, String> body, String trace, long deadline) {
        String key = body.get("task_id") + "-" + service;
        JsonNode response = request(url, trace, deadline, key, body, "/internal/v1/" + service + "-snapshots");
        String hash = text(response, "hash");
        String version = text(response, "source_version");
        if (!hash.matches("[0-9a-fA-F]{64}") || version.length() > 128) {
            throw invalid("快照摘要或版本格式无效");
        }
        JsonNode watermarks = response.get("watermarks");
        if (watermarks != null && !watermarks.isObject()) {
            throw invalid("快照水位格式无效");
        }
        return new Source(text(response, "snapshot_id"), version, hash, number(response, "count"),
                watermarks == null ? null : json.writeValueAsString(watermarks));
    }

    private List<JsonNode> pages(String url, String service, Source source, String trace, long deadline) {
        List<JsonNode> all = new ArrayList<>();
        String path = "/internal/v1/" + service + "-snapshots/{id}?page={page}&page_size=" + PAGE_SIZE;
        for (int page = 1; all.size() < source.count(); page++) {
            JsonNode response = request(url, trace, deadline, null, null, path, source.snapshotId(), page);
            List<JsonNode> rows = items(response);
            if (number(response, "page") != page || number(response, "page_size") != PAGE_SIZE
                    || number(response, "total") != source.count()
                    || rows.size() != Math.min(PAGE_SIZE, source.count() - all.size())) {
                throw invalid("快照分页、总数或条目数量不一致");
            }
            all.addAll(rows);
        }
        if (!source.hash().equalsIgnoreCase(hash(all))) {
            throw invalid("快照内容摘要不匹配");
        }
        return all;
    }

    private static List<JsonNode> items(JsonNode response) {
        JsonNode items = response.path("items");
        if (!items.isArray()) {
            throw invalid("来源响应缺少 items");
        }
        return items.valueStream().toList();
    }

    private static Map<String, EmployeeRef> roster(List<JsonNode> rows) {
        Map<String, EmployeeRef> result = new LinkedHashMap<>();
        for (JsonNode row : rows) {
            String id = text(row, "employee_id");
            Qualification qualification;
            try {
                qualification = Qualification.valueOf(text(row, "qualification"));
            } catch (IllegalArgumentException ex) {
                throw invalid("员工资格类型无效");
            }
            var employee = new EmployeeRef(id, text(row, "base_id"), text(row, "team_id"), qualification);
            if (result.putIfAbsent(id, employee) != null) {
                throw invalid("快照中存在重复员工");
            }
        }
        return result;
    }

    private static void readAttendance(JsonNode person, YearMonth period, List<Attendance> attendance,
                                       Map<String, String> revisions) {
        String id = text(person, "employee_id");
        JsonNode row = person.path("attendance");
        if (row.isMissingNode() && person.has("duty_days")) {
            row = person;
        }
        // Absent attendance must reach the calculator as a missing record, never as zero duty.
        if (row.isMissingNode() || row.isNull() || (row.has("duty_days") && row.path("duty_days").isNull())) {
            return;
        }
        if (!id.equals(text(row, "employee_id")) || (row.has("period_id")
                && !period.toString().equals(text(row, "period_id")))) {
            throw invalid("考勤员工或考核月与快照不一致");
        }
        attendance.add(new Attendance(id, period, number(row, "duty_days"), number(row, "absence_days"),
                number(row, "flight_minutes")));
        if (row.hasNonNull("attendance_revision_id")) {
            revisions.put(id, text(row, "attendance_revision_id"));
        } else if (person.hasNonNull("attendance_revision_id")) {
            revisions.put(id, text(person, "attendance_revision_id"));
        } else if (row.hasNonNull("revision_id")) {
            revisions.put(id, text(row, "revision_id"));
        } else if (row.hasNonNull("attendance_id")) {
            revisions.put(id, text(row, "attendance_id"));
        }
    }

    private static Event readEvent(JsonNode row, String employeeId, YearMonth period, Map<String, EventRevision> revisions) {
        if (!employeeId.equals(text(row, "employee_id")) || !"APPROVED".equals(text(row, "status"))
                || !period.toString().equals(text(row, "period_id"))) {
            throw invalid("事件员工、审核状态或考核月与快照不一致");
        }
        String id = text(row, "event_id");
        var revision = new EventRevision(text(row, "revision_id"), text(row, "rule_id"), text(row, "rule_version"),
                row.path("appeal_id").asString(null), row.path("category").asString(null));
        if (revisions.putIfAbsent(id, revision) != null) {
            throw invalid("快照中存在重复事件");
        }
        try {
            SourceType type = SourceType.valueOf(text(row, "source_type"));
            LocalDate issued = row.hasNonNull("issued_on") ? LocalDate.parse(text(row, "issued_on")) : null;
            LocalDate received = LocalDate.parse(text(row, "received_on"));
            if (!period.equals(PerformanceCalculator.periodOf(type, issued, received))) {
                throw invalid("事件计分日期与考核月不一致");
            }
            BigDecimal points = new BigDecimal(text(row, "points_snapshot"));
            return new Event(id, employeeId, type, issued, received, points, true);
        } catch (DateTimeParseException | IllegalArgumentException ex) {
            throw invalid("事件类型、日期或分值格式错误");
        }
    }

    private static String text(JsonNode row, String field) {
        String value = row.path(field).asString("");
        if (value.isBlank()) {
            throw invalid("快照字段缺失或为空 " + field);
        }
        return value;
    }

    private static int number(JsonNode row, String field) {
        JsonNode value = row.path(field);
        if (!value.isIntegralNumber() || !value.canConvertToInt() || value.intValue() < 0) {
            throw invalid("快照字段必须为非负整数 " + field);
        }
        return value.intValue();
    }

    // D's Values.hash sorts object keys recursively and preserves array order, including nested events.
    private String hash(List<JsonNode> rows) {
        byte[] data = json.writeValueAsBytes(rows.stream().map(SourceClient::canonical).toList());
        try {
            return HexFormat.of().formatHex(MessageDigest.getInstance("SHA-256").digest(data));
        } catch (NoSuchAlgorithmException ex) {
            throw new IllegalStateException(ex);
        }
    }

    private static Object canonical(JsonNode node) {
        if (node.isObject()) {
            Map<String, Object> fields = new TreeMap<>();
            node.forEachEntry((key, value) -> fields.put(key, canonical(value)));
            return fields;
        }
        if (node.isArray()) {
            return node.valueStream().map(SourceClient::canonical).toList();
        }
        return node;
    }

    private static long deadline() {
        return System.nanoTime() + Duration.ofSeconds(10).toNanos();
    }

    private JsonNode request(String url, String trace, long deadline, String key, Map<String, String> body,
                             String path, Object... arguments) {
        long remaining = deadline - System.nanoTime();
        if (remaining <= 0) {
            throw unavailable("读取来源快照超时");
        }
        RestClient.Builder requestBuilder = builder.clone().baseUrl(url);
        var factory = new JdkClientHttpRequestFactory(http);
        factory.setReadTimeout(Duration.ofNanos(Math.min(remaining, Duration.ofSeconds(5).toNanos())));
        requestBuilder.requestFactory(factory);
        try {
            var request = requestBuilder.build().method(body == null ? HttpMethod.GET : HttpMethod.POST)
                    .uri(path, arguments).header("X-Trace-Id", trace).accept(MediaType.APPLICATION_JSON);
            if (body != null) {
                request.header("Idempotency-Key", key).contentType(MediaType.APPLICATION_JSON).body(body);
            }
            byte[] bytes = request.retrieve().body(byte[].class);
            if (bytes == null || bytes.length == 0) {
                throw unavailable("来源服务响应为空");
            }
            return json.readTree(bytes);
        } catch (RestClientResponseException ex) {
            int status = ex.getStatusCode().value();
            if (status == 401 || status == 403) {
                throw new CalculationException(403, "DEPENDENCY_FORBIDDEN", "来源服务拒绝绩效服务授权");
            }
            if (status == 409) {
                throw new CalculationException(409, "DEPENDENCY_CONFLICT", "来源服务状态或版本冲突");
            }
            if (status == 422) {
                if ("/internal/v1/personnel-snapshots".equals(path)) {
                    try {
                        var problem = json.readTree(ex.getResponseBodyAsByteArray());
                        if (problem != null && "MISSING_ATTENDANCE".equals(problem.path("code").asString(""))) {
                            throw new CalculationException(422, "MISSING_ATTENDANCE", "考核月缺少生效考勤，请核对人员服务");
                        }
                    } catch (JacksonException ignored) {
                        // Never expose provider error text or employee IDs outside their authorized scope.
                    }
                }
                throw invalid("来源服务拒绝核算输入");
            }
            throw unavailable("来源服务请求失败");
        } catch (RestClientException | JacksonException ex) {
            throw unavailable("来源服务不可用或返回数据无法解析");
        }
    }

    private static CalculationException invalid(String message) {
        return new CalculationException(422, "INVALID_SNAPSHOT", message);
    }

    private static CalculationException unavailable(String message) {
        return new CalculationException(503, "DEPENDENCY_UNAVAILABLE", message);
    }
}
