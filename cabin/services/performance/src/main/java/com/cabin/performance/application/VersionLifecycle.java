package com.cabin.performance.application;

import com.cabin.performance.application.CalculationService.RebuildRequest;
import com.cabin.performance.application.CalculationService.Version;
import com.cabin.performance.application.CalculationWorker.Job;
import com.cabin.performance.infrastructure.SourceClient;
import org.springframework.beans.factory.ObjectProvider;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.jdbc.core.RowMapper;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Propagation;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.transaction.support.TransactionTemplate;

import java.util.HashSet;
import java.util.List;
import java.util.Set;

@Service
public class VersionLifecycle {
    private static final RowMapper<Version> VERSION = (rs, row) -> new Version(rs.getString("version_id"),
            rs.getInt("business_version"), rs.getString("calc_status"), rs.getString("period_key"),
            rs.getString("scope_type"), rs.getString("scope_id"), rs.getString("task_id"));

    private final JdbcTemplate jdbc;
    private final CalculationService tasks;
    private final ObjectProvider<SourceClient> clients;
    private final TransactionTemplate transaction;

    public VersionLifecycle(JdbcTemplate jdbc, CalculationService tasks, ObjectProvider<SourceClient> clients,
                            TransactionTemplate transaction) {
        this.jdbc = jdbc;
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

    private record Manifest(String id, String period, String type, String scope, String personnel, String event) {}

    /** Recheck every pinned month before review/publication. A network failure alone does not invalidate data. */
    public Version verify(String versionId, String trace) {
        SourceClient client = clients.getIfAvailable();
        if (client == null) {
            throw new CalculationException(503, "DEPENDENCY_UNAVAILABLE", "来源服务尚未启用");
        }
        List<Manifest> inputs = jdbc.query("""
                SELECT v.*,m.personnel_version,m.event_version FROM result_version v
                JOIN input_manifest m ON m.version_id=v.version_id JOIN calc_task t ON t.task_id=v.task_id
                WHERE t.remote_input AND (v.version_id=? OR v.version_id IN
                    (SELECT monthly_version_id FROM aggregate_dependency WHERE aggregate_version_id=?))
                """, (rs, row) -> new Manifest(rs.getString("version_id"), rs.getString("period_key"),
                rs.getString("scope_type"), rs.getString("scope_id"), rs.getString("personnel_version"),
                rs.getString("event_version")), versionId, versionId);
        if (inputs.isEmpty()) {
            throw missing();
        }
        for (Manifest input : inputs) {
            try {
                client.verify(input.period(), input.type(), input.scope(), input.personnel(), input.event(), trace);
            } catch (CalculationException ex) {
                if ("SOURCE_STALE".equals(ex.code())) {
                    transaction.executeWithoutResult(status -> {
                        jdbc.update("UPDATE result_version SET calc_status='STALE' WHERE version_id=?", input.id());
                        jdbc.update("""
                                UPDATE result_version SET calc_status='STALE' WHERE version_id IN
                                    (SELECT aggregate_version_id FROM aggregate_dependency WHERE monthly_version_id=?)
                                """, input.id());
                    });
                }
                throw ex;
            }
        }
        Version version = jdbc.query("SELECT * FROM result_version WHERE version_id=?", VERSION, versionId)
                .stream().findFirst().orElseThrow(VersionLifecycle::missing);
        if (!"CALCULATED".equals(version.calcStatus())) {
            throw new CalculationException(409, "SOURCE_STALE", "候选版本已过期");
        }
        return version;
    }

    private record CycleTarget(String versionId, String period, String operator, String team) {}

    @Transactional(propagation = Propagation.MANDATORY)
    public void corrected(Job job) {
        String replacement = jdbc.queryForObject("SELECT version_id FROM result_version WHERE task_id=?",
                String.class, job.taskId());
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
    }
}
