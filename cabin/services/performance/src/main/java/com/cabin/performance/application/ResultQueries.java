package com.cabin.performance.application;

import com.cabin.performance.application.ResultAccess.Selection;
import com.cabin.performance.application.ResultAccess.Version;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.jdbc.core.namedparam.NamedParameterJdbcTemplate;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.math.BigDecimal;
import java.math.RoundingMode;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.time.Instant;
import java.util.HashMap;
import java.util.List;
import java.util.Map;
import java.util.function.Consumer;

import static com.cabin.performance.application.CalculationService.invalid;

@Service
@Transactional(readOnly = true)
public class ResultQueries {
    public record Result(String resultId, String versionId, int version, String periodId, String cycleId,
                         String employeeId, String baseId, String teamId, String qualification, String groupCode,
                         Integer approvedEventCount, String eventPoints, String attendancePoints, String rawScore,
                         Integer workMonths, String rawSum, String bonus, String totalScore, int flightMinutes,
                         Integer rankNo, Integer groupSize, String grade, String participationStatus) {}

    public record Page<T>(List<T> items, int page, int pageSize, long total, String versionId,
                          ResultAccess.ViewScope scope) {}
    record Paging(int page, int size) {
        static Paging from(Map<String, String> params) {
            try {
                int page = Integer.parseInt(params.getOrDefault("page", "1"));
                int size = Integer.parseInt(params.getOrDefault("page_size", "20"));
                if (page > 0 && size >= 1 && size <= 100) return new Paging(page, size);
            } catch (NumberFormatException ignored) { }
            throw invalid("INVALID_PAGE", "页码从 1 开始，每页 1 至 100 条");
        }
        long offset() { return (long)(page - 1) * size; }

        <T> Page<T> slice(List<T> all, String versionId) {
            int from = (int)Math.min(offset(), all.size());
            return new Page<>(all.subList(from, Math.min(all.size(), from + size)), page, size, all.size(), versionId, null);
        }
    }

    private static final String ORDER = """
             ORDER BY d.base_id, d.group_code IS NULL, d.group_code, d.rank_no, d.employee_id
            """;
    private final ResultAccess access;
    private final NamedParameterJdbcTemplate named;
    private final JdbcTemplate db;
    private final boolean remote;

    ResultQueries(ResultAccess access, NamedParameterJdbcTemplate named, JdbcTemplate db,
                  @Value("${performance.sources.enabled}") boolean remote) {
        this.access = access;
        this.named = named;
        this.db = db;
        this.remote = remote;
    }

    static String points(BigDecimal value) {
        return value == null ? null : value.setScale(2, RoundingMode.HALF_UP).toPlainString();
    }

    static Result row(ResultSet rs, Version v) throws SQLException {
        var total = points(rs.getBigDecimal("total_score"));
        return new Result(rs.getString("result_id"), v.versionId(), v.version(),
                v.monthly() ? v.periodKey() : null, v.monthly() ? null : v.periodKey(),
                rs.getString("employee_id"), rs.getString("base_id"), rs.getString("team_id"),
                rs.getString("qualification"), rs.getString("group_code"),
                rs.getObject("approved_event_count", Integer.class), points(rs.getBigDecimal("event_points")),
                points(rs.getBigDecimal("attendance_points")), points(rs.getBigDecimal("raw_score")),
                rs.getObject("work_months", Integer.class), points(rs.getBigDecimal("raw_sum")),
                points(rs.getBigDecimal("bonus")), total, rs.getInt("flight_minutes"),
                rs.getObject("rank_no", Integer.class), rs.getObject("group_size", Integer.class),
                rs.getString("grade"), total == null ? "NOT_PARTICIPATING" : "PARTICIPATING");
    }

    public Page<Result> results(String operator, Map<String, String> filters, boolean monthly) {
        Paging page = Paging.from(filters);
        if (filters.containsKey(monthly ? "cycle_id" : "period_id")) {
            throw invalid("INVALID_FILTER", "选择的接口与周期类型不一致");
        }
        Selection s = access.select(operator, filters, monthly);
        if (s == null) return new Page<>(List.of(), page.page(), page.size(), 0, null, null);
        String from = " FROM result_detail d WHERE " + s.where();
        var args = new HashMap<>(s.args());
        args.put("limit", page.size());
        args.put("offset", page.offset());
        long count = named.queryForObject("SELECT COUNT(*)" + from, args, Long.class);
        var rows = named.query("SELECT d.*" + from + ORDER + " LIMIT :limit OFFSET :offset", args,
                (rs, n) -> row(rs, s.forBase(rs.getString("base_id"))));
        return new Page<>(rows, page.page(), page.size(), count, s.singleVersionId(), s.scope());
    }

    void each(Selection s, Consumer<Result> consume) {
        named.query("SELECT d.* FROM result_detail d WHERE " + s.where() + ORDER, s.args(),
                (org.springframework.jdbc.core.RowCallbackHandler) rs -> consume.accept(row(rs, s.forBase(rs.getString("base_id")))));
    }

    public record Period(String periodId, String ruleSetVersion) {}
    public record Context(String operator, String scopeType, String scopeId, boolean remote, List<Period> periods) {}

    public Context context(String operator) {
        return new Context(operator, access.grant(), access.scopeId(), remote,
                db.query("SELECT period_id,rule_set_version FROM periods ORDER BY period_id",
                        (rs, n) -> new Period(rs.getString(1), rs.getString(2))));
    }

    public record Job(String taskId, String operation, String periodKey, String scopeType, String scopeId,
                      String requestedTeamId, String stage, String status, String failureCode, String failureMessage,
                      String versionId, Integer version, String traceId, Instant createdAt) {}

    public Page<Job> jobs(String operator, Map<String, String> filters) {
        if ("SELF".equals(access.grant())) throw ResultAccess.denied();
        Paging page = Paging.from(filters);
        String grant = switch (access.grant()) {
            case "ALL" -> "TRUE";
            case "BASE" -> "t.scope_type='BASE' AND t.scope_id=:scope";
            default -> "t.requested_team_id=:scope";
        };
        String from = """
                FROM calc_task t LEFT JOIN result_version v ON v.task_id=t.task_id
                WHERE t.operator_id=:operator AND
                """ + grant;
        Map<String, Object> args = Map.of("operator", operator, "scope", access.scopeId(),
                "limit", page.size(), "offset", page.offset());
        var rows = named.query("""
                SELECT t.task_id,t.operation,t.period_key,t.scope_type,t.scope_id,t.requested_team_id,
                       t.stage,t.status,t.failure_code,t.trace_id,t.created_at,v.version_id,v.business_version,
                       CASE WHEN t.requested_team_id IS NOT NULL AND t.failure_code IS NOT NULL THEN
                       '基地核算失败，请联系基地管理员核对输入' ELSE t.failure_message END failure_message
                """ + from + " ORDER BY t.created_at DESC,t.task_id LIMIT :limit OFFSET :offset", args,
                (rs, n) -> new Job(rs.getString("task_id"), rs.getString("operation"), rs.getString("period_key"),
                        rs.getString("scope_type"), rs.getString("scope_id"), rs.getString("requested_team_id"),
                        rs.getString("stage"), rs.getString("status"), rs.getString("failure_code"),
                        rs.getString("failure_message"), rs.getString("version_id"), rs.getObject("business_version", Integer.class),
                        rs.getString("trace_id"), rs.getTimestamp("created_at").toInstant()));
        return new Page<>(rows, page.page(), page.size(),
                named.queryForObject("SELECT COUNT(*) " + from, args, Long.class), null, null);
    }
}
