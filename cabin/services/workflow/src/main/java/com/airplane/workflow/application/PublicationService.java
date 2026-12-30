package com.airplane.workflow.application;

import static com.airplane.technical.Values.*;

import com.airplane.technical.Actor;
import com.airplane.technical.ApiError;
import com.airplane.technical.SqlStore;
import java.time.Clock;
import java.time.Instant;
import java.time.OffsetDateTime;
import java.time.ZoneOffset;
import java.time.format.DateTimeFormatter;
import java.time.format.DateTimeParseException;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;
import java.util.UUID;
import org.springframework.scheduling.annotation.Scheduled;
import org.springframework.stereotype.Service;

/** The workflow service is the only owner of publication and archive state. */
@Service
public class PublicationService {
    private static final String PERIOD = "[0-9]{4}-(0[1-9]|1[0-2]|H1|H2|Y)";
    private static final ZoneOffset SHANGHAI = ZoneOffset.ofHours(8);
    private final SqlStore store;
    private final WorkflowPerformanceClient perf;
    private final PublicationNotifier notifier;
    private final PublicationCoverage coverage;
    private final PublicationGuards guards;
    private final Clock clock;

    public PublicationService(SqlStore store, WorkflowPerformanceClient perf, PublicationNotifier notifier,
                              PublicationCoverage coverage, PublicationGuards guards, Clock clock) {
        this.store = store;
        this.perf = perf;
        this.notifier = notifier;
        this.coverage = coverage;
        this.guards = guards;
        this.clock = clock;
    }

    /** Response view shared with review detail. The appeal window is [start_at,end_at). */
    public static Map<String, Object> view(Map<String, Object> row, Instant now) {
        Map<String, Object> out = new LinkedHashMap<>(row);
        out.put("result_version", integer(row, "result_version"));
        out.put("version", integer(row, "version"));
        out.put("appeal_open", AppealService.open(row, now));
        return out;
    }

    public Map<String, Object> list(Actor actor, Map<String, String> params) {
        if (actor.service() != null && !actor.service().isBlank()) throw ApiError.denied();
        int page = number(params.get("page"), 1, "page");
        int size = number(params.get("page_size"), 20, "page_size");
        checkPage(page, size);
        StringBuilder sql = new StringBuilder("SELECT * FROM publications WHERE 1=1");
        List<Object> args = new ArrayList<>();
        String status = params.get("status");
        if (status != null && !status.isBlank()) {
            if (!List.of("PUBLICIZED", "FINALIZED", "SUPERSEDED").contains(status)) {
                throw ApiError.invalid("INVALID_ENUM", "未知公示状态");
            }
            sql.append(" AND status=?");
            args.add(status);
        }
        String period = params.get("period_id");
        if (period != null && !period.isBlank()) {
            if (!period.matches(PERIOD)) throw ApiError.invalid("INVALID_DATE", "period_id 格式非法");
            sql.append(" AND period_id=?");
            args.add(period);
        }
        for (String field : List.of("scope_type", "scope_id", "version_id", "publication_id")) {
            String value = params.get(field);
            if (value == null || value.isBlank()) continue;
            if (value.length() > 100 || !value.matches("[A-Za-z0-9._-]{1,100}")) {
                throw ApiError.invalid("INVALID_FIELD", field + " 格式非法");
            }
            sql.append(" AND ").append(field).append("=?");
            args.add(value);
        }
        sql.append(" ORDER BY start_at DESC,publication_id DESC");
        List<Map<String, Object>> rows = store.rows(sql.toString(), args.toArray());
        List<Map<String, Object>> visible = visible(actor, rows);
        Instant now = clock.instant();
        List<Map<String, Object>> items = visible.stream().map(row -> view(row, now)).toList();
        return page(items, page, size);
    }

    public Map<String, Object> get(Actor actor, String publicationId) {
        if (actor.service() != null && !actor.service().isBlank()) throw ApiError.denied();
        Map<String, Object> row = store.one("SELECT * FROM publications WHERE publication_id=?", publicationId);
        if (visible(actor, List.of(row)).isEmpty()) throw ApiError.denied();
        return view(row, clock.instant());
    }

    private List<Map<String, Object>> visible(Actor actor, List<Map<String, Object>> rows) {
        if ("ALL".equals(actor.scopeType())) return rows;
        List<Map<String, Object>> result = new ArrayList<>();
        String trace = actor.traceId();
        if ("TEAM".equals(actor.scopeType())) {
            Map<String, Boolean> cache = new HashMap<>();
            for (Map<String, Object> row : rows) {
                String versionId = text(row, "version_id");
                boolean member = cache.computeIfAbsent(versionId, id -> {
                    try {
                        return teams(perf.candidate(id, trace)).contains(actor.scopeId());
                    } catch (ApiError error) {
                        if (error.status == 404) return false;
                        throw error;
                    }
                });
                if (member) result.add(row);
            }
            return result;
        }
        if ("SELF".equals(actor.scopeType())) {
            for (Map<String, Object> row : rows) {
                if (!"PUBLICIZED".equals(text(row, "status")) && !"FINALIZED".equals(text(row, "status"))
                        && !"SUPERSEDED".equals(text(row, "status"))) continue;
                if (clock.instant().isBefore(OffsetDateTime.parse(text(row, "start_at")).toInstant())) continue;
                var found = perf.employeeResult(text(row, "version_id"), actor.employeeId(), trace);
                if (found.isEmpty()) continue;
                Map<String, Object> employee = found.get();
                boolean own = actor.employeeId().equals(text(employee, "employee_id"));
                boolean inScope = "ALL".equals(text(row, "scope_type"))
                        || text(row, "scope_id").equals(text(employee, "base_id"));
                if (own && inScope) result.add(row);
            }
            return result;
        }
        return List.of();
    }

    private static List<String> teams(Map<String, Object> candidate) {
        Object value = candidate.get("teams");
        if (!(value instanceof List<?> list)) return List.of();
        return list.stream().map(String::valueOf).toList();
    }

    public Map<String, Object> publish(Actor actor, String key, Map<String, Object> body) {
        requireDept(actor);
        String operation = "publication-publish";
        Map<String, Object> replay = store.replay(actor, operation, key, body);
        if (replay != null) return replay;
        String period = required(body, "period_id");
        if (!period.matches(PERIOD)) throw ApiError.invalid("INVALID_DATE", "period_id 格式非法");
        String scopeType = choice(body, "scope_type", "ALL", "BASE");
        String scopeId = identifier(body, "scope_id");
        if (!scopeType.equals("ALL") && !scopeId.matches("BASE-[A-Za-z0-9._-]{1,80}")) {
            throw ApiError.invalid("INVALID_SCOPE", "BASE 范围编号格式非法");
        }
        String versionId = identifier(body, "version_id");
        int expected = integer(body, "expected_version");
        OffsetDateTime start;
        try {
            start = OffsetDateTime.parse(required(body, "start_at")).withOffsetSameInstant(SHANGHAI);
        } catch (DateTimeParseException error) {
            throw ApiError.invalid("INVALID_DATE", "start_at 须为带时区的 ISO 8601 时间");
        }
        String startAt = start.format(DateTimeFormatter.ISO_OFFSET_DATE_TIME);
        String endAt = start.plusHours(48).format(DateTimeFormatter.ISO_OFFSET_DATE_TIME);
        Map<String, Object> existing = store.optional("""
                SELECT * FROM publications WHERE period_id=? AND scope_type=? AND scope_id=? AND version_id=?
                """, period, scopeType, scopeId, versionId);
        if (existing != null) {
            String publicationId = text(existing, "publication_id");
            return store.write(actor, operation, key, body,
                    () -> view(store.one("SELECT * FROM publications WHERE publication_id=?", publicationId), clock.instant()));
        }
        Map<String, Object> version = perf.verify(versionId, actor.traceId());
        if (!"CALCULATED".equals(text(version, "calc_status"))) {
            throw ApiError.conflict("SOURCE_STALE", "候选版本来源已变化，请重新核算");
        }
        if (!period.equals(text(version, "period_key")) || !scopeType.equals(text(version, "scope_type"))
                || !scopeId.equals(text(version, "scope_id"))) {
            throw ApiError.invalid("PUBLICATION_SCOPE_MISMATCH", "公示周期、范围与结果版本不一致");
        }
        int businessVersion = integer(version, "business_version");
        Map<String, Object> candidate = perf.candidate(versionId, actor.traceId());
        List<String> commands = guards.prepare(versionId, actor.traceId());
        Map<String, Object> result;
        try {
            result = store.write(actor, operation, key, body, () -> publishPrepared(actor, period, scopeType, scopeId,
                    versionId, expected, startAt, endAt, businessVersion, candidate, commands));
        } finally {
            guards.finish(commands);
        }
        notifier.drain();
        return result;
    }

    private Map<String, Object> publishPrepared(Actor actor, String period, String scopeType, String scopeId,
                                                String versionId, int expected, String startAt, String endAt,
                                                int businessVersion, Map<String, Object> candidate, List<String> commands) {
            Map<String, Object> again = store.optional("""
                    SELECT * FROM publications WHERE period_id=? AND scope_type=? AND scope_id=? AND version_id=?
                    """, period, scopeType, scopeId, versionId);
            if (again != null) return view(again, clock.instant());
            Map<String, Object> review = store.optional("SELECT * FROM workflow_review WHERE version_id=?", versionId);
            if (review == null || !"APPROVED".equals(text(review, "status"))) {
                throw ApiError.conflict("REVIEW_REQUIRED", "仅通过部门终审且状态有效的结果可以发布");
            }
            int current = integer(review, "version");
            if (expected != current) {
                throw ApiError.conflict("VERSION_CONFLICT", "结果审核状态已变化，请刷新后重试");
            }
            if (!period.equals(text(review, "period_id")) || !scopeType.equals(text(review, "scope_type"))
                    || !scopeId.equals(text(review, "scope_id")) || businessVersion != integer(review, "business_version")) {
                throw ApiError.invalid("PUBLICATION_SCOPE_MISMATCH", "审核记录与绩效结果版本不一致");
            }
            String now = store.now();
            String publicationId = "PUB-" + UUID.randomUUID().toString().replace("-", "")
                    .substring(0, 16).toUpperCase(java.util.Locale.ROOT);
            int next = current + 1;
            store.db.update("""
                    INSERT INTO publications(publication_id,period_id,scope_type,scope_id,result_version,version_id,
                        status,start_at,end_at,approved_by,version)
                    VALUES(?,?,?,?,?,?,'PUBLICIZED',?,?,?,1)
                    """, publicationId, period, scopeType, scopeId, businessVersion, versionId, startAt, endAt,
                    actor.id());
            int updated = store.db.update("""
                    UPDATE workflow_review SET status='PUBLICIZED',version=?,updated_at=?
                    WHERE version_id=? AND version=?
                    """, next, now, versionId, current);
            if (updated != 1) throw ApiError.conflict("VERSION_CONFLICT", "结果审核状态已变化，请刷新后重试");
            recordAction(versionId, integer(review, "round_no"), "PUBLISH", actor, null, null,
                    "APPROVED", "PUBLICIZED", current, next, actor.traceId(), now);
            store.audit(actor, "PUBLICATION", publicationId, "PUBLISH", null, 1, Map.of());
            coverage.schedule(publicationId, scopeType, scopeId, startAt, candidate, actor.traceId());
            activateDue(actor, now);
            guards.commit(commands);
            return view(store.one("SELECT * FROM publications WHERE publication_id=?", publicationId), clock.instant());
    }

    @Scheduled(fixedDelayString = "${cabin.outbox.poll-ms:2000}")
    void activateScheduledPublications() {
        for (var legacy : store.rows("""
                SELECT p.* FROM publications p LEFT JOIN publication_effect e ON p.publication_id=e.publication_id
                WHERE e.publication_id IS NULL AND p.status IN ('PUBLICIZED','FINALIZED') ORDER BY p.start_at,p.publication_id
                """)) {
            String trace = id("PUB-MIGRATION");
            var candidate = perf.candidate(text(legacy, "version_id"), trace);
            store.atomic(() -> {
                coverage.schedule(text(legacy, "publication_id"), text(legacy, "scope_type"), text(legacy, "scope_id"),
                        text(legacy, "start_at"), candidate, trace);
                return null;
            });
        }
        if (coverage.due().isEmpty()) return;
        store.atomic(() -> {
            activateDue(Actor.internal("workflow", id("ACTIVATE")), store.now());
            return null;
        });
        notifier.drain();
    }

    private void activateDue(Actor actor, String now) {
        for (var publication : coverage.due()) {
            String publicationId = text(publication, "publication_id");
            String trace = text(publication, "trace_id");
            var displaced = coverage.activate(publication);
            if (coverage.coversAny(publicationId)) {
                notifier.enqueue(publicationId, text(publication, "version_id"), text(publication, "status"),
                        integer(publication, "version"), trace, now);
            } else {
                supersede(publication, actor, trace, now);
            }
            for (String oldId : displaced) {
                if (!coverage.coversAny(oldId)) {
                    supersede(store.one("SELECT * FROM publications WHERE publication_id=?", oldId), actor, trace, now);
                }
            }
        }
    }

    private void supersede(Map<String, Object> row, Actor actor, String trace, String now) {
        String publicationId = text(row, "publication_id");
        String versionId = text(row, "version_id");
        int before = integer(row, "version");
        int after = before + 1;
        store.db.update("UPDATE publications SET status='SUPERSEDED',version=? WHERE publication_id=?", after, publicationId);
        var review = store.optional("SELECT * FROM workflow_review WHERE version_id=?", versionId);
        if (review != null && List.of("PUBLICIZED", "FINALIZED").contains(text(review, "status"))) {
            int reviewVersion = integer(review, "version");
            store.db.update("UPDATE workflow_review SET status='SUPERSEDED',version=?,updated_at=? WHERE version_id=?",
                    reviewVersion + 1, now, versionId);
            recordAction(versionId, integer(review, "round_no"), "SUPERSEDE", actor, null,
                    "公示覆盖范围已被新版替换", text(review, "status"), "SUPERSEDED", reviewVersion, reviewVersion + 1, trace, now);
        }
        notifier.enqueue(publicationId, versionId, "SUPERSEDED", after, trace, now);
        store.audit(new Actor(actor.id(), actor.role(), actor.scopeType(), actor.scopeId(), actor.employeeId(),
                actor.service(), trace), "PUBLICATION", publicationId, "SUPERSEDED", before, after, Map.of());
    }

    public Map<String, Object> finalizePublication(Actor actor, String key, String publicationId,
                                                   Map<String, Object> body) {
        requireDept(actor);
        String operation = "publication-finalize:" + publicationId;
        Map<String, Object> replay = store.replay(actor, operation, key, body);
        if (replay != null) return replay;
        int expected = integer(body, "expected_version");
        Map<String, Object> result = store.write(actor, operation, key, body, () -> {
            Map<String, Object> publication = store.one(
                    "SELECT * FROM publications WHERE publication_id=? FOR UPDATE", publicationId);
            int current = integer(publication, "version");
            if (expected != current) {
                throw ApiError.conflict("VERSION_CONFLICT", "公示状态已变化，请刷新后重试");
            }
            String status = text(publication, "status");
            if ("FINALIZED".equals(status)) {
                return map("resource_id", publicationId, "status", "FINALIZED", "version", current);
            }
            if (!"PUBLICIZED".equals(status)) {
                throw ApiError.conflict("INVALID_STATE", "只有公示中的记录可以归档");
            }
            Instant now = clock.instant();
            Instant end = OffsetDateTime.parse(text(publication, "end_at")).toInstant();
            if (now.isBefore(end)) {
                throw ApiError.conflict("PUBLICATION_ACTIVE", "48 小时公示期尚未结束，不能归档");
            }
            List<Map<String, Object>> blockers = store.rows("""
                    SELECT appeal_id,status FROM appeals WHERE publication_id=? AND active_key IS NOT NULL
                    ORDER BY appeal_id
                    """, publicationId);
            if (!blockers.isEmpty()) {
                throw new ApiError(409, "OPEN_APPEALS", "仍有未结申诉，不能归档", map("appeals", blockers));
            }
            String versionId = text(publication, "version_id");
            Map<String, Object> review = store.optional("SELECT * FROM workflow_review WHERE version_id=?", versionId);
            String nowText = store.now();
            int next = current + 1;
            int changed = store.db.update("""
                    UPDATE publications SET status='FINALIZED',version=? WHERE publication_id=? AND version=?
                    """, next, publicationId, current);
            if (changed != 1) throw ApiError.conflict("VERSION_CONFLICT", "公示状态已变化，请刷新后重试");
            if (review != null && "PUBLICIZED".equals(text(review, "status"))) {
                int oldReviewVersion = integer(review, "version");
                store.db.update("""
                        UPDATE workflow_review SET status='FINALIZED',version=?,updated_at=?
                        WHERE version_id=? AND version=?
                        """, oldReviewVersion + 1, nowText, versionId, oldReviewVersion);
                recordAction(versionId, integer(review, "round_no"), "FINALIZE", actor, null, null,
                        "PUBLICIZED", "FINALIZED", oldReviewVersion, oldReviewVersion + 1, actor.traceId(), nowText);
            }
            notifier.enqueue(publicationId, versionId, "FINALIZED", next, actor.traceId(), nowText);
            store.audit(actor, "PUBLICATION", publicationId, "FINALIZE", current, next, Map.of());
            return map("resource_id", publicationId, "status", "FINALIZED", "version", next);
        });
        notifier.drain();
        return result;
    }

    private void recordAction(String versionId, int round, String step, Actor actor, String decision,
                              String comment, String beforeStatus, String afterStatus, int beforeVersion,
                              int afterVersion, String trace, String now) {
        store.db.update("""
                INSERT INTO workflow_review_action(action_id,version_id,round_no,step,team_id,actor_id,actor_role,
                    decision,comment,before_status,after_status,before_version,after_version,occurred_at,trace_id)
                VALUES(?,?,?,?,?,?,?,?,?,?,?,?,?,?,?)
                """, id("RVA"), versionId, round, step, null, actor.id(), actor.role(), decision, comment,
                beforeStatus, afterStatus, beforeVersion, afterVersion, now, trace);
    }

    private static void requireDept(Actor actor) {
        if (!actor.service().isBlank() || !"DEPT_REVIEWER".equals(actor.role())
                || !"ALL".equals(actor.scopeType())) throw ApiError.denied();
    }

    private static int number(String value, int defaultValue, String field) {
        if (value == null || value.isBlank()) return defaultValue;
        try {
            return Integer.parseInt(value.strip());
        } catch (NumberFormatException ex) {
            throw ApiError.invalid("INVALID_PAGE", field + " 须为整数");
        }
    }
}
