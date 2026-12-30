package com.cabin.performance.application;

import org.springframework.beans.factory.annotation.Value;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.jdbc.core.RowMapper;
import org.springframework.jdbc.core.namedparam.NamedParameterJdbcTemplate;
import org.springframework.stereotype.Component;
import org.springframework.transaction.annotation.Transactional;

import java.time.Instant;
import java.time.YearMonth;
import java.util.ArrayList;
import java.util.Collection;
import java.util.Comparator;
import java.util.HashMap;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;
import java.util.Set;

import static com.cabin.performance.application.CalculationService.invalid;
import static com.cabin.performance.application.CalculationService.required;

/** Resolve the caller's grant and a single immutable version before any row query. */
@Component
public class ResultAccess {
    public record Version(String versionId, String periodKey, String scopeType, String scopeId, int version,
                          String calcStatus, String publicationId, String publicationStatus, String requestedTeamId,
                          Instant createdAt, long publicationStartMs, long publicationSequence) {
        boolean monthly() { return periodKey.matches("[0-9]{4}-[0-9]{2}"); }
        String previewTeamId() { return publicationId == null ? requestedTeamId : null; }
        boolean currentPublication() {
            return "PUBLICIZED".equals(publicationStatus) || "FINALIZED".equals(publicationStatus);
        }
    }

    /** Version metadata identifies the initiating team. These IDs describe the rows actually selected. */
    public record ViewScope(Version version, String baseId, String teamId, String employeeId,
                            Map<String, String> baseVersions, Map<String, String> basePublications) {}
    record Selection(Version version, String where, Map<String, Object> args, Map<String, Version> baseVersions) {
        Version forBase(String base) {
            return baseVersions.getOrDefault(base, version);
        }

        String singleVersionId() {
            return baseVersions.values().stream().map(Version::versionId).distinct().limit(2).count() > 1
                    ? null : version.versionId();
        }

        ViewScope scope() {
            String base = baseVersions.isEmpty() && "BASE".equals(version.scopeType())
                    ? version.scopeId() : (String) args.get("base_id");
            var mapping = new LinkedHashMap<String, String>();
            var publications = new LinkedHashMap<String, String>();
            baseVersions.forEach((key, value) -> {
                mapping.put(key, value.versionId());
                publications.put(key, value.publicationId());
            });
            return new ViewScope(version, base, (String) args.get("team_id"), (String) args.get("employee_id"),
                    mapping, publications);
        }
    }
    public record Publication(String publicationId, String status, int version, long startMs, long sequenceNo) {
        public Publication(String publicationId, String status, int version) {
            this(publicationId, status, version, 0, 0);
        }
    }

    private static final Set<String> FIELDS = Set.of("period_id", "cycle_id", "version_id", "base_versions", "base_id", "team_id",
            "employee_id", "qualification", "group_code", "grade", "status", "event_category", "page", "page_size");
    private static final List<String> SCOPE_FIELDS = List.of("base_id", "team_id", "employee_id");
    private static final Set<String> QUALIFICATIONS = Set.of("MANAGER","CABIN","CREW","PROBATION","TRAINEE");
    private final NamedParameterJdbcTemplate named;
    private final JdbcTemplate db;
    private final String configuredGrant;
    private final String configuredScopeId;

    ResultAccess(NamedParameterJdbcTemplate named, JdbcTemplate db,
                 @Value("${performance.operator-scope}") String scope) {
        this.named = named;
        this.db = db;
        if (!scope.matches("ALL:CO-SIM|(BASE|TEAM|SELF):[^: ]{1,64}")) {
            throw new IllegalArgumentException("未配置有效的绩效查询授权范围");
        }
        configuredGrant = scope.split(":", 2)[0];
        configuredScopeId = scope.split(":", 2)[1];
    }

    /** The gateway may narrow this request to the authenticated user's role scope. */
    String grant() {
        GatewayScope.Scope effective = GatewayScope.current();
        return effective == null ? configuredGrant : effective.grant();
    }

    String scopeId() {
        GatewayScope.Scope effective = GatewayScope.current();
        return effective == null ? configuredScopeId : effective.scopeId();
    }

    private boolean reviewingCandidate() {
        GatewayScope.Scope effective = GatewayScope.current();
        return effective != null && Set.of("DEPT_REVIEWER", "TEAM_LEADER").contains(effective.role());
    }

    static CalculationException denied() {
        return new CalculationException(403, "SCOPE_FORBIDDEN", "无权查看该范围的绩效数据");
    }

    static CalculationException missing() {
        return new CalculationException(404, "RESULT_NOT_FOUND", "该版本或结果不存在");
    }

    private static void validate(Map<String, String> filters) {
        for (var entry : filters.entrySet()) {
            String key = entry.getKey();
            String value = required(entry.getValue(), "base_versions".equals(key) ? 8000 : 64);
            boolean valid = FIELDS.contains(key) && switch (key) {
                case "period_id" -> value.matches("[0-9]{4}-(0[1-9]|1[0-2])");
                case "cycle_id" -> value.matches("[0-9]{4}-(H1|H2|Y)");
                case "grade" -> value.matches("[A-E]");
                case "qualification", "group_code" -> QUALIFICATIONS.contains(value);
                case "status" -> Set.of("PARTICIPATING", "NOT_PARTICIPATING").contains(value);
                case "base_versions" -> value.matches("[A-Za-z0-9._-]+:[A-Za-z0-9._-]+(,[A-Za-z0-9._-]+:[A-Za-z0-9._-]+)*");
                case "event_category" -> value.matches("[A-Z][A-Z0-9_]{0,63}");
                default -> true;
            };
            if (!valid) {
                throw invalid("INVALID_FILTER", "不支持的查询字段或值 " + key);
            }
        }
        if (filters.containsKey("period_id") && filters.containsKey("cycle_id")) {
            throw invalid("INVALID_FILTER", "考核月和汇总周期不能同时指定");
        }
        if (filters.containsKey("base_versions") && (filters.containsKey("version_id")
                || !filters.containsKey("period_id") && !filters.containsKey("cycle_id"))) {
            throw invalid("INVALID_FILTER", "逐基地版本需指定所属月份或周期");
        }
    }

    private static final String VERSION_SELECT = """
                SELECT v.*, p.publication_id, p.status AS published, p.start_ms,p.sequence_no,
                       COALESCE(t.requested_team_id,ot.requested_team_id) AS team
                FROM result_version v JOIN calc_task t ON t.task_id=v.task_id
                LEFT JOIN performance_publication p ON p.version_id=v.version_id
                LEFT JOIN result_version ov ON ov.version_id=t.original_version_id
                LEFT JOIN calc_task ot ON ot.task_id=ov.task_id
                """;
    private static final RowMapper<Version> VERSION_ROW = (rs, n) -> new Version(rs.getString("version_id"),
            rs.getString("period_key"), rs.getString("scope_type"), rs.getString("scope_id"),
            rs.getInt("business_version"), rs.getString("calc_status"), rs.getString("publication_id"),
            rs.getString("published"), rs.getString("team"), rs.getTimestamp("created_at").toInstant(),
            rs.getLong("start_ms"), rs.getLong("sequence_no"));

    /** A private candidate belongs to its operator. Workflow corrections inherit the origin's ownership. */
    private StringBuilder visibleVersions(String operator, Map<String, String> filters, Map<String, Object> params) {
        params.put("operator", operator);
        params.put("scope", scopeId());
        params.put("reviewer", reviewingCandidate());
        StringBuilder sql = new StringBuilder(VERSION_SELECT).append("""
                WHERE (p.version_id IS NOT NULL OR
                    (:reviewer AND v.calc_status='CALCULATED') OR
                    (COALESCE(ot.operator_id,t.operator_id)=:operator AND
                """);
        sql.append(switch (grant()) {
            case "ALL" -> "TRUE";
            case "BASE" -> "v.scope_type='BASE' AND v.scope_id=:scope";
            case "TEAM" -> "COALESCE(t.requested_team_id,ot.requested_team_id)=:scope";
            default -> "FALSE";
        }).append(")) ");
        restrictToRoster(sql, params, filters);
        return sql;
    }

    public List<Version> versions(String operator, Map<String, String> filters) {
        validate(filters);
        Map<String, Object> params = new HashMap<>();
        StringBuilder sql = visibleVersions(operator, filters, params);
        if (filters.containsKey("version_id")) {
            sql.append(" AND v.version_id=:id");
            params.put("id", filters.get("version_id"));
        }
        String period = filters.getOrDefault("period_id", filters.get("cycle_id"));
        if (period != null) {
            sql.append(" AND v.period_key=:period");
            params.put("period", period);
        }
        sql.append(" ORDER BY v.period_key DESC, v.created_at DESC, v.business_version DESC, v.version_id");
        return named.query(sql.toString(), params, VERSION_ROW);
    }

    // Earlier official months can have different initiating teams. A private team preview can
    // only supply a trend point when the detail query is already limited to that same team.
    List<Version> monthlyHistory(String operator, Selection current) {
        Version end = current.version();
        Map<String, String> roster = new HashMap<>();
        for (String field : SCOPE_FIELDS) {
            if (current.args().containsKey(field)) roster.put(field, (String) current.args().get(field));
        }
        Map<String, Object> params = new HashMap<>();
        StringBuilder sql = visibleVersions(operator, roster, params);
        params.put("type", end.scopeType());
        params.put("area", end.scopeId());
        params.put("start", YearMonth.parse(end.periodKey()).minusMonths(11).toString());
        params.put("end", end.periodKey());
        sql.append("""
                AND t.operation='MONTHLY' AND v.scope_type=:type AND v.scope_id=:area
                AND v.period_key>=:start AND v.period_key<:end
                AND (p.status IN ('PUBLICIZED','FINALIZED')
                """);
        if (end.publicationId() == null) {
            params.put("selectedTeam", current.scope().teamId());
            sql.append("""
                    OR (p.version_id IS NULL AND v.calc_status='CALCULATED'
                        AND (COALESCE(t.requested_team_id,ot.requested_team_id) IS NULL
                             OR COALESCE(t.requested_team_id,ot.requested_team_id)=:selectedTeam))
                    """);
        }
        sql.append(") ORDER BY v.period_key DESC,p.version_id IS NULL,v.business_version DESC");
        return named.query(sql.toString(), params, VERSION_ROW);
    }

    // The selector has an authorized request scope. The worker also knows the resolved base for TEAM.
    List<Version> aggregateInputs(String operator, String cycle, String type, String scope, boolean remote) {
        boolean team = "TEAM".equals(type);
        return months(operator, cycle, team ? "BASE" : type, team ? null : scope, team ? scope : null, remote, null);
    }

    void checkAggregateInputs(CalculationWorker.Job job, Collection<String> ids) {
        var matches = job.rebuildVersionId() == null ? months(job.operator(), job.periodKey(), job.scopeType(),
                job.scopeId(), job.teamId(), job.remoteInput(), ids) : rebuildInputs(job, ids);
        if (matches.size() != ids.size()) {
            throw invalid("INVALID_MONTHLY_VERSION", "月度版本缺失、已被替代或不在可汇总范围内");
        }
        for (Version version : matches) {
            if (!"CALCULATED".equals(version.calcStatus())) {
                throw new CalculationException(409, "SOURCE_STALE", version.periodKey() + " 月度版本已过期，请重新选择");
            }
        }
    }

    private List<Version> rebuildInputs(CalculationWorker.Job job, Collection<String> ids) {
        // A rebuild can reuse only the authorized original cycle's own dependencies and their
        // recorded replacements. A newly calculated replacement does not require a new publication.
        return named.query(VERSION_SELECT + """
                WHERE v.scope_type=:type AND v.scope_id=:scope AND t.remote_input=:remote
                  AND v.version_id IN (:ids)
                  AND v.version_id IN (
                      SELECT COALESCE(m.replacement_version_id,m.version_id)
                      FROM aggregate_dependency d JOIN result_version m ON m.version_id=d.monthly_version_id
                      WHERE d.aggregate_version_id=:origin
                  )
                """, Map.of("type", job.scopeType(), "scope", job.scopeId(), "remote", job.remoteInput(),
                "ids", ids, "origin", job.rebuildVersionId()), VERSION_ROW);
    }

    // Viewing historical results does not confer the right to reuse them in a new calculation.
    private List<Version> months(String operator, String cycle, String type, String scope, String team,
                                 boolean remote, Collection<String> ids) {
        String year = cycle.substring(0, 4);
        Map<String, Object> params = new HashMap<>();
        params.put("start", year + (cycle.endsWith("H2") ? "-07" : "-01"));
        params.put("end", year + (cycle.endsWith("H1") ? "-06" : "-12"));
        params.put("type", type);
        params.put("scope", scope);
        params.put("team", team);
        params.put("operator", operator);
        params.put("remote", remote);
        StringBuilder sql = new StringBuilder(VERSION_SELECT).append("""
                WHERE t.operation='MONTHLY' AND t.remote_input=:remote
                  AND v.period_key BETWEEN :start AND :end AND v.scope_type=:type
                  AND (p.status IN ('PUBLICIZED','FINALIZED') OR
                       (p.version_id IS NULL AND COALESCE(ot.operator_id,t.operator_id)=:operator
                        AND COALESCE(t.requested_team_id,ot.requested_team_id) <=> :team))
                """);
        if (scope != null) sql.append(" AND v.scope_id=:scope");
        if (team != null) {
            sql.append(" AND EXISTS (SELECT 1 FROM result_detail r WHERE r.version_id=v.version_id AND r.team_id=:team)");
        }
        if (ids == null) {
            sql.append(" AND v.calc_status='CALCULATED' ORDER BY v.period_key,v.business_version DESC");
        } else {
            sql.append(" AND v.version_id IN (:ids)");
            params.put("ids", ids);
        }
        return named.query(sql.toString(), params, VERSION_ROW);
    }

    // Resolve an unpinned request against the roster stored with each version. The grant and
    // the requested employee/team must match the same row, even in a company-wide publication.
    private void restrictToRoster(StringBuilder sql, Map<String, Object> params, Map<String, String> filters) {
        String grantedField = switch (grant()) {
            case "BASE" -> "base_id";
            case "TEAM" -> "team_id";
            case "SELF" -> "employee_id";
            default -> null;
        };
        boolean pinned = filters.containsKey("version_id");
        List<String> conditions = new ArrayList<>();
        for (String field : SCOPE_FIELDS) {
            String value = filters.get(field);
            if (field.equals(grantedField)) {
                if (value != null && !scopeId().equals(value)) throw denied();
                value = scopeId();
            } else if (pinned) {
                // A filter with no rows in an explicitly chosen version must not change the version.
                continue;
            }
            if (value != null) {
                conditions.add("r." + field + "=:" + field);
                params.put(field, value);
            }
        }
        if (conditions.isEmpty()) return;
        sql.append("""
                 AND EXISTS (SELECT 1 FROM result_detail r WHERE r.version_id=v.version_id
                    AND (:reviewer OR p.version_id IS NOT NULL OR COALESCE(t.requested_team_id,ot.requested_team_id) IS NULL
                         OR r.team_id=COALESCE(t.requested_team_id,ot.requested_team_id))
                    AND
                """).append(String.join(" AND ", conditions)).append(") ");
    }

    private Version automaticVersion(List<Version> matches, Map<String, String> filters) {
        var published = matches.stream().filter(Version::currentPublication).toList();
        var choices = published.isEmpty() ? matches : published;
        if (choices.size() == 1) return choices.getFirst();
        if ("ALL".equals(grant()) && SCOPE_FIELDS.stream().noneMatch(filters::containsKey)) {
            var company = choices.stream().filter(v -> "ALL".equals(v.scopeType())).findFirst();
            if (company.isPresent()) return company.get();
        }
        // Pagination and downloads bind to one version. Never silently return one of several bases.
        if (choices.stream().filter(v -> "BASE".equals(v.scopeType()))
                .map(Version::scopeId).distinct().limit(2).count() > 1) {
            throw invalid("AMBIGUOUS_SCOPE", "该周期有多个基地的结果，请填写基地、队别或员工编号，或指定核算版本");
        }
        return choices.getFirst();
    }

    Selection select(String operator, Map<String, String> filters, Boolean monthly) {
        if (!filters.containsKey("version_id") && !filters.containsKey("period_id") && !filters.containsKey("cycle_id")) {
            throw invalid("INVALID_FILTER", "请指定月份、周期或版本");
        }
        var candidates = versions(operator, filters);
        boolean pinned = filters.containsKey("version_id");
        if (pinned && candidates.isEmpty()) {
            throw missing();
        }
        // Prefer a current publication. Only an explicit ID may select a superseded or stale historical result.
        var matches = candidates.stream().filter(v -> monthly == null || v.monthly() == monthly)
                .filter(v -> !filters.containsKey("base_id") || "ALL".equals(v.scopeType())
                        || v.scopeId().equals(filters.get("base_id")))
                .filter(v -> pinned || v.currentPublication()
                        || (v.publicationId() == null && "CALCULATED".equals(v.calcStatus())))
                .toList();
        if (matches.isEmpty()) {
            if (pinned) throw invalid("INVALID_FILTER", "结果版本与请求类型或范围不匹配");
            return null;
        }
        Version version = matches.getFirst();
        Map<String, Version> official = Map.of();
        if (!pinned) {
            String period = filters.getOrDefault("period_id", filters.get("cycle_id"));
            if (filters.containsKey("base_versions")) {
                official = pinnedBaseVersions(operator, filters, period);
            } else if (matches.stream().anyMatch(Version::currentPublication)) {
                official = effectiveVersions(period);
            }
            version = official.values().stream().findFirst().orElseGet(() -> automaticVersion(matches, filters));
        }
        Map<String, Object> args = new HashMap<>();
        List<String> clauses = new ArrayList<>();
        List<String> authorized = new ArrayList<>();
        if ("SELF".equals(grant())) args.put("employee_id", scopeId());
        if ("TEAM".equals(grant())) args.put("team_id", scopeId());
        if ("BASE".equals(grant())) args.put("base_id", scopeId());
        if (official.isEmpty() && !reviewingCandidate() && version.previewTeamId() != null) {
            args.put("team_id", version.previewTeamId());
        }
        for (String field : List.of("employee_id","team_id","base_id","qualification","group_code","grade")) {
            String filter = filters.get(field);
            if (filter != null && args.containsKey(field) && !args.get(field).equals(filter)) throw denied();
            if (filter != null) args.put(field, filter);
            if (args.containsKey(field)) {
                String predicate = "d." + field + "=:" + field;
                clauses.add(predicate);
                if (SCOPE_FIELDS.contains(field)) authorized.add(predicate);
            }
        }
        if (filters.containsKey("status")) {
            clauses.add("PARTICIPATING".equals(filters.get("status")) ? "d.total_score IS NOT NULL" : "d.total_score IS NULL");
        }
        if (filters.containsKey("event_category")) {
            args.put("event_category", filters.get("event_category"));
            String monthlySources = """
                    SELECT 1 FROM result_source s
                    JOIN JSON_TABLE(s.source_json,'$.event_revisions.*'
                      COLUMNS(category VARCHAR(64) PATH '$.category')) e ON TRUE
                    WHERE s.version_id=d.version_id AND s.employee_id=d.employee_id
                      AND COALESCE(e.category,'UNCLASSIFIED')=:event_category
                    """;
            String cycleSources = """
                    SELECT 1 FROM aggregate_dependency a
                    JOIN result_detail m ON m.version_id=a.monthly_version_id AND m.employee_id=d.employee_id
                      AND m.team_id <=> d.team_id AND m.total_score IS NOT NULL
                    JOIN result_source s ON s.version_id=m.version_id AND s.employee_id=m.employee_id
                    JOIN JSON_TABLE(s.source_json,'$.event_revisions.*'
                      COLUMNS(category VARCHAR(64) PATH '$.category')) e ON TRUE
                    WHERE a.aggregate_version_id=d.version_id AND a.base_id=d.base_id
                      AND COALESCE(e.category,'UNCLASSIFIED')=:event_category
                    """;
            clauses.add("d.total_score IS NOT NULL AND EXISTS (" + (version.monthly() ? monthlySources : cycleSources) + ")");
        }
        if (official.isEmpty()) {
            args.put("version", version.versionId());
            clauses.add("d.version_id IN (:version)");
        } else {
            String predicate = coveragePredicate(official, args);
            clauses.add(predicate);
            authorized.add(predicate);
            if (official.values().stream().map(Version::versionId).distinct().limit(2).count() > 1) {
                String uniqueEmployee = """
                        d.result_id IN (SELECT active.result_id FROM (
                            SELECT d.result_id,ROW_NUMBER() OVER (PARTITION BY d.employee_id
                              ORDER BY p.start_ms DESC,p.sequence_no DESC,d.result_id DESC) AS priority
                            FROM result_detail d JOIN performance_publication p ON p.version_id=d.version_id
                            WHERE %s
                        ) active WHERE active.priority=1)
                        """.formatted(predicate);
                clauses.add(uniqueEmployee);
                authorized.add(uniqueEmployee);
            }
            // Return the exact mapping represented by the authorized rows.
            var bases = named.queryForList("SELECT DISTINCT d.base_id FROM result_detail d WHERE "
                    + String.join(" AND ", authorized), args, String.class);
            var visible = new LinkedHashMap<String, Version>();
            for (String base : bases) visible.put(base, official.get(base));
            official = Map.copyOf(visible);
            version = official.values().stream().findFirst().orElse(version);
        }
        return new Selection(version, String.join(" AND ", clauses), Map.copyOf(args), official);
    }

    private Map<String, Version> pinnedBaseVersions(String operator, Map<String, String> filters, String period) {
        var result = new LinkedHashMap<String, Version>();
        for (String entry : filters.get("base_versions").split(",")) {
            String[] pair = entry.split(":", 2);
            String base = required(pair[0], 64);
            String versionId = required(pair[1], 64);
            var visible = versions(operator, Map.of("version_id", versionId));
            if (visible.isEmpty()) throw denied();
            Version version = visible.getFirst();
            if (!period.equals(version.periodKey()) || version.publicationId() == null
                    || "BASE".equals(version.scopeType()) && !base.equals(version.scopeId())
                    || result.putIfAbsent(base, version) != null) {
                throw invalid("INVALID_FILTER", "逐基地公示版本与周期或基地不一致");
            }
        }
        return result;
    }

    private Map<String, Version> effectiveVersions(String period) {
        var published = db.query(VERSION_SELECT + """
                WHERE v.period_key=? AND p.status IN ('PUBLICIZED','FINALIZED')
                """, VERSION_ROW, period);
        if (published.isEmpty()) return Map.of();
        var byId = new HashMap<String, Version>();
        published.forEach(version -> byId.put(version.versionId(), version));
        var order = Comparator.comparingLong(Version::publicationStartMs).thenComparingLong(Version::publicationSequence)
                .thenComparing(Version::createdAt).thenComparing(Version::versionId);
        var result = new LinkedHashMap<String, Version>();
        named.query("SELECT DISTINCT base_id,version_id FROM result_detail WHERE version_id IN (:ids) ORDER BY base_id",
                Map.of("ids", byId.keySet()), (org.springframework.jdbc.core.RowCallbackHandler) row -> {
                    Version version = byId.get(row.getString("version_id"));
                    result.merge(row.getString("base_id"), version,
                            (left, right) -> order.compare(left, right) >= 0 ? left : right);
                });
        return result;
    }

    private static String coveragePredicate(Map<String, Version> versions, Map<String, Object> args) {
        var pairs = new ArrayList<String>();
        int index = 0;
        for (var entry : versions.entrySet()) {
            String base = "covered_base_" + index;
            String version = "covered_version_" + index++;
            args.put(base, entry.getKey());
            args.put(version, entry.getValue().versionId());
            pairs.add("(:" + base + ",:" + version + ")");
        }
        return "(d.base_id,d.version_id) IN (" + String.join(",", pairs) + ")";
    }

    @Transactional
    public void recordPublication(String id, Publication notice) {
        required(notice.publicationId(), 64);
        if (notice.version() < 1 || notice.status() == null ||
                !Set.of("PUBLICIZED", "FINALIZED", "SUPERSEDED").contains(notice.status())) {
            throw invalid("INVALID_PUBLICATION", "公示版本或状态无效");
        }
        if (db.queryForList("SELECT version_id FROM result_version WHERE version_id=? FOR UPDATE",
                String.class, id).isEmpty()) throw missing();
        var previous = db.query("""
                SELECT publication_id,status,revision,start_ms,sequence_no FROM performance_publication WHERE version_id=?
                """, (rs, n) -> new Publication(rs.getString(1), rs.getString(2), rs.getInt(3), rs.getLong(4), rs.getLong(5)), id);
        if (previous.isEmpty()) {
            db.update("INSERT INTO performance_publication(version_id,publication_id,status,revision,start_ms,sequence_no) VALUES(?,?,?,?,?,?)",
                    id, notice.publicationId(), notice.status(), notice.version(), notice.startMs(), notice.sequenceNo());
        } else {
            var old = previous.getFirst();
            if (old.equals(notice)) return;
            if (old.publicationId().equals(notice.publicationId()) && old.version() > notice.version()) return;
            boolean enrich = old.version() == notice.version() && old.status().equals(notice.status())
                    && old.sequenceNo() == 0 && notice.sequenceNo() > 0;
            if (!old.publicationId().equals(notice.publicationId()) || (!enrich && old.version() >= notice.version())
                    || "SUPERSEDED".equals(old.status())
                    || ("FINALIZED".equals(old.status()) && "PUBLICIZED".equals(notice.status()))) {
                throw new CalculationException(409, "PUBLICATION_CONFLICT", "公示通知与已登记版本冲突");
            }
            db.update("UPDATE performance_publication SET status=?,revision=?,start_ms=?,sequence_no=? WHERE version_id=?",
                    notice.status(), notice.version(), notice.startMs(), notice.sequenceNo(), id);
        }
    }
}
