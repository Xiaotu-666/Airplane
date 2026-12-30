package com.cabin.performance.api;

import com.cabin.performance.application.CalculationException;
import java.util.ArrayList;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.RestController;

/**
 * Internal read-only projection for the workflow service's team pre-review and department review.
 * No result score is returned here; only version metadata and immutable team attribution.
 */
@RestController
@RequestMapping("/internal/v1/review-candidates")
public class WorkflowReviewController {
    private static final String CANDIDATE = """
            SELECT v.*, t.operator_id FROM result_version v JOIN calc_task t ON t.task_id=v.task_id
            """;
    private final JdbcTemplate db;

    public WorkflowReviewController(JdbcTemplate db) {
        this.db = db;
    }

    @GetMapping
    public Map<String, Object> list(@RequestParam(name = "period_id", defaultValue = "") String period,
                                    @RequestParam(name = "active_only", defaultValue = "false") boolean activeOnly) {
        StringBuilder sql = new StringBuilder(CANDIDATE).append(" WHERE 1=1");
        List<Object> args = new ArrayList<>();
        if (!period.isBlank()) {
            sql.append(" AND period_key=?");
            args.add(period);
        }
        if (activeOnly) sql.append(" AND calc_status='CALCULATED'");
        sql.append(" ORDER BY created_at DESC,period_key DESC,business_version DESC,version_id");
        List<Map<String, Object>> items = db.query(sql.toString(), (rs, n) -> row(rs), args.toArray());
        Map<String, List<String>> teams = teamsByVersion();
        for (Map<String, Object> item : items) {
            item.put("teams", teams.getOrDefault((String) item.get("version_id"), List.of()));
        }
        Map<String, Object> result = new LinkedHashMap<>();
        result.put("items", items);
        result.put("total", items.size());
        return result;
    }

    @GetMapping("/{versionId}")
    public Map<String, Object> one(@PathVariable String versionId) {
        List<Map<String, Object>> found = db.query(CANDIDATE + " WHERE v.version_id=?",
                (rs, n) -> row(rs), versionId);
        if (found.isEmpty()) throw new CalculationException(404, "VERSION_NOT_FOUND", "绩效结果版本不存在");
        Map<String, Object> item = found.getFirst();
        item.put("teams", teams(versionId));
        item.put("base_ids", db.queryForList("""
                SELECT DISTINCT base_id FROM result_detail WHERE version_id=? ORDER BY base_id
                """, String.class, versionId));
        return item;
    }

    private Map<String, Object> row(java.sql.ResultSet rs) throws java.sql.SQLException {
        Map<String, Object> item = new LinkedHashMap<>();
        item.put("version_id", rs.getString("version_id"));
        item.put("operator_id", rs.getString("operator_id"));
        item.put("period_id", rs.getString("period_key"));
        item.put("scope_type", rs.getString("scope_type"));
        item.put("scope_id", rs.getString("scope_id"));
        item.put("business_version", rs.getInt("business_version"));
        item.put("calc_status", rs.getString("calc_status"));
        var created = rs.getTimestamp("created_at");
        item.put("created_at", created == null ? null : created.toInstant().toString());
        return item;
    }

    private List<String> teams(String versionId) {
        return db.queryForList("""
                SELECT DISTINCT team_id FROM result_detail
                WHERE version_id=? AND team_id IS NOT NULL ORDER BY team_id
                """, String.class, versionId);
    }

    private Map<String, List<String>> teamsByVersion() {
        Map<String, List<String>> result = new LinkedHashMap<>();
        db.query("""
                SELECT DISTINCT version_id,team_id FROM result_detail
                WHERE team_id IS NOT NULL ORDER BY version_id,team_id
                """, rs -> {
            result.computeIfAbsent(rs.getString("version_id"), k -> new ArrayList<>()).add(rs.getString("team_id"));
        });
        return result;
    }
}
