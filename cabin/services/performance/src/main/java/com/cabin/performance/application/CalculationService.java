package com.cabin.performance.application;

import org.springframework.beans.factory.annotation.Value;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import tools.jackson.databind.ObjectMapper;

import java.nio.charset.StandardCharsets;
import java.security.MessageDigest;
import java.security.NoSuchAlgorithmException;
import java.time.YearMonth;
import java.time.format.DateTimeParseException;
import java.util.HexFormat;
import java.util.List;
import java.util.UUID;

@Service
public class CalculationService {
    public record MonthlyRequest(String periodId, String scopeType, String scopeId, String ruleSetVersion,
                                 String expectedInputVersion) {}

    public record AggregateRequest(String cycleId, String scopeType, String scopeId, List<String> monthlyVersionIds) {}

    public record CorrectionRequest(String appealId, String revisionId, String periodId, String scopeType,
                                    String scopeId, String ruleSetVersion, String originalVersionId) {}

    record RebuildRequest(String cycleId, String scopeType, String scopeId, String versionId, String teamId) {}

    public record Task(String taskId, String status, String stage, String versionId, String failureCode,
                       String failureMessage, String statusUrl, String traceId) {}

    public record Version(String versionId, int businessVersion, String calcStatus, String periodKey,
                          String scopeType, String scopeId, String taskId) {}

    private final JdbcTemplate jdbc;
    private final ObjectMapper json;
    private final SnapshotStore snapshots;
    private final ResultAccess access;
    private final boolean remote;
    private final String operatorScope;

    boolean canRead(String type, String id, String team) {
        GatewayScope.Scope effective = GatewayScope.current();
        if (effective != null) {
            return switch (effective.grant()) {
                case "ALL" -> true;
                case "BASE" -> "BASE".equals(type) && id.equals(effective.scopeId());
                case "TEAM" -> team != null && team.equals(effective.scopeId());
                default -> false;
            };
        }
        return "ALL:CO-SIM".equals(operatorScope) || ("BASE".equals(type) && ("BASE:" + id).equals(operatorScope))
                || (team != null && ("TEAM:" + team).equals(operatorScope));
    }

    public CalculationService(JdbcTemplate jdbc, ObjectMapper json, SnapshotStore snapshots, ResultAccess access,
                              @Value("${performance.sources.enabled}") boolean remote,
                              @Value("${performance.operator-scope}") String operatorScope) {
        this.jdbc = jdbc;
        this.json = json;
        this.snapshots = snapshots;
        this.access = access;
        this.remote = remote;
        this.operatorScope = operatorScope;
    }

    @Transactional
    public Task submitMonthly(String operator, String key, String trace, MonthlyRequest request) {
        authorizeScope(request.scopeType(), request.scopeId());
        String period = checkMonth(request.periodId());
        if (request.expectedInputVersion() != null) {
            required(request.expectedInputVersion(), 64);
        }
        return submit(operator, key, trace, "MONTHLY", period, request.scopeType(), request.scopeId(), request);
    }

    private static String checkMonth(String value) {
        String period = required(value, 7);
        try {
            YearMonth.parse(period);
        } catch (DateTimeParseException ex) {
            throw invalid("INVALID_PERIOD", "考核月格式应为 YYYY-MM");
        }
        return period;
    }

    private void authorizeScope(String type, String id) {
        GatewayScope.Scope effective = GatewayScope.current();
        if (effective != null) {
            boolean allowed = ("TEAM_ASSISTANT".equals(effective.role()) && "TEAM".equals(type)
                    && effective.scopeId().equals(id))
                    || ("DEPT_REVIEWER".equals(effective.role()) && "ALL".equals(effective.grant()));
            if (!allowed) {
                throw new CalculationException(403, "SCOPE_FORBIDDEN", "超出当前账号的核算申请范围");
            }
        }
        if ("TEAM".equals(type)) {
            required(id, 64);
            if (!remote) {
                throw invalid("INVALID_SCOPE", "TEAM 核算需要启用人员和事件来源服务");
            }
        } else {
            validateScope(type, id);
        }
        if (effective == null && !"ALL:CO-SIM".equals(operatorScope)
                && !(type + ":" + id).equals(operatorScope)) {
            throw new CalculationException(403, "SCOPE_FORBIDDEN", "超出操作员授权范围");
        }
    }

    @Transactional
    public Task correct(String key, String trace, CorrectionRequest request) {
        if (!remote) {
            throw new CalculationException(503, "DEPENDENCY_UNAVAILABLE", "复算需要启用来源服务");
        }
        validateScope(request.scopeType(), request.scopeId());
        required(request.appealId(), 100);
        required(request.revisionId(), 100);
        required(request.originalVersionId(), 64);
        return submit("workflow", key, trace, "CORRECTION", checkMonth(request.periodId()),
                request.scopeType(), request.scopeId(), request);
    }

    void refreshCompanyInput(CalculationWorker.Job base, String companyVersion) {
        var correction = json.readValue(base.payload(), CorrectionRequest.class);
        correct("company-input-" + base.taskId(), base.traceId(),
                new CorrectionRequest(correction.appealId(), correction.revisionId(), base.periodKey(),
                        "ALL", "CO-SIM", correction.ruleSetVersion(), companyVersion));
    }

    // Called in the correcting month's transaction, after its version is persisted.
    void rebuild(String operator, String key, String trace, RebuildRequest request) {
        // A pending rebuild reads the latest replacements when claimed. Lock it to exclude a concurrent claim.
        var pending = jdbc.queryForList("""
                SELECT task_id FROM calc_task WHERE period_key=? AND scope_type=? AND scope_id=?
                  AND status='PENDING' AND operator_id=? AND requested_team_id <=> ? AND rebuild_version_id=?
                FOR UPDATE
                """, String.class, request.cycleId(), request.scopeType(), request.scopeId(), operator,
                request.teamId(), request.versionId());
        if (pending.isEmpty()) {
            submit(operator, key, trace, "REBUILD", request.cycleId(), request.scopeType(), request.scopeId(), request);
        }
    }

    private static String checkCycle(String value) {
        String cycle = required(value, 7);
        if (!cycle.matches("[0-9]{4}-(H1|H2|Y)")) {
            throw invalid("INVALID_CYCLE", "周期格式应为 YYYY-H1、YYYY-H2 或 YYYY-Y");
        }
        return cycle;
    }

    public List<ResultAccess.Version> aggregateInputs(String operator, String cycle, String type, String scope) {
        authorizeScope(type, scope);
        return access.aggregateInputs(operator, checkCycle(cycle), type, scope, remote);
    }

    @Transactional
    public Task submitAggregate(String operator, String key, String trace, AggregateRequest request) {
        authorizeScope(request.scopeType(), request.scopeId());
        String cycle = checkCycle(request.cycleId());
        int count = cycle.endsWith("Y") ? 12 : 6;
        List<String> ids = request.monthlyVersionIds();
        if (ids == null || ids.size() != count || ids.stream().distinct().count() != count) {
            throw invalid("INVALID_MONTHLY_VERSION", "周期需提供 " + count + " 个不同的月度版本");
        }
        // A list of version identifiers is a set. Its order must not affect the idempotency hash.
        List<String> sorted = ids.stream().map(id -> required(id, 64)).sorted().toList();
        var normalized = new AggregateRequest(cycle, request.scopeType(), request.scopeId(), sorted);
        return submit(operator, key, trace, "AGGREGATE", cycle, request.scopeType(), request.scopeId(), normalized);
    }

    private Task submit(String operator, String key, String trace, String operation, String period,
                        String scopeType, String scopeId, Object request) {
        required(operator, 64);
        required(key, 128);
        required(trace, 128);
        String payload = json.writeValueAsString(request);
        String hash = digest(payload);
        String proposedId = UUID.randomUUID().toString();
        // The unique key serializes concurrent submissions. The winner creates the task in this transaction.
        jdbc.update("""
                INSERT INTO idempotency_record(subject_id, operation, idempotency_key, request_hash, task_id)
                VALUES (?, ?, ?, ?, ?) ON DUPLICATE KEY UPDATE task_id = task_id
                """, operator, operation, key, hash, proposedId);
        String taskId = jdbc.queryForObject("""
                SELECT task_id, request_hash FROM idempotency_record
                WHERE subject_id = ? AND operation = ? AND idempotency_key = ? FOR UPDATE
                """, (rs, row) -> {
            if (!hash.equals(rs.getString("request_hash"))) {
                throw new CalculationException(409, "IDEMPOTENCY_CONFLICT", "同一幂等键已用于其他请求");
            }
            return rs.getString("task_id");
        }, operator, operation, key);
        if (proposedId.equals(taskId)) {
            String snapshotId = null;
            String originalId = null;
            if (request instanceof MonthlyRequest monthly) {
                validatePeriod(period, monthly.ruleSetVersion());
                if (!remote) {
                    snapshotId = snapshots.resolve(monthly);
                }
            } else if (request instanceof CorrectionRequest correction) {
                validatePeriod(period, correction.ruleSetVersion());
                // A moved event can affect a second month or base, with the same original publication.
                if (jdbc.queryForList("SELECT version_id FROM input_manifest WHERE version_id=?",
                        String.class, correction.originalVersionId()).isEmpty()) {
                    throw invalid("INVALID_ORIGINAL_VERSION", "找不到申诉对应的原月度版本");
                }
                originalId = correctionOwnerVersion(correction.originalVersionId());
            }
            RebuildRequest rebuild = request instanceof RebuildRequest r ? r : null;
            String team = rebuild != null ? rebuild.teamId() : "TEAM".equals(scopeType) ? scopeId : null;
            jdbc.update("""
                    INSERT INTO calc_task(task_id,operator_id,operation,period_key,scope_type,scope_id,
                        request_json,trace_id,input_snapshot_id,status,stage,remote_input,requested_team_id,
                        original_version_id,rebuild_version_id)
                    VALUES (?,?,?,?,?,?,?,?,?,'PENDING','QUEUED',?,?,?,?)
                    """, taskId, operator, request instanceof AggregateRequest || rebuild != null ? "AGGREGATE" : "MONTHLY",
                    period, scopeType, scopeId, payload, trace, snapshotId, remote,
                    team, originalId, rebuild == null ? null : rebuild.versionId());
            audit(taskId, "SUBMITTED");
        }
        return lookupTask(operator, taskId, false);
    }

    private String correctionOwnerVersion(String original) {
        // Keep the immediate target in request_json. Resolve its original applicant for subsequent
        // corrections, including chains created before this version flattened the owner reference.
        return jdbc.queryForObject("""
                WITH RECURSIVE lineage AS (
                    SELECT v.version_id,t.original_version_id FROM result_version v
                    JOIN calc_task t ON t.task_id=v.task_id WHERE v.version_id=?
                    UNION ALL
                    SELECT v.version_id,t.original_version_id FROM lineage l
                    JOIN result_version v ON v.version_id=l.original_version_id
                    JOIN calc_task t ON t.task_id=v.task_id
                )
                SELECT version_id FROM lineage WHERE original_version_id IS NULL
                """, String.class, original);
    }

    private void validatePeriod(String period, String ruleSet) {
        List<String> rules = jdbc.queryForList("SELECT rule_set_version FROM periods WHERE period_id=?",
                String.class, period);
        if (rules.isEmpty()) {
            throw invalid("INVALID_PERIOD", "考核月未配置");
        }
        if (!rules.getFirst().equals(ruleSet)) {
            throw invalid("UNKNOWN_RULE_SET", "规则集与考核月配置不一致");
        }
    }

    public Task task(String operator, String taskId) {
        return lookupTask(operator, taskId, true);
    }

    public Task correctionTask(String taskId) {
        return lookupTask("workflow", taskId, false);
    }

    private Task lookupTask(String operator, String taskId, boolean checkGrant) {
        return jdbc.query("""
                SELECT t.status,t.stage,t.failure_code,t.trace_id,v.version_id,t.scope_type,t.scope_id,t.requested_team_id,
                       CASE WHEN t.requested_team_id IS NOT NULL AND t.failure_code IS NOT NULL
                            THEN '基地核算失败，请联系基地管理员核对输入' ELSE t.failure_message END failure_message
                FROM calc_task t LEFT JOIN result_version v ON t.task_id=v.task_id
                WHERE t.task_id=? AND t.operator_id=?
                """, (rs, row) -> {
            if (checkGrant && !canRead(rs.getString("scope_type"), rs.getString("scope_id"),
                    rs.getString("requested_team_id"))) {
                throw new CalculationException(404, "TASK_NOT_FOUND", "任务不存在");
            }
            return new Task(taskId, rs.getString("status"), rs.getString("stage"),
                rs.getString("version_id"), rs.getString("failure_code"), rs.getString("failure_message"),
                "/api/v1/calculations/" + taskId, rs.getString("trace_id"));
        }, taskId, operator)
                .stream().findFirst().orElseThrow(() -> new CalculationException(404, "TASK_NOT_FOUND", "任务不存在"));
    }

    public Version version(String operator, String versionId) {
        return jdbc.query("""
                SELECT v.*,t.requested_team_id FROM result_version v JOIN calc_task t ON t.task_id=v.task_id
                WHERE v.version_id=? AND t.operator_id=?
                """, (rs, row) -> {
            if (!canRead(rs.getString("scope_type"), rs.getString("scope_id"), rs.getString("requested_team_id"))) {
                throw new CalculationException(404, "VERSION_NOT_FOUND", "版本不存在");
            }
            return new Version(versionId, rs.getInt("business_version"), rs.getString("calc_status"),
                rs.getString("period_key"), rs.getString("scope_type"), rs.getString("scope_id"),
                rs.getString("task_id"));
        }, versionId, operator)
                .stream().findFirst().orElseThrow(() -> new CalculationException(404, "VERSION_NOT_FOUND", "版本不存在"));
    }

    public record Authorization(boolean authorized, String operatorId, String periodId, List<String> baseIds) {}

    public Authorization authorization(String taskId) {
        return jdbc.query("""
                SELECT operator_id,period_key,authorized_bases FROM calc_task
                WHERE task_id=? AND status='RUNNING' AND stage='SNAPSHOTS' AND remote_input
                  AND operation='MONTHLY' AND lease_until>CURRENT_TIMESTAMP(6)
                """, (rs, row) -> new Authorization(true, rs.getString("operator_id"), rs.getString("period_key"),
                List.of(json.readValue(rs.getString("authorized_bases"), String[].class))), taskId)
                .stream().findFirst().orElse(new Authorization(false, null, null, List.of()));
    }

    void audit(String taskId, String action) {
        jdbc.update("""
                INSERT INTO audit_log(audit_id,actor_id,action,task_id,trace_id)
                SELECT ?,operator_id,?,task_id,trace_id FROM calc_task WHERE task_id=?
                """, UUID.randomUUID().toString(), action, taskId);
    }

    static void validateScope(String type, String id) {
        required(id, 64);
        if (!"BASE".equals(type) && !("ALL".equals(type) && "CO-SIM".equals(id))) {
            throw invalid("INVALID_SCOPE", "当前核算支持完整基地 BASE 或全公司 ALL/CO-SIM");
        }
    }

    static String required(String value, int maxLength) {
        if (value == null || value.isBlank() || value.length() > maxLength || !value.equals(value.strip())) {
            throw invalid("INVALID_REQUEST", "必填字段为空、超长或包含首尾空白");
        }
        return value;
    }

    static CalculationException invalid(String code, String message) {
        return new CalculationException(422, code, message);
    }

    static String digest(String value) {
        try {
            return HexFormat.of().formatHex(MessageDigest.getInstance("SHA-256")
                    .digest(value.getBytes(StandardCharsets.UTF_8)));
        } catch (NoSuchAlgorithmException ex) {
            throw new IllegalStateException(ex);
        }
    }
}
