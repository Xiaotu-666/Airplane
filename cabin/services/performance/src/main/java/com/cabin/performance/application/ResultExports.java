package com.cabin.performance.application;

import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import tools.jackson.core.type.TypeReference;
import tools.jackson.databind.ObjectMapper;

import java.nio.charset.StandardCharsets;
import java.time.Instant;
import java.util.Map;
import java.util.List;
import java.util.Objects;
import java.util.TreeMap;
import java.util.UUID;

import static com.cabin.performance.application.CalculationService.*;

@Service
public class ResultExports {
    public record Request(Map<String, String> filters, String format) {}
    public record Export(String taskId, String status, String versionId, String statusUrl, String downloadUrl,
                         Instant expiresAt) {}
    private record Saved(Export task, Map<String, String> filters, String hash) {}

    private final ResultAccess access;
    private final ResultQueries query;
    private final ObjectMapper json;
    private final JdbcTemplate db;

    public ResultExports(ResultAccess access, ResultQueries query, ObjectMapper json, JdbcTemplate db) {
        this.access = access;
        this.query = query;
        this.json = json;
        this.db = db;
    }

    private ResultAccess.Selection official(String operator, Map<String, String> filters) {
        var selected = access.select(operator, filters, null);
        if (selected == null) throw ResultAccess.missing();
        var versions = selected.baseVersions().isEmpty() ? List.of(selected.version())
                : List.copyOf(new java.util.LinkedHashSet<>(selected.baseVersions().values()));
        // Lock both rows so a simultaneous supersession cannot invalidate the CSV while it is built.
        for (var version : versions.stream().sorted(java.util.Comparator.comparing(ResultAccess.Version::versionId)).toList()) {
            if (!version.currentPublication() || db.queryForList("""
                    SELECT v.version_id FROM result_version v
                    JOIN performance_publication p ON p.version_id=v.version_id
                    WHERE v.version_id=? AND p.publication_id=? AND p.status=? FOR SHARE
                    """, String.class, version.versionId(), version.publicationId(), version.publicationStatus()).isEmpty()) {
                throw new CalculationException(409, "RESULT_NOT_EXPORTABLE", "仅可导出有效的公示中或已归档结果，请刷新版本");
            }
        }
        return selected;
    }

    @Transactional
    public Export create(String operator, String key, String trace, Request request) {
        required(key, 128);
        if (!"CSV".equals(request.format()) || request.filters() == null || request.filters().isEmpty()) {
            throw invalid("INVALID_EXPORT", "请选择结果范围并使用 CSV 格式");
        }
        var filters = new TreeMap<>(request.filters());
        filters.remove("page");
        filters.remove("page_size");
        String hash = digest(json.writeValueAsString(filters));
        var known = db.queryForList("SELECT task_id FROM result_export WHERE operator_id=? AND idempotency_key=?",
                String.class, operator, key);
        if (!known.isEmpty()) return replay(operator, known.getFirst(), hash);
        var selection = official(operator, filters);
        if (selection.baseVersions().isEmpty() || selection.singleVersionId() != null && !filters.containsKey("base_versions")) {
            filters.put("version_id", selection.version().versionId());
        } else {
            filters.put("base_versions", selection.baseVersions().entrySet().stream().sorted(Map.Entry.comparingByKey())
                    .map(entry -> entry.getKey() + ":" + entry.getValue().versionId())
                    .collect(java.util.stream.Collectors.joining(",")));
        }
        // A later grant expansion must not expand an already issued export.
        for (String field : java.util.List.of("employee_id", "team_id", "base_id")) {
            if (selection.args().containsKey(field)) filters.put(field, selection.args().get(field).toString());
        }
        String id = UUID.randomUUID().toString();
        db.update("""
                INSERT INTO result_export(task_id,operator_id,idempotency_key,request_hash,filters,version_id,expires_at)
                VALUES (?,?,?,?,?,?,CURRENT_TIMESTAMP(6) + INTERVAL 1 HOUR) ON DUPLICATE KEY UPDATE task_id=task_id
                """, id, operator, key, hash, json.writeValueAsString(filters), selection.version().versionId());
        String saved = db.queryForObject("SELECT task_id FROM result_export WHERE operator_id=? AND idempotency_key=? FOR UPDATE",
                String.class, operator, key);
        if (!id.equals(saved)) return replay(operator, saved, hash);
        audit(operator, "EXPORT_CREATED", selection.version().versionId(), trace);
        return task(operator, id);
    }

    private Export replay(String operator, String id, String hash) {
        Saved saved = load(operator, id);
        if (!saved.hash().equals(hash)) {
            throw new CalculationException(409, "IDEMPOTENCY_CONFLICT", "该幂等键已用于其他导出条件");
        }
        access.select(operator, saved.filters(), null);
        return saved.task();
    }

    private Saved load(String operator, String taskId) {
        var saved = db.query("SELECT * FROM result_export WHERE task_id=? AND operator_id=? FOR SHARE", (rs, n) -> {
            String url = "/api/v1/export-tasks/" + taskId;
            Instant expiry = rs.getTimestamp("expires_at").toInstant();
            if (!expiry.isAfter(Instant.now())) throw new CalculationException(410, "EXPORT_EXPIRED", "下载已过期，请重新导出");
            var task = new Export(taskId, "SUCCEEDED", rs.getString("version_id"), url, url + "/download", expiry);
            return new Saved(task, json.readValue(rs.getString("filters"), new TypeReference<Map<String,String>>() {}),
                    rs.getString("request_hash"));
        }, taskId, operator).stream().findFirst().orElseThrow(ResultAccess::missing);
        return saved;
    }

    @Transactional
    public Export task(String operator, String taskId) {
        var saved = load(operator, taskId);
        access.select(operator, saved.filters(), null);
        return saved.task();
    }

    @Transactional
    public byte[] download(String operator, String taskId, String trace) {
        Saved saved = load(operator, taskId);
        var selection = access.select(operator, saved.filters(), null);
        StringBuilder out = new StringBuilder("\uFEFFresult_id,version_id,version,period_id,cycle_id,employee_id,base_id,team_id,"
                + "qualification,group_code,participation_status,approved_event_count,event_points,attendance_points,raw_score,"
                + "work_months,raw_sum,bonus,total_score,flight_minutes,rank_no,group_size,grade,"
                + "publication_id,publication_status\r\n");
        query.each(selection, r -> {
            var version = selection.forBase(r.baseId());
            out.append(String.join(",", r.resultId(), text(r.versionId()), value(r.version()), text(r.periodId()),
                    text(r.cycleId()), text(r.employeeId()), text(r.baseId()), text(r.teamId()), text(r.qualification()),
                    text(r.groupCode()), r.participationStatus(), value(r.approvedEventCount()), value(r.eventPoints()),
                    value(r.attendancePoints()), value(r.rawScore()), value(r.workMonths()), value(r.rawSum()),
                    value(r.bonus()), value(r.totalScore()), value(r.flightMinutes()), value(r.rankNo()),
                    value(r.groupSize()), value(r.grade()), text(version.publicationId()),
                    version.publicationStatus())).append("\r\n");
        });
        audit(operator, "EXPORT_DOWNLOADED", saved.task().versionId(), trace);
        return out.toString().getBytes(StandardCharsets.UTF_8);
    }

    private void audit(String operator, String action, String versionId, String trace) {
        db.update("""
                INSERT INTO audit_log(audit_id,actor_id,action,task_id,trace_id)
                SELECT ?,?,?,task_id,? FROM result_version WHERE version_id=?
                """, UUID.randomUUID().toString(), operator, action, trace, versionId);
    }

    private static String value(Object v) {
        return Objects.toString(v, "");
    }

    // Escape only untrusted text. In particular, a negative numeric score remains a number.
    static String text(String input) {
        if (input == null) return "";
        String trimmed = input.stripLeading();
        if (!trimmed.isEmpty() && "=+-@".indexOf(trimmed.charAt(0)) >= 0) input = "'" + input;
        return "\"" + input.replace("\"", "\"\"") + "\"";
    }
}
