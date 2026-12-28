package com.cabin.performance.application;

import com.cabin.performance.application.CalculationWorker.Job;
import com.cabin.performance.infrastructure.SourceClient;
import com.cabin.performance.infrastructure.SourceClient.EmployeeRef;
import com.cabin.performance.infrastructure.SourceClient.Input;
import com.cabin.performance.infrastructure.RemoteSourcesEnabled;
import org.springframework.context.annotation.Conditional;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.stereotype.Component;
import tools.jackson.databind.ObjectMapper;

import java.util.HashSet;
import java.util.List;
import java.util.Set;

import static com.cabin.performance.application.CalculationService.digest;
import static com.cabin.performance.application.CalculationService.invalid;

@Component
@Conditional(RemoteSourcesEnabled.class)
class RemoteInputs {
    record Prepared(Job job, Input input) {}

    private final JdbcTemplate jdbc;
    private final ObjectMapper json;
    private final SourceClient client;

    RemoteInputs(JdbcTemplate jdbc, ObjectMapper json, SourceClient client) {
        this.jdbc = jdbc;
        this.json = json;
        this.client = client;
    }

    Prepared prepare(Job claimed) {
        boolean monthly = "MONTHLY".equals(claimed.operation());
        if (!monthly && claimed.teamId() == null) {
            return new Prepared(claimed, null);
        }
        List<EmployeeRef> people = client.employees(claimed.traceId(), monthly ? claimed.periodKey() : null);
        Job job = resolveTeam(claimed, people);
        Set<EmployeeRef> expected = new HashSet<>();
        Set<String> bases = new HashSet<>();
        for (EmployeeRef employee : people) {
            if ("ALL".equals(job.scopeType()) || job.scopeId().equals(employee.baseId())) {
                expected.add(employee);
                bases.add(employee.baseId());
            }
        }
        if (bases.isEmpty()) {
            throw invalid("INVALID_SCOPE", "找不到核算范围内的人员");
        }
        // Commit the exact allowed bases before either source calls back to verify this lease.
        int updated = jdbc.update("""
                UPDATE calc_task SET scope_type=?, scope_id=?, authorized_bases=?, stage=?
                WHERE task_id=? AND status='RUNNING' AND lease_owner=? AND lease_until>CURRENT_TIMESTAMP(6)
                """, job.scopeType(), job.scopeId(), json.writeValueAsString(bases.stream().sorted().toList()),
                monthly ? "SNAPSHOTS" : "AGGREGATING", job.taskId(), job.lease());
        if (updated != 1) {
            throw new CalculationException(409, "LEASE_EXPIRED", "任务租约已失效");
        }
        if (!monthly) {
            return new Prepared(job, null);
        }
        var request = json.readTree(job.payload());
        Input input = client.fetch(job.taskId(), job.operator(), job.periodKey(), job.scopeType(), job.scopeId(),
                request.get("rule_set_version").asString(), job.traceId());
        for (var employee : input.snapshot().employees()) {
            var ref = new EmployeeRef(employee.employeeId(), employee.baseId(),
                    input.teams().get(employee.employeeId()), employee.qualification());
            if (!expected.remove(ref)) {
                throw invalid("INVALID_SNAPSHOT", "来源人员与任务授权时的范围不一致");
            }
        }
        if (!expected.isEmpty()) {
            throw invalid("INVALID_SNAPSHOT", "来源快照未覆盖完整基地");
        }
        String expectedVersion = request.path("expected_input_version").asString(null);
        if (expectedVersion != null && !expectedVersion.equals(digest(json.writeValueAsString(
                List.of(input.personnel().sourceVersion(), input.event().sourceVersion()))))) {
            throw new CalculationException(409, "SOURCE_STALE", "核算输入已变化");
        }
        return new Prepared(job, input);
    }

    private Job resolveTeam(Job job, List<EmployeeRef> people) {
        if (job.teamId() == null) {
            return job;
        }
        List<String> bases = people.stream().filter(person -> job.teamId().equals(person.teamId()))
                .map(EmployeeRef::baseId).distinct().toList();
        if (bases.size() != 1 || ("BASE".equals(job.scopeType()) && !job.scopeId().equals(bases.getFirst()))) {
            throw invalid("INVALID_SCOPE", "队别不存在、归属不唯一或任务恢复时基地已变化");
        }
        return job.forBase(bases.getFirst());
    }

    void verify(Job job, Input input) {
        client.verify(job.periodKey(), job.scopeType(), job.scopeId(), input.personnel().sourceVersion(),
                input.event().sourceVersion(), job.traceId());
    }
}
