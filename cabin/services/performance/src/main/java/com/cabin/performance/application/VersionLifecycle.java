package com.cabin.performance.application;

import com.cabin.performance.application.CalculationService.RebuildRequest;
import com.cabin.performance.application.CalculationService.Version;
import com.cabin.performance.application.CalculationWorker.Job;
import com.cabin.performance.infrastructure.SourceClient;
import org.springframework.beans.factory.ObjectProvider;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.jdbc.core.RowMapper;
import org.springframework.jdbc.core.namedparam.NamedParameterJdbcTemplate;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Propagation;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.transaction.support.TransactionTemplate;

import java.util.Collection;
import java.util.HashSet;
import java.util.List;
import java.util.Map;
import java.util.Set;

@Service
public class VersionLifecycle {
    private static final RowMapper<Version> VERSION = (rs, row) -> new Version(rs.getString("version_id"),
            rs.getInt("business_version"), rs.getString("calc_status"), rs.getString("period_key"),
            rs.getString("scope_type"), rs.getString("scope_id"), rs.getString("task_id"));

    private final JdbcTemplate jdbc;
    private final NamedParameterJdbcTemplate named;
    private final CalculationService tasks;
    private final ObjectProvider<SourceClient> clients;
    private final TransactionTemplate transaction;

    public VersionLifecycle(JdbcTemplate jdbc, NamedParameterJdbcTemplate named, CalculationService tasks,
                            ObjectProvider<SourceClient> clients, TransactionTemplate transaction) {
        this.jdbc = jdbc;
        this.named = named;
        this.tasks = tasks;
        this.clients = clients;
        this.transaction = transaction;
    }

    public Version byNumber(String period, String type, String scope, int number) {
        return jdbc.query("""
                SELECT * FROM result_version WHERE period_key=? AND scope_type=? AND scope_id=? AND business_version=?
                """, VERSION, period, type, scope, number).stream().findFirst().orElseThrow(VersionLifecycle::missing);
    }

    private static CalculationException missing() {
        return new CalculationException(404, "VERSION_NOT_FOUND", "版本不存在");
    }

    public record EmployeeResult(String versionId, String periodId, String employeeId, String baseId, String teamId,
                                 String totalScore, Integer rankNo, Integer groupSize, String grade) {}

    public EmployeeResult employee(String versionId, String employeeId, String operator) {
        return jdbc.query("""
                SELECT v.period_key,v.scope_type,v.scope_id,t.requested_team_id,d.*
                FROM result_version v JOIN calc_task t ON t.task_id=v.task_id
                JOIN result_detail d ON d.version_id=v.version_id
                WHERE v.version_id=? AND d.employee_id=?
                  AND (? IS NULL OR (t.operator_id=? AND (t.requested_team_id IS NULL OR d.team_id=t.requested_team_id)))
                """, (rs, row) -> {
            if (operator != null && !tasks.canRead(rs.getString("scope_type"), rs.getString("scope_id"),
                    rs.getString("requested_team_id"))) {
                throw missing();
            }
            return new EmployeeResult(versionId, rs.getString("period_key"), employeeId,
                rs.getString("base_id"), rs.getString("team_id"), rs.getString("total_score"),
                rs.getObject("rank_no", Integer.class), rs.getObject("group_size", Integer.class),
                rs.getString("grade"));
        }, versionId, employeeId, operator, operator)
                .stream().findFirst().orElseThrow(VersionLifecycle::missing);
    }

    public String attendanceRevision(String versionId, String employeeId) {
        return jdbc.queryForList("""
                SELECT NULLIF(source_json->>'$.attendance_revision_id','null')
                FROM result_source WHERE version_id=? AND employee_id=?
                """, String.class, versionId, employeeId).stream()
                .filter(revision -> revision != null && !revision.isBlank()).findFirst()
                .orElseThrow(() -> new CalculationException(404,"ATTENDANCE_SOURCE_NOT_FOUND","版本缺少考勤来源"));
    }

    private record Manifest(String period, String type, String scope, String personnel, String event) {}

    public List<Map<String, Object>> publicationInputs(String versionId) {
        return jdbc.queryForList("""
                SELECT DISTINCT v.period_key AS period_id,v.scope_type,v.scope_id,m.personnel_version,
                    m.event_version,CAST(m.event_watermarks AS CHAR) AS event_watermarks_json
                FROM input_manifest m JOIN result_version v ON v.version_id=m.version_id
                WHERE m.version_id=? OR m.version_id IN (
                    SELECT monthly_version_id FROM aggregate_dependency WHERE aggregate_version_id=?
                )
                ORDER BY period_id,scope_type,scope_id
                """, versionId, versionId);
    }

    /** Recheck every pinned month before review/publication. A network failure alone does not invalidate data. */
    public Version verify(String versionId, String trace) {
        var months = jdbc.queryForList("""
                SELECT DISTINCT monthly_version_id FROM aggregate_dependency WHERE aggregate_version_id=?
                """, String.class, versionId);
        verifyMonths(months.isEmpty() ? List.of(versionId) : months, trace);
        Version version = jdbc.query("SELECT * FROM result_version WHERE version_id=?", VERSION, versionId)
                .stream().findFirst().orElseThrow(VersionLifecycle::missing);
        if (!"CALCULATED".equals(version.calcStatus())) {
            throw new CalculationException(409, "SOURCE_STALE", "候选版本已过期");
        }
        return version;
    }

    // Called outside the result transaction. The source may have changed even without a new monthly task.
    void verifyMonths(Collection<String> ids, String trace) {
        SourceClient client = clients.getIfAvailable();
        if (client == null) {
            throw new CalculationException(503, "DEPENDENCY_UNAVAILABLE", "来源服务尚未启用");
        }
        List<Manifest> inputs = named.query("""
                SELECT v.period_key,v.scope_type,v.scope_id,m.personnel_version,m.event_version FROM result_version v
                JOIN input_manifest m ON m.version_id=v.version_id JOIN calc_task t ON t.task_id=v.task_id
                WHERE t.remote_input AND v.version_id IN (:ids) ORDER BY v.period_key
                """, Map.of("ids", ids), (rs, row) -> new Manifest(rs.getString("period_key"),
                rs.getString("scope_type"), rs.getString("scope_id"), rs.getString("personnel_version"),
                rs.getString("event_version")));
        if (inputs.size() != ids.size()) {
            throw missing();
        }
        for (Manifest input : inputs) {
            try {
                client.verify(input.period(), input.type(), input.scope(), input.personnel(), input.event(), trace);
            } catch (CalculationException ex) {
                if ("SOURCE_STALE".equals(ex.code())) {
                    // Expire every copy of the rejected input, never a newer revision saved during the HTTP call.
                    transaction.executeWithoutResult(status -> expire(jdbc.queryForList("""
                            SELECT v.version_id FROM result_version v JOIN input_manifest m USING(version_id)
                            JOIN calc_task t ON t.task_id=v.task_id
                            WHERE t.remote_input AND v.period_key=? AND v.scope_type=? AND v.scope_id=?
                              AND m.personnel_version=? AND m.event_version=? AND v.calc_status='CALCULATED'
                            """, String.class, input.period(), input.type(), input.scope(), input.personnel(), input.event())));
                }
                throw ex;
            }
        }
    }

    private void expire(List<String> monthIds) {
        if (monthIds.isEmpty()) return;
        var args = Map.of("ids", monthIds);
        // Lock the months before finding dependents. Aggregate saves take shared locks in the same order.
        named.update("UPDATE result_version SET calc_status='STALE' WHERE version_id IN (:ids) ORDER BY version_id", args);
        named.update("""
                UPDATE result_version SET calc_status='STALE' WHERE version_id IN
                    (SELECT aggregate_version_id FROM aggregate_dependency WHERE monthly_version_id IN (:ids))
                """, args);
    }

    int lastNumber(Job job) {
        return jdbc.queryForObject("""
                SELECT COALESCE(MAX(last_no),0) FROM version_counter
                WHERE period_key=? AND scope_type=? AND scope_id=?
                """, Integer.class, job.periodKey(), job.scopeType(), job.scopeId());
    }

    private record Revision(String personnel, String event, String personnelHash, String eventHash) {}
    private record Month(String id, int number, Revision revision) {}

    /** The counter lock held by ResultStore serializes commits for this month and resolved scope. */
    @Transactional(propagation = Propagation.MANDATORY)
    public void monthlySaved(Job job, int observedVersion) {
        // Local snapshots have an ingestion order. A delayed task must not make an old snapshot current again.
        // Remote inputs are checked immediately before saving and have opaque, non-sortable source versions.
        var active = jdbc.query("""
                SELECT v.version_id,v.business_version,m.personnel_version,m.event_version,m.personnel_hash,m.event_hash
                FROM result_version v JOIN input_manifest m USING(version_id) JOIN calc_task t ON t.task_id=v.task_id
                LEFT JOIN input_snapshot s ON s.snapshot_id=t.input_snapshot_id
                WHERE v.period_key=? AND v.scope_type=? AND v.scope_id=? AND t.remote_input=?
                  AND v.calc_status='CALCULATED'
                ORDER BY s.created_at DESC,s.snapshot_id DESC,v.business_version DESC
                """, (rs, n) -> new Month(rs.getString(1), rs.getInt(2),
                new Revision(rs.getString(3), rs.getString(4), rs.getString(5), rs.getString(6))),
                job.periodKey(), job.scopeType(), job.scopeId(), job.remoteInput());
        Month current = active.getFirst();
        var changed = active.stream().filter(m -> !m.revision().equals(current.revision())).toList();
        if (job.remoteInput() && changed.stream().anyMatch(m -> m.number() > observedVersion)) {
            throw new CalculationException(409, "SOURCE_STALE", "核验期间已有其他来源版本提交，请重新核算");
        }
        if (job.originalVersionId() == null) {
            expire(changed.stream().map(Month::id).toList());
        } else {
            corrected(job, current.id());
        }
    }

    private record CycleTarget(String versionId, String period, String operator, String team) {}

    private void corrected(Job job, String replacement) {
        // Only supersede versions of the target month and scope. Workflow sends one command per affected scope.
        jdbc.update("""
                UPDATE result_version SET calc_status='STALE',replacement_version_id=?
                WHERE period_key=? AND scope_type=? AND scope_id=? AND version_id<>?
                """, replacement, job.periodKey(), job.scopeType(), job.scopeId(), replacement);
        jdbc.update("""
                UPDATE result_version a JOIN aggregate_dependency d ON d.aggregate_version_id=a.version_id
                JOIN result_version m ON m.version_id=d.monthly_version_id
                SET a.calc_status='STALE' WHERE m.replacement_version_id=?
                """, replacement);

        // Use the newest affected cycle for each owner and access scope.
        var affected = jdbc.query("""
                SELECT DISTINCT a.version_id,a.period_key,a.business_version,t.operator_id,t.requested_team_id
                FROM aggregate_dependency d JOIN result_version m ON m.version_id=d.monthly_version_id
                JOIN result_version a ON a.version_id=d.aggregate_version_id JOIN calc_task t ON t.task_id=a.task_id
                WHERE m.replacement_version_id=? ORDER BY a.period_key,a.business_version DESC
                """, (rs, row) -> new CycleTarget(rs.getString("version_id"), rs.getString("period_key"),
                rs.getString("operator_id"), rs.getString("requested_team_id")), replacement);
        record Target(String period, String operator, String team) {}
        Set<Target> queued = new HashSet<>();
        for (CycleTarget cycle : affected) {
            if (!queued.add(new Target(cycle.period(), cycle.operator(), cycle.team()))) {
                continue;
            }
            var request = new RebuildRequest(cycle.period(), job.scopeType(), job.scopeId(),
                    cycle.versionId(), cycle.team());
            tasks.rebuild(cycle.operator(), "cycle-" + job.taskId() + "-" + cycle.versionId(), job.traceId(), request);
        }
        if (job.remoteInput() && "BASE".equals(job.scopeType())) {
            // A fresh company monthly input keeps existing ALL cycles reproducible. Its calculation
            // does not replace the workflow's effective company publication.
            var company = jdbc.queryForList("""
                    SELECT v.version_id FROM result_version v JOIN calc_task t ON t.task_id=v.task_id
                    WHERE v.period_key=? AND v.scope_type='ALL' AND v.scope_id='CO-SIM' AND t.remote_input
                      AND EXISTS (
                          SELECT 1 FROM aggregate_dependency d JOIN result_version original ON original.version_id=d.monthly_version_id
                          WHERE original.period_key=v.period_key AND original.scope_type='ALL'
                      )
                    ORDER BY v.business_version DESC LIMIT 1
                    """, String.class, job.periodKey());
            if (!company.isEmpty()) tasks.refreshCompanyInput(job, company.getFirst());
        }
    }
}
