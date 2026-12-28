package com.cabin.performance.application;

import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.sql.Timestamp;
import java.time.Instant;
import java.time.temporal.ChronoUnit;
import java.util.HashMap;
import java.util.Map;
import java.util.Set;

import static com.cabin.performance.application.CalculationService.invalid;

@Service
public class DashboardIndicators {
    public record Reading(String scopeType, String scopeId, Integer count, Instant observedAt) {}
    private record Value(String provider, int count, Instant observedAt) {}
    record Counts(Integer events, Integer appeals, Integer assigned, Map<String, Instant> observedAt) {}

    private final JdbcTemplate db;

    DashboardIndicators(JdbcTemplate db) {
        this.db = db;
    }

    /** Only the authenticated provider owns its counter, and old messages cannot roll it back. */
    @Transactional
    public void record(String provider, String versionId, Reading reading) {
        if (!Set.of("event", "personnel", "workflow").contains(provider)) throw ResultAccess.denied();
        if (reading.count() == null || reading.count() < 0 || reading.observedAt() == null
                || reading.observedAt().isAfter(Instant.now().plusSeconds(60))) {
            throw invalid("INVALID_INDICATOR", "统计数值或统计时间无效");
        }
        String type = CalculationService.required(reading.scopeType(), 8);
        String id = CalculationService.required(reading.scopeId(), 64);
        String constraint = switch (type) {
            case "TEAM" -> "d.team_id=?";
            case "BASE" -> "d.base_id=?";
            case "ALL" -> "v.scope_type='ALL' AND v.scope_id=?";
            default -> throw invalid("INVALID_SCOPE", "统计范围仅支持公司、基地和队别");
        };
        if (db.queryForList("""
                SELECT v.version_id FROM result_version v JOIN result_detail d ON v.version_id=d.version_id
                WHERE v.version_id=? AND
                """ + constraint + " LIMIT 1", String.class, versionId, id).isEmpty()) throw ResultAccess.missing();
        Timestamp at = Timestamp.from(reading.observedAt().truncatedTo(ChronoUnit.MICROS));
        db.update("""
                INSERT INTO dashboard_indicator(version_id,scope_type,scope_id,provider,amount,observed_at)
                VALUES(?,?,?,?,?,?) AS incoming ON DUPLICATE KEY UPDATE
                amount=IF(incoming.observed_at>dashboard_indicator.observed_at,incoming.amount,dashboard_indicator.amount),
                observed_at=GREATEST(incoming.observed_at,dashboard_indicator.observed_at)
                """, versionId, type, id, provider, reading.count(), at);
    }

    Counts get(ResultAccess.Selection selection, boolean participationFilter) {
        var f = selection.args();
        // A group, grade, qualification or individual subset has no matching organization-wide counter.
        if (participationFilter || !Set.of("version","base_id","team_id").containsAll(f.keySet())) {
            return new Counts(null, null, null, Map.of());
        }
        if (f.containsKey("base_id") && f.containsKey("team_id") && db.queryForList("""
                SELECT 1 FROM result_detail WHERE version_id=? AND base_id=? AND team_id=? LIMIT 1
                """, Integer.class, selection.version().versionId(), f.get("base_id"), f.get("team_id")).isEmpty()) {
            return new Counts(null, null, null, Map.of());
        }
        String type = selection.version().scopeType();
        String scope = selection.version().scopeId();
        if (f.containsKey("team_id")) {
            type = "TEAM";
            scope = f.get("team_id").toString();
        } else if (f.containsKey("base_id")) {
            type = "BASE";
            scope = f.get("base_id").toString();
        }
        var values = db.query("""
                SELECT provider,amount,observed_at FROM dashboard_indicator
                WHERE version_id=? AND scope_type=? AND scope_id=?
                """, (rs, n) -> new Value(rs.getString(1),rs.getInt(2),rs.getTimestamp(3).toInstant()),
                selection.version().versionId(), type, scope);
        Map<String,Integer> counts = new HashMap<>();
        Map<String,Instant> times = new HashMap<>();
        for (var value : values) {
            counts.put(value.provider(), value.count());
            times.put(value.provider(), value.observedAt());
        }
        return new Counts(counts.get("event"), counts.get("workflow"), counts.get("personnel"), times);
    }
}
