package com.cabin.performance.application;

import com.cabin.performance.application.CalculationService.AggregateRequest;
import com.cabin.performance.application.CalculationService.CorrectionRequest;
import com.cabin.performance.application.CalculationWorker.Job;
import com.cabin.performance.application.SnapshotStore.InputSnapshot;
import com.cabin.performance.domain.PerformanceCalculator;
import com.cabin.performance.domain.PerformanceCalculator.*;
import com.cabin.performance.infrastructure.SourceClient.Input;
import com.cabin.performance.infrastructure.SourceClient.Source;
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
    record Monthly(InputSnapshot snapshot, Input remote, List<MonthlyResult> rows) implements Calculation {}
    record Aggregate(Map<String, Employee> roster, Map<YearMonth, String> versions,
                     List<AggregateResult> rows, Map<String, String> teams) implements Calculation {}

    private final PerformanceCalculator calculator = new PerformanceCalculator();
    private final JdbcTemplate jdbc;
    private final NamedParameterJdbcTemplate named;
    private final SnapshotStore snapshots;
    private final ResultAccess access;
    private final ObjectMapper json;

    ResultStore(JdbcTemplate jdbc, NamedParameterJdbcTemplate named, SnapshotStore snapshots, ObjectMapper json,
                ResultAccess access) {
        this.jdbc = jdbc;
        this.named = named;
        this.snapshots = snapshots;
        this.access = access;
        this.json = json;
    }

    Calculation calculate(Job job, Input remote) {
        if ("MONTHLY".equals(job.operation())) {
            InputSnapshot input = remote == null ? snapshots.load(job.snapshotId()) : remote.snapshot();
            var rows = calculator.monthly(YearMonth.parse(job.periodKey()), input.employees(),
                    input.attendance(), input.events());
            return new Monthly(input, remote, rows);
        }
        return aggregate(job);
    }

    private Aggregate aggregate(Job job) {
        List<String> ids = job.rebuildVersionId() == null
                ? json.readValue(job.payload(), AggregateRequest.class).monthlyVersionIds()
                : jdbc.queryForList("""
                        SELECT DISTINCT COALESCE(m.replacement_version_id,m.version_id)
                        FROM aggregate_dependency d JOIN result_version m ON m.version_id=d.monthly_version_id
                        WHERE d.aggregate_version_id=? ORDER BY 1
                        """, String.class, job.rebuildVersionId());
        int year = Integer.parseInt(job.periodKey().substring(0, 4));
        Cycle cycle = Cycle.valueOf(job.periodKey().substring(5));
        if (ids.size() != (cycle == Cycle.Y ? 12 : 6)) {
            throw invalid("INVALID_MONTHLY_VERSION", "周期依赖月份不完整");
        }
        int first = cycle == Cycle.H2 ? 7 : 1;
        Map<YearMonth, String> versions = new LinkedHashMap<>();
        Map<String, Employee> roster = new LinkedHashMap<>();
        Map<String, String> teams = new HashMap<>();
        List<MonthlyResult> monthly = new ArrayList<>();
        // Validate the whole set before reading any employee rows.
        access.checkAggregateInputs(job, ids);
        named.query("""
                SELECT v.period_key, d.* FROM result_version v
                JOIN result_detail d ON d.version_id=v.version_id
                WHERE v.version_id IN (:ids)
                ORDER BY v.period_key,d.employee_id
                """, Map.of("ids", ids), rs -> {
            YearMonth period = YearMonth.parse(rs.getString("period_key"));
            String version = rs.getString("version_id");
            String previous = versions.putIfAbsent(period, version);
            if (previous != null && !previous.equals(version)) {
                throw invalid("INVALID_MONTHLY_VERSION", "同一月份不能指定多个版本");
            }
            String id = rs.getString("employee_id");
            teams.put(id, rs.getString("team_id"));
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
        for (int i = 0; i < ids.size(); i++) {
            if (!versions.containsKey(YearMonth.of(year, first + i))) {
                throw invalid("INVALID_MONTHLY_VERSION", "月度版本缺失或范围不匹配");
            }
        }
        return new Aggregate(roster, versions, calculator.aggregate(year, cycle, roster.values(), monthly), teams);
    }

    @Transactional(propagation = Propagation.MANDATORY)
    public void save(Job job, Calculation calculation) {
        if (calculation instanceof Aggregate aggregate) {
            // A new monthly input can commit during calculation or remote verification.
            var ids = aggregate.versions().values();
            var active = named.queryForList("""
                    SELECT version_id FROM result_version WHERE version_id IN (:ids)
                      AND calc_status='CALCULATED' ORDER BY version_id FOR SHARE
                    """, Map.of("ids", ids), String.class);
            if (active.size() != ids.size()) {
                throw new CalculationException(409, "SOURCE_STALE", "月度版本已过期");
            }
            // Publication changes acquire an exclusive lock on these same version rows.
            access.checkAggregateInputs(job, ids);
        }
        String versionId = UUID.randomUUID().toString();
        int firstNumber = firstBusinessVersion(job);
        // The counter row stays locked until the results and task terminal state commit together.
        jdbc.update("""
                INSERT INTO version_counter(period_key,scope_type,scope_id,last_no) VALUES (?,?,?,?)
                ON DUPLICATE KEY UPDATE last_no=GREATEST(last_no+1,?)
                """, job.periodKey(), job.scopeType(), job.scopeId(), firstNumber, firstNumber);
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

    private int firstBusinessVersion(Job job) {
        if (job.originalVersionId() == null || !"BASE".equals(job.scopeType())) {
            return 1;
        }
        // Use the immediate result being corrected, even when its applicant comes from an older result.
        var correction = json.readValue(job.payload(), CorrectionRequest.class);
        return jdbc.queryForObject("""
                SELECT COALESCE(MAX(business_version),0)+1 FROM result_version
                WHERE version_id=? AND period_key=?
                  AND ((scope_type='ALL' AND scope_id='CO-SIM') OR (scope_type='BASE' AND scope_id=?))
                """, Integer.class, correction.originalVersionId(), job.periodKey(), job.scopeId());
    }

    private void saveMonthly(String versionId, Monthly monthly) {
        InputSnapshot input = monthly.snapshot();
        Input remote = monthly.remote();
        Source people = remote != null ? remote.personnel() : new Source(input.snapshotId(), input.personnelVersion(),
                digest(json.writeValueAsString(List.of(input.employees(), input.attendance()))), input.employees().size(), null);
        Source eventSource = remote != null ? remote.event() : new Source(input.snapshotId(), input.eventVersion(),
                digest(json.writeValueAsString(input.events())), input.events().size(), null);
        jdbc.update("""
                INSERT INTO input_manifest(version_id,personnel_snapshot_id,event_snapshot_id,personnel_version,
                    event_version,personnel_hash,event_hash,personnel_count,event_count,personnel_watermarks,event_watermarks)
                VALUES (?,?,?,?,?,?,?,?,?,?,?)
                """, versionId, people.snapshotId(), eventSource.snapshotId(), people.sourceVersion(),
                eventSource.sourceVersion(), people.hash(), eventSource.hash(), people.count(), eventSource.count(),
                people.watermarks(), eventSource.watermarks());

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
                    row.rawScore(), row.totalScore(), row.flightMinutes(), row.rankNo(), row.groupSize(), row.grade(),
                    remote == null ? null : remote.teams().get(id)});
            List<Event> scored = events.getOrDefault(id, List.of());
            Map<String, Object> evidence = new LinkedHashMap<>();
            evidence.put("attendance", attendance.get(id));
            evidence.put("events", scored);
            if (remote != null) {
                evidence.put("attendance_revision_id", remote.attendanceRevisions().get(id));
                evidence.put("event_revisions", scored.stream().collect(Collectors.toMap(Event::eventId,
                        event -> remote.eventRevisions().get(event.eventId()))));
            }
            sources.add(new Object[]{versionId, id, json.writeValueAsString(evidence)});
        }
        jdbc.batchUpdate("""
                INSERT INTO result_detail(version_id,employee_id,base_id,qualification,group_code,approved_event_count,
                    event_points,attendance_points,raw_score,total_score,flight_minutes,rank_no,group_size,grade,team_id)
                VALUES (?,?,?,?,?,?,?,?,?,?,?,?,?,?,?)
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
                    row.flightMinutes(), row.rankNo(), row.groupSize(), row.grade(), aggregate.teams().get(id)});
            sources.add(new Object[]{versionId, id, dependencies});
        }
        jdbc.batchUpdate("""
                INSERT INTO result_detail(version_id,employee_id,base_id,qualification,group_code,work_months,
                    raw_sum,bonus,total_score,flight_minutes,rank_no,group_size,grade,team_id)
                VALUES (?,?,?,?,?,?,?,?,?,?,?,?,?,?)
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
