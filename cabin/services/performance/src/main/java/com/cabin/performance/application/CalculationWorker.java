package com.cabin.performance.application;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.ObjectProvider;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.jdbc.core.RowMapper;
import org.springframework.scheduling.annotation.Scheduled;
import org.springframework.stereotype.Component;
import org.springframework.transaction.PlatformTransactionManager;
import org.springframework.transaction.TransactionDefinition;
import org.springframework.transaction.support.TransactionTemplate;

import java.util.UUID;

@Component
public class CalculationWorker {
    private static final Logger log = LoggerFactory.getLogger(CalculationWorker.class);
    private final JdbcTemplate jdbc;
    private final TransactionTemplate transaction;
    private final CalculationService tasks;
    private final ResultStore results;
    private final ObjectProvider<RemoteInputs> remote;
    private final VersionLifecycle versions;
    private final boolean enabled;

    record Job(String taskId, String lease, String operator, String operation, String periodKey,
               String scopeType, String scopeId, String payload, String snapshotId, boolean remoteInput,
               String teamId, String traceId, String originalVersionId, String rebuildVersionId) {
        Job forBase(String base) {
            return new Job(taskId, lease, operator, operation, periodKey, "BASE", base, payload, snapshotId,
                    remoteInput, teamId, traceId, originalVersionId, rebuildVersionId);
        }
    }

    private static final RowMapper<Job> JOB = (rs, row) -> new Job(rs.getString("task_id"),
            UUID.randomUUID().toString(), rs.getString("operator_id"), rs.getString("operation"),
            rs.getString("period_key"), rs.getString("scope_type"), rs.getString("scope_id"),
            rs.getString("request_json"), rs.getString("input_snapshot_id"), rs.getBoolean("remote_input"),
            rs.getString("requested_team_id"), rs.getString("trace_id"), rs.getString("original_version_id"),
            rs.getString("rebuild_version_id"));

    public CalculationWorker(JdbcTemplate jdbc, PlatformTransactionManager manager, CalculationService tasks,
                             ResultStore results, ObjectProvider<RemoteInputs> remote, VersionLifecycle versions,
                             @Value("${performance.worker.enabled}") boolean enabled) {
        this.jdbc = jdbc;
        this.tasks = tasks;
        this.results = results;
        this.remote = remote;
        this.versions = versions;
        this.enabled = enabled;
        transaction = new TransactionTemplate(manager);
        transaction.setIsolationLevel(TransactionDefinition.ISOLATION_READ_COMMITTED);
    }

    @Scheduled(fixedDelayString = "${performance.worker.delay-ms}")
    void poll() {
        if (enabled) {
            runNext();
        }
    }

    public boolean runNext() {
        Job job = transaction.execute(status -> claim());
        if (job == null) {
            return false;
        }
        try {
            // Source reads and scoring happen without a write transaction or a held task lock.
            RemoteInputs adapter = job.remoteInput() ? remote.getIfAvailable() : null;
            if (job.remoteInput() && adapter == null) {
                throw new CalculationException(503, "DEPENDENCY_UNAVAILABLE", "远程来源尚未启用");
            }
            var prepared = adapter == null ? new RemoteInputs.Prepared(job, null) : adapter.prepare(job);
            Job resolved = prepared.job();
            ResultStore.Calculation calculation = results.calculate(resolved, prepared.input());
            int observedVersion = prepared.input() == null ? 0 : versions.lastNumber(resolved);
            if (prepared.input() != null) {
                adapter.verify(resolved, prepared.input());
            } else if (resolved.remoteInput() && calculation instanceof ResultStore.Aggregate aggregate) {
                versions.verifyMonths(aggregate.versions().values(), resolved.traceId());
            }
            transaction.executeWithoutResult(status -> {
                if (finish(resolved, "SUCCEEDED", null, null)) {
                    results.save(resolved, calculation);
                    if (calculation instanceof ResultStore.Monthly) {
                        versions.monthlySaved(resolved, observedVersion);
                    }
                    tasks.audit(resolved.taskId(), "SUCCEEDED");
                }
            });
        } catch (CalculationException error) {
            fail(job, error.code(), error.getMessage());
        } catch (IllegalArgumentException error) {
            String message = error.getMessage();
            String code = message != null && message.startsWith("MISSING_ATTENDANCE:")
                    ? "MISSING_ATTENDANCE" : "INVALID_INPUT";
            fail(job, code, message);
        } catch (RuntimeException error) {
            log.error("Calculation failed for task {}", job.taskId(), error);
            fail(job, "CALCULATION_FAILED", "核算或结果写入失败");
        }
        return true;
    }

    private Job claim() {
        // Matching the order to each index avoids a filesort locking unrelated queued jobs.
        var jobs = jdbc.query("""
                SELECT * FROM calc_task
                WHERE status='RUNNING' AND lease_until <= CURRENT_TIMESTAMP(6)
                ORDER BY lease_until,task_id LIMIT 1 FOR UPDATE SKIP LOCKED
                """, JOB);
        if (jobs.isEmpty()) {
            jobs = jdbc.query("""
                    SELECT * FROM calc_task WHERE status='PENDING'
                    ORDER BY created_at,task_id LIMIT 1 FOR UPDATE SKIP LOCKED
                    """, JOB);
        }
        if (jobs.isEmpty()) {
            return null;
        }
        Job job = jobs.getFirst();
        jdbc.update("""
                UPDATE calc_task SET status='RUNNING', stage='INPUT', lease_owner=?,
                    lease_until=CURRENT_TIMESTAMP(6) + INTERVAL 60 SECOND WHERE task_id=?
                """, job.lease(), job.taskId());
        tasks.audit(job.taskId(), "CLAIMED");
        return job;
    }

    private boolean finish(Job job, String status, String code, String message) {
        // A reclaimed task has a new lease token. A previous worker must never publish over it.
        return jdbc.update("""
                UPDATE calc_task SET status=?,stage='FINISHED',failure_code=?,failure_message=?,
                    lease_owner=NULL,lease_until=NULL
                WHERE task_id=? AND status='RUNNING' AND lease_owner=? AND lease_until>CURRENT_TIMESTAMP(6)
                """, status, code, message, job.taskId(), job.lease()) == 1;
    }

    private void fail(Job job, String code, String message) {
        String detail = message == null ? "" : message.substring(0, Math.min(message.length(), 1000));
        transaction.executeWithoutResult(status -> {
            if (finish(job, "FAILED", code, detail)) {
                tasks.audit(job.taskId(), "FAILED");
            }
        });
    }
}
