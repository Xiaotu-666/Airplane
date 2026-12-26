package com.cabin.performance.application;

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

    public record Task(String taskId, String status, String stage, String versionId, String failureCode,
                       String failureMessage, String statusUrl, String traceId) {}

    public record Version(String versionId, int businessVersion, String calcStatus, String periodKey,
                          String scopeType, String scopeId, String taskId) {}

    private final JdbcTemplate jdbc;
    private final ObjectMapper json;
    private final SnapshotStore snapshots;

    public CalculationService(JdbcTemplate jdbc, ObjectMapper json, SnapshotStore snapshots) {
        this.jdbc = jdbc;
        this.json = json;
        this.snapshots = snapshots;
    }

    @Transactional
    public Task submitMonthly(String operator, String key, String trace, MonthlyRequest request) {
        validateScope(request.scopeType(), request.scopeId());
        String period = required(request.periodId(), 7);
        try {
            YearMonth.parse(period);
        } catch (DateTimeParseException ex) {
            throw invalid("INVALID_PERIOD", "考核月格式应为 YYYY-MM");
        }
        if (request.expectedInputVersion() != null) {
            required(request.expectedInputVersion(), 64);
        }
        return submit(operator, key, trace, "MONTHLY", period, request.scopeType(), request.scopeId(), request);
    }

    @Transactional
    public Task submitAggregate(String operator, String key, String trace, AggregateRequest request) {
        validateScope(request.scopeType(), request.scopeId());
        String cycle = required(request.cycleId(), 7);
        if (!cycle.matches("[0-9]{4}-(H1|H2|Y)")) {
            throw invalid("INVALID_CYCLE", "周期格式应为 YYYY-H1、YYYY-H2 或 YYYY-Y");
        }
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
            if (request instanceof MonthlyRequest monthly) {
                validatePeriod(monthly);
                snapshotId = snapshots.resolve(monthly);
            }
            jdbc.update("""
                    INSERT INTO calc_task(task_id,operator_id,operation,period_key,scope_type,scope_id,
                                          request_json,trace_id,input_snapshot_id,status,stage)
                    VALUES (?,?,?,?,?,?,?,?,?,'PENDING','QUEUED')
                    """, taskId, operator, operation, period, scopeType, scopeId, payload, trace, snapshotId);
            audit(taskId, "SUBMITTED");
        }
        return task(operator, taskId);
    }

    private void validatePeriod(MonthlyRequest request) {
        List<String> rules = jdbc.queryForList("SELECT rule_set_version FROM periods WHERE period_id=?",
                String.class, request.periodId());
        if (rules.isEmpty()) {
            throw invalid("INVALID_PERIOD", "考核月未配置");
        }
        if (!rules.getFirst().equals(request.ruleSetVersion())) {
            throw invalid("UNKNOWN_RULE_SET", "规则集与考核月配置不一致");
        }
    }

    public Task task(String operator, String taskId) {
        return jdbc.query("""
                SELECT t.status,t.stage,t.failure_code,t.failure_message,t.trace_id,v.version_id
                FROM calc_task t LEFT JOIN result_version v ON t.task_id=v.task_id
                WHERE t.task_id=? AND t.operator_id=?
                """, (rs, row) -> new Task(taskId, rs.getString("status"), rs.getString("stage"),
                rs.getString("version_id"), rs.getString("failure_code"), rs.getString("failure_message"),
                "/api/v1/calculations/" + taskId, rs.getString("trace_id")), taskId, operator)
                .stream().findFirst().orElseThrow(() -> new CalculationException(404, "TASK_NOT_FOUND", "任务不存在"));
    }

    public Version version(String operator, String versionId) {
        return jdbc.query("""
                SELECT v.* FROM result_version v JOIN calc_task t ON t.task_id=v.task_id
                WHERE v.version_id=? AND t.operator_id=?
                """, (rs, row) -> new Version(versionId, rs.getInt("business_version"), rs.getString("calc_status"),
                rs.getString("period_key"), rs.getString("scope_type"), rs.getString("scope_id"),
                rs.getString("task_id")), versionId, operator)
                .stream().findFirst().orElseThrow(() -> new CalculationException(404, "VERSION_NOT_FOUND", "版本不存在"));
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
