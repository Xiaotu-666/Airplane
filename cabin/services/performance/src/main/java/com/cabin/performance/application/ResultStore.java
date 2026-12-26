package com.cabin.performance.application;

import com.cabin.performance.application.CalculationService.AggregateRequest;
import com.cabin.performance.application.CalculationWorker.Job;
import com.cabin.performance.application.SnapshotStore.InputSnapshot;
import com.cabin.performance.domain.PerformanceCalculator;
import com.cabin.performance.domain.PerformanceCalculator.*;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.jdbc.core.namedparam.NamedParameterJdbcTemplate;
import org.springframework.stereotype.Repository;
import org.springframework.transaction.annotation.Propagation;
import org.springframework.transaction.annotation.Transactional;
import tools.jackson.databind.ObjectMapper;

import java.time.YearMonth;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;
import java.util.UUID;
import java.util.function.Function;
import java.util.stream.Collectors;

import static com.cabin.performance.application.CalculationService.digest;
import static com.cabin.performance.application.CalculationService.invalid;

@Repository
class ResultStore {
    sealed interface Calculation permits Monthly, Aggregate {}
    record Monthly(InputSnapshot snapshot, List<MonthlyResult> rows) implements Calculation {}
    record Aggregate(Map<String, Employee> roster, Map<YearMonth, String> versions,
                     List<AggregateResult> rows) implements Calculation {}

    private final PerformanceCalculator calculator = new PerformanceCalculator();
    private final JdbcTemplate jdbc;
    private final NamedParameterJdbcTemplate named;
    private final SnapshotStore snapshots;
    private final ObjectMapper json;

    ResultStore(JdbcTemplate jdbc, NamedParameterJdbcTemplate named, SnapshotStore snapshots, ObjectMapper json) {
        this.jdbc = jdbc;
        this.named = named;
        this.snapshots = snapshots;
        this.json = json;
    }

    Calculation calculate(Job job) {
        if ("MONTHLY".equals(job.operation())) {
            InputSnapshot input = snapshots.load(job.snapshotId());
            var rows = calculator.monthly(YearMonth.parse(job.periodKey()), input.employees(),
                    input.attendance(), input.events());
            return new Monthly(input, rows);
        }
        return aggregate(job);
    }

    private Aggregate aggregate(Job job) {
        AggregateRequest request = json.readValue(job.payload(), AggregateRequest.class);
        int year = Integer.parseInt(request.cycleId().substring(0, 4));
        Cycle cycle = Cycle.valueOf(request.cycleId().substring(5));
        int first = cycle == Cycle.H2 ? 7 : 1;
        Map<YearMonth, String> versions = new LinkedHashMap<>();
        Map<String, Employee> roster = new LinkedHashMap<>();
        List<MonthlyResult> monthly = new ArrayList<>();
        // Read all pinned monthly details in one query. A missing, stale or foreign version blocks the cycle.
        named.query("""
                SELECT v.period_key, v.version_id, d.* FROM result_version v
                JOIN calc_task t ON t.task_id=v.task_id
                JOIN result_detail d ON d.version_id=v.version_id
                WHERE v.version_id IN (:ids) AND v.scope_type=:type AND v.scope_id=:scope
                  AND t.operator_id=:operator AND t.operation='MONTHLY' AND v.calc_status='CALCULATED'
                ORDER BY v.period_key,d.employee_id
                """, Map.of("ids", request.monthlyVersionIds(), "type", job.scopeType(),
                "scope", job.scopeId(), "operator", job.operator()), rs -> {
            YearMonth period = YearMonth.parse(rs.getString("period_key"));
            String version = rs.getString("version_id");
            String previous = versions.putIfAbsent(period, version);
            if (previous != null && !previous.equals(version)) {
                throw invalid("INVALID_MONTHLY_VERSION", "同一月份不能指定多个版本");
            }
            String id = rs.getString("employee_id");
            Employee employee = new Employee(id, rs.getString("base_id"),
                    Qualification.valueOf(rs.getString("qualification")));
            Employee prior = roster.putIfAbsent(id, employee);
            if (prior != null && !prior.equals(employee)) {
                throw invalid("INCONSISTENT_ROSTER", "周期内员工的归属基地或资格不一致");
            }
            String group = rs.getString("group_code");
            monthly.add(new MonthlyResult(id, period, employee.baseId(), group == null ? null : Qualification.valueOf(group),
                    rs.getInt("approved_event_count"), rs.getBigDecimal("event_points"),
                    rs.getBigDecimal("attendance_points"), rs.getBigDecimal("raw_score"),
                    rs.getBigDecimal("total_score"), rs.getInt("flight_minutes"), rs.getObject("rank_no", Integer.class),
                    rs.getObject("group_size", Integer.class), rs.getString("grade")));
        });
        for (int i = 0; i < request.monthlyVersionIds().size(); i++) {
            if (!versions.containsKey(YearMonth.of(year, first + i))) {
                throw invalid("INVALID_MONTHLY_VERSION", "月度版本缺失、过期或范围不匹配");
            }
        }
        return new Aggregate(roster, versions, calculator.aggregate(year, cycle, roster.values(), monthly));
    }

    @Transactional(propagation = Propagation.MANDATORY)
    public void save(Job job, Calculation calculation) {
        String versionId = UUID.randomUUID().toString();
        // The counter row stays locked until the results and task terminal state commit together.
        jdbc.update("""
                INSERT INTO version_counter(period_key,scope_type,scope_id,last_no) VALUES (?,?,?,1)
                ON DUPLICATE KEY UPDATE last_no=last_no+1
                """, job.periodKey(), job.scopeType(), job.scopeId());
        int number = jdbc.queryForObject("""
                SELECT last_no FROM version_counter WHERE period_key=? AND scope_type=? AND scope_id=?
                """, Integer.class, job.periodKey(), job.scopeType(), job.scopeId());
        jdbc.update("""
                INSERT INTO result_version(version_id,task_id,period_key,scope_type,scope_id,business_version,calc_status)
                VALUES (?,?,?,?,?,?,'CALCULATED')
                """, versionId, job.taskId(), job.periodKey(), job.scopeType(), job.scopeId(), number);
        switch (calculation) {
            case Monthly monthly -> saveMonthly(versionId, monthly);
            case Aggregate aggregate -> saveAggregate(versionId, aggregate);
        }
    }

    private void saveMonthly(String versionId, Monthly monthly) {
        InputSnapshot input = monthly.snapshot();
        String personnelHash = digest(json.writeValueAsString(List.of(input.employees(), input.attendance())));
        String eventHash = digest(json.writeValueAsString(input.events()));
        jdbc.update("""
                INSERT INTO input_manifest(version_id,personnel_snapshot_id,event_snapshot_id,personnel_version,
                    event_version,personnel_hash,event_hash,personnel_count,event_count)
                VALUES (?,?,?,?,?,?,?,?,?)
                """, versionId, input.snapshotId(), input.snapshotId(), input.personnelVersion(),
                input.eventVersion(), personnelHash, eventHash, input.employees().size(), input.events().size());

        Map<String, Employee> roster = input.employees().stream()
                .collect(Collectors.toMap(Employee::employeeId, Function.identity()));
        Map<String, Attendance> attendance = input.attendance().stream()
                .collect(Collectors.toMap(Attendance::employeeId, Function.identity()));
        Map<String, List<Event>> events = new HashMap<>();
        for (Event event : input.events()) {
            if (event.approved() && PerformanceCalculator.periodOf(event.sourceType(), event.issuedOn(),
                    event.receivedOn()).toString().equals(input.periodId())) {
                events.computeIfAbsent(event.employeeId(), id -> new ArrayList<>()).add(event);
            }
        }
        List<Object[]> details = new ArrayList<>();
        List<Object[]> sources = new ArrayList<>();
        for (MonthlyResult row : monthly.rows()) {
            String id = row.employeeId();
            details.add(new Object[]{versionId, id, row.baseId(), roster.get(id).qualification().name(),
                    groupCode(row.groupCode()), row.approvedEventCount(), row.eventPoints(), row.attendancePoints(),
                    row.rawScore(), row.totalScore(), row.flightMinutes(), row.rankNo(), row.groupSize(), row.grade()});
            var evidence = Map.of("attendance", attendance.get(id), "events", events.getOrDefault(id, List.of()));
            sources.add(new Object[]{versionId, id, json.writeValueAsString(evidence)});
        }
        jdbc.batchUpdate("""
                INSERT INTO result_detail(version_id,employee_id,base_id,qualification,group_code,approved_event_count,
                    event_points,attendance_points,raw_score,total_score,flight_minutes,rank_no,group_size,grade)
                VALUES (?,?,?,?,?,?,?,?,?,?,?,?,?,?)
                """, details);
        saveSources(sources);
    }

    private void saveAggregate(String versionId, Aggregate aggregate) {
        List<Object[]> details = new ArrayList<>();
        List<Object[]> sources = new ArrayList<>();
        String dependencies = json.writeValueAsString(aggregate.versions());
        for (AggregateResult row : aggregate.rows()) {
            String id = row.employeeId();
            details.add(new Object[]{versionId, id, row.baseId(), aggregate.roster().get(id).qualification().name(),
                    groupCode(row.groupCode()), row.workMonths(), row.rawSum(), row.bonus(), row.totalScore(),
                    row.flightMinutes(), row.rankNo(), row.groupSize(), row.grade()});
            sources.add(new Object[]{versionId, id, dependencies});
        }
        jdbc.batchUpdate("""
                INSERT INTO result_detail(version_id,employee_id,base_id,qualification,group_code,work_months,
                    raw_sum,bonus,total_score,flight_minutes,rank_no,group_size,grade)
                VALUES (?,?,?,?,?,?,?,?,?,?,?,?,?)
                """, details);
        saveSources(sources);
        List<Object[]> links = new ArrayList<>();
        var bases = aggregate.roster().values().stream().map(Employee::baseId).distinct().toList();
        aggregate.versions().forEach((period, monthlyId) -> {
            for (String base : bases) {
                links.add(new Object[]{versionId, monthlyId, period.toString(), base});
            }
        });
        jdbc.batchUpdate("""
                INSERT INTO aggregate_dependency(aggregate_version_id,monthly_version_id,period_id,base_id)
                VALUES (?,?,?,?)
                """, links);
    }

    private void saveSources(List<Object[]> sources) {
        jdbc.batchUpdate("INSERT INTO result_source(version_id,employee_id,source_json) VALUES (?,?,?)", sources);
    }

    private static String groupCode(Qualification group) {
        return group == null ? null : group.name();
    }
}
