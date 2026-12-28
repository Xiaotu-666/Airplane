package com.cabin.performance.application;

import com.cabin.performance.application.ResultQueries.Paging;
import com.cabin.performance.application.ResultQueries.Result;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.jdbc.core.namedparam.NamedParameterJdbcTemplate;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import tools.jackson.databind.JsonNode;
import tools.jackson.databind.ObjectMapper;

import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

import static com.cabin.performance.application.ResultQueries.points;

@Service
public class ScoreExplanation {
    public record Line(String sourceType, String sourceId, String sourceRevision, String points, String explanation,
                       String scoringDate, String ruleId, String ruleVersion, String category, String appealId) {}
    public record Month(String periodId, String versionId, String resultId, String rawScore, String attendancePoints,
                        String totalScore, int flightMinutes) {}
    public record Evidence(Result result, String formula, String ranking, String ruleSetVersion,
                           String personnelSnapshotId, String eventSnapshotId, List<Line> items,
                           int page, int pageSize, int total, List<Month> months) {}
    private final ResultAccess access;
    private final JdbcTemplate db;
    private final NamedParameterJdbcTemplate named;
    private final ObjectMapper json;

    ScoreExplanation(ResultAccess access, JdbcTemplate db, NamedParameterJdbcTemplate named, ObjectMapper json) {
        this.access = access;
        this.db = db;
        this.named = named;
        this.json = json;
    }

    @Transactional(readOnly = true)
    public Evidence sources(String operator, String id, Map<String, String> params) {
        if (!id.matches("[1-9][0-9]{0,18}")) throw ResultAccess.missing();
        var page = Paging.from(params);
        String versionId = db.queryForList("SELECT version_id FROM result_detail WHERE result_id=?", String.class, id)
                .stream().findFirst().orElseThrow(ResultAccess::missing);
        if (!versionId.equals(params.getOrDefault("version_id", versionId))) throw ResultAccess.missing();
        var selection = access.select(operator, Map.of("version_id", versionId), null);
        var args = new HashMap<>(selection.args());
        args.put("result", id);
        Result row = named.query("SELECT d.* FROM result_detail d WHERE d.result_id=:result AND " + selection.where(),
                args, (rs, n) -> ResultQueries.row(rs, selection.version()))
                .stream().findFirst().orElseThrow(ResultAccess::denied);
        String ranking = row.rankNo() == null ? "未参评，无名次和等级" :
                row.baseId() + " · " + row.groupCode() + " 组共 " + row.groupSize() + " 人，第 " + row.rankNo()
                + " 名，等级 " + row.grade() + "。按总分、飞行分钟降序，两项相同并列，等级跨界从优。"
                + (row.groupCode().equals(row.qualification()) ? "" : "原资格 " + row.qualification()
                + " 按不足 35 人逐级合并的规则进入本组。");
        if (row.cycleId() != null) {
            String formula = row.workMonths() == 0 ? "周期工作月为 0，不参评" :
                    "100 + (" + row.rawSum() + " + " + row.bonus() + ") ÷ " + row.workMonths()
                    + " = " + row.totalScore() + "。全部 " + (row.cycleId().endsWith("-Y") ? "12 个月全勤加 4 分，不叠加半年奖。" : "6 个月全勤加 2 分。");
            var months = db.query("""
                    SELECT a.period_id,d.version_id,d.result_id,d.raw_score,d.attendance_points,d.total_score,
                           d.flight_minutes,d.team_id FROM aggregate_dependency a
                    JOIN result_detail d ON d.version_id=a.monthly_version_id AND d.base_id=a.base_id
                    WHERE a.aggregate_version_id=? AND a.base_id=? AND d.employee_id=? ORDER BY a.period_id
                    """, (rs, n) -> {
                if (args.containsKey("team_id") && !args.get("team_id").equals(rs.getString("team_id"))) {
                    throw ResultAccess.denied();
                }
                return new Month(rs.getString(1), rs.getString(2), rs.getString(3),
                        points(rs.getBigDecimal(4)), points(rs.getBigDecimal(5)), points(rs.getBigDecimal(6)), rs.getInt(7));
            }, versionId, row.baseId(), row.employeeId());
            return new Evidence(row, formula, ranking, null, null, null, List.of(), page.page(), page.size(), 0, months);
        }
        return db.queryForObject("""
                SELECT s.source_json,m.personnel_snapshot_id,m.event_snapshot_id,m.personnel_version,m.event_version,
                       t.request_json->>'$.rule_set_version' AS rule_set
                FROM result_source s JOIN input_manifest m USING(version_id)
                JOIN result_version v USING(version_id) JOIN calc_task t ON t.task_id=v.task_id
                WHERE s.version_id=? AND s.employee_id=?
                """, (rs, n) -> {
            JsonNode data = json.readTree(rs.getString("source_json"));
            JsonNode attendance = data.path("attendance");
            boolean participating = row.totalScore() != null;
            String formula = participating ? "100 + (" + row.eventPoints() + ") + " + row.attendancePoints()
                    + " = " + row.totalScore() : "工作天数为 0，不计总分。事件仅留作来源记录。";
            List<Line> lines = new ArrayList<>();
            lines.add(new Line("ATTENDANCE", rs.getString("personnel_snapshot_id"),
                    data.path("attendance_revision_id").asString(rs.getString("personnel_version")),
                    row.attendancePoints(), "工作 " + attendance.path("duty_days").asInt() + " 天，缺勤 "
                    + attendance.path("absence_days").asInt() + " 天，"
                    + ("1.00".equals(row.attendancePoints()) ? "全勤加 1 分" : "无全勤加分"),
                    null, null, null, null, null));
            for (JsonNode event : data.path("events")) {
                String eventId = event.path("event_id").asString();
                var revision = data.path("event_revisions").path(eventId);
                boolean document = "DOCUMENT".equals(event.path("source_type").asString());
                String date = event.path(document ? "issued_on" : "received_on").asString();
                lines.add(new Line("EVENT", eventId, revision.path("revision_id").asString(rs.getString("event_version")),
                        points(event.path("points").decimalValue()), (document ? "公文按发文日" : "通知按接收日")
                        + " " + date + " 归入 " + row.periodId() + (participating ? "，审核通过" : "，未计入总分"),
                        date, revision.path("rule_id").asString(null), revision.path("rule_version").asString(null),
                        revision.path("category").asString(null), revision.path("appeal_id").asString(null)));
            }
            return new Evidence(row, formula, ranking, rs.getString("rule_set"),
                    rs.getString("personnel_snapshot_id"), rs.getString("event_snapshot_id"),
                    page.slice(lines, versionId).items(), page.page(), page.size(), lines.size(), List.of());
        }, versionId, row.employeeId());
    }
}
