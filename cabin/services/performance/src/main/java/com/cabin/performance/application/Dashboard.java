package com.cabin.performance.application;

import com.cabin.performance.application.ResultAccess.Selection;
import com.cabin.performance.application.ResultAccess.Version;
import org.springframework.jdbc.core.namedparam.NamedParameterJdbcTemplate;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.time.Instant;
import java.time.YearMonth;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;
import java.util.Optional;
import java.util.UUID;

import static com.cabin.performance.application.ResultQueries.points;

@Service
public class Dashboard {
    public record Trend(String periodId, String versionId, int participantCount, String averageScore) {}
    public record Group(String baseId, String groupCode, int participantCount, String averageScore) {}
    public record Category(String category, int count) {}
    public record Statistics(String versionId, Instant refreshedAt, int participantCount, int excludedCount,
                             String averageScore, String highestScore, String lowestScore, Map<String, Integer> gradeCounts,
                             List<Group> groups, List<Trend> trend, List<Category> categories,
                             Integer pendingEvents, Integer pendingAppeals, Integer assignedEmployeeCount,
                             Map<String, Instant> indicatorTimes, ResultAccess.ViewScope scope) {}
    private final ResultAccess access;
    private final NamedParameterJdbcTemplate db;

    private final DashboardIndicators indicators;
    private final Optional<DashboardSources> live;

    Dashboard(ResultAccess access, NamedParameterJdbcTemplate db, DashboardIndicators indicators,
              Optional<DashboardSources> live) {
        this.access = access;
        this.db = db;
        this.indicators = indicators;
        this.live = live;
    }

    @Transactional(readOnly = true)
    public Statistics read(String operator, Map<String, String> filters) {
        return read(operator, filters, UUID.randomUUID().toString());
    }

    @Transactional(readOnly = true)
    public Statistics read(String operator, Map<String, String> filters, String traceId) {
        Selection selected = access.select(operator, filters, null);
        if (selected == null) throw ResultAccess.missing();
        var args = selected.args();
        String where = selected.where();
        var version = selected.version();
        var sourceClient = live.orElse(null);
        var counts = sourceClient == null ? indicators.get(selected, filters.containsKey("status"))
                : liveCounts(sourceClient, selected, traceId);
        var groups = db.query("""
                SELECT d.base_id,d.group_code,COUNT(*) participants,AVG(d.total_score) average_score
                FROM result_detail d WHERE d.total_score IS NOT NULL AND
                """ + where + " GROUP BY d.base_id,d.group_code ORDER BY d.base_id,d.group_code",
                args, (rs, n) -> new Group(rs.getString(1), rs.getString(2), rs.getInt(3), points(rs.getBigDecimal(4))));
        var trend = version.monthly() ? monthlyTrend(operator, selected, filters) : cycleTrend(selected);
        String source = version.monthly()
                ? " JOIN result_source s ON s.version_id=d.version_id AND s.employee_id=d.employee_id "
                : """
                  JOIN aggregate_dependency a ON a.aggregate_version_id=d.version_id AND a.base_id=d.base_id
                  JOIN result_detail md ON md.version_id=a.monthly_version_id AND md.employee_id=d.employee_id
                    AND md.total_score IS NOT NULL AND md.team_id <=> d.team_id
                  JOIN result_source s ON s.version_id=md.version_id AND s.employee_id=md.employee_id
                  """;
        var categories = db.query("SELECT COALESCE(e.category,'UNCLASSIFIED') category,COUNT(*) n FROM result_detail d "
                + source + """
                JOIN JSON_TABLE(s.source_json,'$.event_revisions.*'
                    COLUMNS(category VARCHAR(64) PATH '$.category')) e ON TRUE
                WHERE d.total_score IS NOT NULL AND
                """ + where + " GROUP BY 1 ORDER BY n DESC,1", args,
                (rs, n) -> new Category(rs.getString(1), rs.getInt(2)));
        return db.queryForObject("""
                SELECT COUNT(d.total_score),COUNT(*)-COUNT(d.total_score),AVG(d.total_score),
                       MAX(d.total_score),MIN(d.total_score),COUNT(IF(d.grade='A',1,NULL)),
                       COUNT(IF(d.grade='B',1,NULL)),COUNT(IF(d.grade='C',1,NULL)),
                       COUNT(IF(d.grade='D',1,NULL)),COUNT(IF(d.grade='E',1,NULL))
                FROM result_detail d WHERE
                """ + where, args, (rs, n) -> new Statistics(selected.singleVersionId(), Instant.now(),
                rs.getInt(1), rs.getInt(2), points(rs.getBigDecimal(3)), points(rs.getBigDecimal(4)),
                points(rs.getBigDecimal(5)), Map.of("A", rs.getInt(6), "B", rs.getInt(7), "C", rs.getInt(8),
                "D", rs.getInt(9), "E", rs.getInt(10)), groups, trend, categories,
                counts.events(), counts.appeals(), counts.assigned(), counts.observedAt(), selected.scope()));
    }

    private DashboardIndicators.Counts liveCounts(DashboardSources client, Selection selected, String traceId) {
        var version = selected.version();
        List<String> employees = db.queryForList("SELECT d.employee_id FROM result_detail d WHERE " + selected.where(),
                selected.args(), String.class);
        List<String> periods = version.monthly() ? List.of(version.periodKey()) : db.queryForList("""
                SELECT DISTINCT period_id FROM aggregate_dependency WHERE aggregate_version_id=:version ORDER BY period_id
                """, Map.of("version",version.versionId()),String.class);
        return client.read(employees,periods,traceId);
    }

    // A published result compares only with official months. Preview months may use earlier publications.
    private List<Trend> monthlyTrend(String operator, Selection s, Map<String, String> filters) {
        Version v = s.version();
        if (v.publicationId() != null) {
            YearMonth end = YearMonth.parse(v.periodKey());
            var points = new ArrayList<Trend>();
            for (YearMonth month = end.minusMonths(11); month.isBefore(end); month = month.plusMonths(1)) {
                var historyFilters = new HashMap<>(filters);
                historyFilters.remove("version_id");
                historyFilters.remove("base_versions");
                historyFilters.put("period_id", month.toString());
                if (s.scope().baseId() != null) historyFilters.put("base_id", s.scope().baseId());
                var earlier = access.select(operator, historyFilters, true);
                if (earlier == null || earlier.version().publicationId() == null) continue;
                historicalPoint(month.toString(), earlier).ifPresent(points::add);
            }
            points.add(trendPoint(v.periodKey(), s));
            return points;
        }
        Map<String, String> months = new LinkedHashMap<>();
        months.put(v.periodKey(), v.versionId());
        for (var candidate : access.monthlyHistory(operator, s)) {
            months.putIfAbsent(candidate.periodKey(), candidate.versionId());
        }
        var args = new HashMap<>(s.args());
        args.put("version", months.values());
        return db.query("""
                SELECT v.period_key,v.version_id,COUNT(d.total_score),AVG(d.total_score)
                FROM result_detail d JOIN result_version v ON v.version_id=d.version_id WHERE
                """ + s.where()
                + " GROUP BY v.period_key,v.version_id ORDER BY v.period_key", args,
                (rs, n) -> new Trend(rs.getString(1), rs.getString(2), rs.getInt(3), points(rs.getBigDecimal(4))));
    }

    private Trend trendPoint(String period, Selection selected) {
        return db.queryForObject("SELECT COUNT(d.total_score),AVG(d.total_score) FROM result_detail d WHERE "
                + selected.where(), selected.args(),
                (rs, n) -> new Trend(period, selected.singleVersionId(), rs.getInt(1), points(rs.getBigDecimal(2))));
    }

    private Optional<Trend> historicalPoint(String period, Selection selected) {
        return db.query("SELECT COUNT(d.total_score),AVG(d.total_score) FROM result_detail d WHERE "
                + selected.where() + " HAVING COUNT(*)>0", selected.args(),
                (rs, n) -> new Trend(period, selected.singleVersionId(), rs.getInt(1), points(rs.getBigDecimal(2))))
                .stream().findFirst();
    }

    private List<Trend> cycleTrend(Selection s) {
        return db.query("""
                SELECT a.period_id,IF(COUNT(DISTINCT a.monthly_version_id)=1,MIN(a.monthly_version_id),NULL),
                       COUNT(m.total_score),AVG(m.total_score)
                FROM result_detail d JOIN aggregate_dependency a ON d.version_id=a.aggregate_version_id AND d.base_id=a.base_id
                JOIN result_detail m ON m.version_id=a.monthly_version_id AND m.employee_id=d.employee_id
                    AND m.team_id <=> d.team_id WHERE
                """ + s.where() + " GROUP BY a.period_id ORDER BY a.period_id", s.args(),
                (rs, n) -> new Trend(rs.getString(1), rs.getString(2), rs.getInt(3), points(rs.getBigDecimal(4))));
    }
}
