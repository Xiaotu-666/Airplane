package com.cabin.performance.application;

import com.cabin.performance.application.CalculationService.AggregateRequest;
import com.cabin.performance.application.CalculationService.MonthlyRequest;
import com.cabin.performance.application.CalculationService.Task;
import com.cabin.performance.application.CalculationService.Version;
import com.cabin.performance.application.SnapshotStore.InputSnapshot;
import com.cabin.performance.domain.PerformanceCalculator.Attendance;
import com.cabin.performance.domain.PerformanceCalculator.Employee;
import com.cabin.performance.domain.PerformanceCalculator.Event;
import com.cabin.performance.domain.PerformanceCalculator.Qualification;
import com.cabin.performance.domain.PerformanceCalculator.SourceType;
import com.cabin.performance.infrastructure.SourceClient.Input;
import jakarta.servlet.Filter;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.condition.EnabledIfEnvironmentVariable;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.beans.factory.annotation.Qualifier;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.boot.test.context.TestConfiguration;
import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Primary;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.jdbc.core.namedparam.NamedParameterJdbcTemplate;
import org.springframework.test.context.ActiveProfiles;
import org.springframework.test.web.servlet.setup.MockMvcBuilders;
import org.springframework.web.context.WebApplicationContext;
import tools.jackson.databind.ObjectMapper;

import java.math.BigDecimal;
import java.nio.charset.StandardCharsets;
import java.time.Instant;
import java.time.YearMonth;
import java.util.ArrayList;
import java.util.Base64;
import java.util.List;
import java.util.Map;
import java.util.UUID;
import java.util.concurrent.Callable;
import java.util.concurrent.CyclicBarrier;
import java.util.concurrent.Executors;
import java.util.concurrent.Future;
import java.util.concurrent.TimeUnit;
import java.util.stream.Stream;

import static org.junit.jupiter.api.Assertions.*;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.post;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

@SpringBootTest(properties = {
        "performance.worker.enabled=false",
        "performance.sources.enabled=false",
        "performance.operator=operator",
        "performance.operator-scope=ALL:CO-SIM",
        "performance.operator-password=test-only"
})
@EnabledIfEnvironmentVariable(named = "PERFORMANCE_DB_URL",
        matches = "jdbc:mysql://(?:localhost|127[.]0[.]0[.]1)(?::[0-9]+)?/performance_[a-z0-9_]*test(?:[?].*)?")
@ActiveProfiles("local")
class CalculationIntegrationTest {
    private static final String OPERATOR = "operator";
    private final String baseId = "TEST-" + UUID.randomUUID();
    private final Employee employee = new Employee("E1", baseId, Qualification.CREW);

    @Autowired
    private CalculationService service;
    @Autowired
    private SnapshotStore snapshots;
    @Autowired
    private CalculationWorker worker;
    @Autowired
    private JdbcTemplate jdbc;

    @TestConfiguration
    static class FailureInjection {
        @Bean
        @Primary
        ResultStore rollbackProbe(JdbcTemplate jdbc, NamedParameterJdbcTemplate named, SnapshotStore snapshots,
                                  ObjectMapper json, ResultAccess access) {
            return new ResultStore(jdbc, named, snapshots, json, access) {
                @Override
                Calculation calculate(CalculationWorker.Job job, Input input) {
                    Calculation result = super.calculate(job, input);
                    if ("publication-race".equals(job.operator()) && result instanceof Aggregate cycle) {
                        String version = cycle.versions().get(YearMonth.of(2025, 1));
                        access.recordPublication(version, new ResultAccess.Publication(version, "SUPERSEDED", 2));
                    }
                    return result;
                }

                @Override
                public void save(CalculationWorker.Job job, Calculation calculation) {
                    super.save(job, calculation);
                    if ("rollback-test".equals(job.operator())) {
                        throw new IllegalStateException("Test failure after writing results");
                    }
                }
            };
        }
    }

    @Autowired
    private WebApplicationContext web;
    @Autowired
    @Qualifier("springSecurityFilterChain")
    private Filter security;
    @Autowired
    private ObjectMapper json;
    @Autowired
    private ResultQueries queries;
    @Autowired
    private ResultAccess access;
    @Autowired
    private ScoreExplanation explanations;
    @Autowired
    private Dashboard dashboard;
    @Autowired
    private DashboardIndicators indicators;
    @Autowired
    private ResultExports exports;

    @Test
    void queryDistinguishesNoVersionZeroScoreAndNonParticipation() {
        assertNull(queries.results(OPERATOR, Map.of("period_id","2025-03","base_id",baseId), true).versionId());
        var idle = new Employee("E2", baseId, Qualification.CREW);
        var period = YearMonth.of(2025, 3);
        String snapshot = id();
        snapshots.register(new InputSnapshot(snapshot, period.toString(), "BASE", baseId, "p1", "e1",
                List.of(employee, idle), List.of(new Attendance("E1",period,12,1,500),
                new Attendance("E2",period,0,0,0)), List.of(new Event("E", "E1", SourceType.DOCUMENT,
                period.atDay(25), period.atDay(26), new BigDecimal("-100.00"), true))));
        Task task = submit(new MonthlyRequest(period.toString(),"BASE",baseId,"CABIN-1.1",snapshot));
        assertTrue(worker.runNext());
        String version = successfulVersion(task).versionId();
        var filter = Map.of("version_id",version);
        var page = queries.results(OPERATOR, filter, true);
        assertEquals(2, page.total());
        assertEquals("0.00", page.items().getFirst().totalScore());
        assertEquals(1, page.items().getFirst().rankNo());
        assertNull(page.items().getLast().totalScore());
        assertNull(page.items().getLast().rankNo());
        var summary = dashboard.read(OPERATOR, filter);
        assertEquals(1, summary.participantCount());
        assertEquals(1, summary.excludedCount());
        assertEquals("0.00", summary.averageScore());
        var excluded = dashboard.read(OPERATOR, Map.of("version_id",version,"status","NOT_PARTICIPATING"));
        assertNull(excluded.averageScore());
        var source = explanations.sources(OPERATOR, page.items().getFirst().resultId(),
                Map.of("page","2","page_size","1"));
        assertEquals(2, source.total());
        assertEquals("2025-03-25", source.items().getFirst().scoringDate());
        assertEquals("-100.00", source.items().getFirst().points());
        assertEquals("e1", source.items().getFirst().sourceRevision());
        assertThrows(CalculationException.class, () -> queries.results("another-operator", filter, true));
    }

    @Test
    void exportRemainsPinnedAndAuditedAfterRecalculation() {
        MonthlyRequest sameInput = input(3, true, "-2.50");
        Task task = submit(sameInput);
        assertTrue(worker.runNext());
        String version = successfulVersion(task).versionId();
        var request = new ResultExports.Request(Map.of("base_id",baseId,"period_id","2025-03"),"CSV");
        String publication = id();
        access.recordPublication(version, new ResultAccess.Publication(publication, "FINALIZED", 1));
        String key = id();
        var original = exports.create(OPERATOR,key,id(),request);
        assertEquals(version, original.versionId());
        submit(sameInput);
        assertTrue(worker.runNext());
        assertEquals(original, exports.create(OPERATOR,key,id(),request));
        assertThrows(CalculationException.class, () -> exports.download("foreign", original.taskId(), id()));
        var csv = new String(exports.download(OPERATOR,original.taskId(),id()),StandardCharsets.UTF_8);
        assertTrue(csv.contains("publication_id,publication_status"));
        assertTrue(csv.contains(publication) && csv.contains("FINALIZED"));
        assertTrue(csv.contains(",-2.50,1.00,-1.50,"));
        assertTrue(csv.contains(",98.50,"));
        assertEquals(2, count("SELECT COUNT(*) FROM audit_log WHERE task_id=? AND action LIKE 'EXPORT%'", task.taskId()));
        jdbc.update("UPDATE result_export SET expires_at=CURRENT_TIMESTAMP(6) WHERE task_id=?",original.taskId());
        assertEquals(410, assertThrows(CalculationException.class,
                () -> exports.download(OPERATOR,original.taskId(),id())).httpStatus());
    }

    @Test
    void httpEndpointsAuthenticateAndReturnTheOriginalTaskOrConflict() throws Exception {
        var mvc = MockMvcBuilders.webAppContextSetup(web).addFilters(security).build();
        String auth = "Basic " + Base64.getEncoder().encodeToString("operator:test-only".getBytes(StandardCharsets.UTF_8));
        String key = id();
        String path = "/api/v1/calculations/monthly";
        String snapshot = id();
        String body = """
                {"snapshot_id":"%s","period_id":"2025-03","scope_type":"BASE","scope_id":"%s",
                 "personnel_version":"P1","event_version":"E1",
                 "employees":[{"employee_id":"E1","base_id":"%s","qualification":"CREW"}],
                 "attendance":[{"employee_id":"E1","period":"2025-03","duty_days":20,"absence_days":0,"flight_minutes":3000}],
                 "events":[]}
                """.formatted(snapshot, baseId, baseId);
        var register = post("/internal/v1/input-snapshots").header("Authorization", auth)
                .contentType("application/json").content(body);
        mvc.perform(register).andExpect(status().isCreated());
        mvc.perform(register).andExpect(status().isConflict());
        String request = """
                {"period_id":"2025-03","scope_type":"BASE","scope_id":"%s","rule_set_version":"CABIN-1.1"}
                """.formatted(baseId);
        mvc.perform(post(path).contentType("application/json").content(request)).andExpect(status().isUnauthorized());
        var submit = post(path).header("Authorization", auth).header("Idempotency-Key", key)
                .contentType("application/json").content(request);
        var response = mvc.perform(submit).andExpect(status().isAccepted()).andExpect(jsonPath("$.status").value("PENDING"))
                .andReturn().getResponse();
        String taskId = json.readTree(response.getContentAsByteArray()).get("task_id").asString();
        assertTrue(worker.runNext());
        mvc.perform(submit).andExpect(status().isAccepted()).andExpect(jsonPath("$.task_id").value(taskId))
                .andExpect(jsonPath("$.status").value("SUCCEEDED"));
        mvc.perform(post(path).header("Authorization", auth).header("Idempotency-Key", key)
                .contentType("application/json").content(request.replace("2025-03", "2025-04")))
                .andExpect(status().isConflict()).andExpect(jsonPath("$.code").value("IDEMPOTENCY_CONFLICT"));
        mvc.perform(get("/api/v1/calculations/" + taskId).header("Authorization", auth))
                .andExpect(status().isOk()).andExpect(jsonPath("$.status").value("SUCCEEDED"));
        String versionId = service.task(OPERATOR, taskId).versionId();
        mvc.perform(get("/api/v1/result-versions/" + versionId).header("Authorization", auth))
                .andExpect(status().isOk()).andExpect(jsonPath("$.business_version").value(1));
        assertEquals(404, assertThrows(CalculationException.class, () -> service.task("other", taskId)).httpStatus());
    }

    @Test
    void exceptionAfterWritingDetailsRollsBackTheEntireResultAndVersionNumber() {
        MonthlyRequest request = input(8, true, "1.00");
        Task task = service.submitMonthly("rollback-test", id(), id(), request);
        assertTrue(worker.runNext());
        Task failed = service.task("rollback-test", task.taskId());
        assertEquals("FAILED", failed.status());
        assertEquals("CALCULATION_FAILED", failed.failureCode());
        assertNull(failed.versionId());
        assertEquals(0, count("SELECT COUNT(*) FROM version_counter WHERE scope_id = ?", baseId));
        assertEquals(0, count("SELECT COUNT(*) FROM result_detail WHERE base_id = ?", baseId));
        assertEquals(0, count("SELECT COUNT(*) FROM audit_log WHERE task_id = ? AND action='SUCCEEDED'", task.taskId()));
    }

    @Test
    void concurrentSubmissionsAndWorkersProduceOneTaskAndOneResult() throws Exception {
        MonthlyRequest request = input(3, true, "1.00");
        String key = id();
        List<Task> tasks = concurrently(8, () -> service.submitMonthly(OPERATOR, key, id(), request));
        Task task = tasks.getFirst();
        assertEquals("PENDING", task.status());
        assertTrue(tasks.stream().allMatch(t -> task.taskId().equals(t.taskId())));
        assertEquals(1, count("SELECT COUNT(*) FROM idempotency_record WHERE task_id = ?", task.taskId()));

        MonthlyRequest changed = input(3, true, "2.00");
        CalculationException conflict = assertThrows(CalculationException.class,
                () -> service.submitMonthly(OPERATOR, key, id(), changed));
        assertEquals("IDEMPOTENCY_CONFLICT", conflict.code());

        List<Boolean> claimed = concurrently(4, worker::runNext);
        assertEquals(1, claimed.stream().filter(Boolean::booleanValue).count());
        Version version = successfulVersion(task);
        assertEquals(1, version.businessVersion());
        assertEquals("CALCULATED", version.calcStatus());
        assertEquals(new BigDecimal("102.00"), score(version));
        assertEquals(1, count("SELECT COUNT(*) FROM input_manifest WHERE version_id = ?", version.versionId()));
        assertEquals(1, count("SELECT COUNT(*) FROM result_source WHERE version_id = ?", version.versionId()));
        assertEquals(1, count("SELECT COUNT(*) FROM result_version WHERE task_id = ?", task.taskId()));
        assertEquals(version.versionId(), service.submitMonthly(OPERATOR, key, id(), request).versionId());
        assertTrue(count("SELECT COUNT(*) FROM audit_log WHERE task_id = ?", task.taskId()) > 0);
    }

    @Test
    void independentTasksAllocateDistinctVersionsAndPreservePriorResults() throws Exception {
        Task first = submit(input(4, true, "1.00"));
        Task second = submit(input(4, true, "2.00"));
        concurrently(2, worker::runNext);
        Version one = successfulVersion(first);
        Version two = successfulVersion(second);
        assertNotEquals(one.versionId(), two.versionId());
        assertEquals(List.of(1, 2), Stream.of(one.businessVersion(), two.businessVersion()).sorted().toList());
        assertEquals(new BigDecimal("102.00"), score(one));
        assertEquals(new BigDecimal("103.00"), score(two));
        assertEquals("STALE", one.calcStatus());
        assertEquals("CALCULATED", two.calcStatus());
    }

    @Test
    void missingAttendanceLeavesNoVersionAndRetryRequiresANewKey() {
        MonthlyRequest incomplete = input(5, false, "1.00");
        String key = id();
        Task original = service.submitMonthly(OPERATOR, key, id(), incomplete);
        assertTrue(worker.runNext());
        assertFailedWithoutResult(original, "MISSING_ATTENDANCE");

        MonthlyRequest corrected = input(5, true, "1.00");
        Task replay = service.submitMonthly(OPERATOR, key, id(), incomplete);
        assertEquals(original.taskId(), replay.taskId());
        assertEquals("FAILED", replay.status());
        assertFalse(worker.runNext());

        Task retry = submit(corrected);
        assertTrue(worker.runNext());
        assertEquals(1, successfulVersion(retry).businessVersion());
        assertFailedWithoutResult(original, "MISSING_ATTENDANCE");
    }

    @Test
    void expiredLeaseAllowsRecoveryWithoutCreatingAnotherTask() {
        Task task = submit(input(6, true, "1.00"));
        assertEquals(1, jdbc.update("""
                UPDATE calc_task SET status = 'RUNNING', stage = 'INPUT',
                    lease_owner = ?, lease_until = CURRENT_TIMESTAMP(6) - INTERVAL 1 MINUTE
                WHERE task_id = ? AND status = 'PENDING'
                """, id(), task.taskId()));
        assertTrue(worker.runNext());
        assertEquals(1, successfulVersion(task).businessVersion());
        assertFalse(worker.runNext());
        assertEquals(1, count("SELECT COUNT(*) FROM result_version WHERE task_id = ?", task.taskId()));
    }

    @Test
    void anotherOperatorCanAggregatePublishedMonthsButCannotReadTheOriginalTasks() {
        String successor = "next-" + id();
        var months = new ArrayList<String>();
        for (int month = 1; month <= 12; month++) {
            Version version = complete(submit(input(month, true, "1.00")));
            months.add(version.versionId());
            access.recordPublication(version.versionId(), new ResultAccess.Publication(id(),
                    month % 2 == 0 ? "FINALIZED" : "PUBLICIZED", 1));
            assertEquals(404, assertThrows(CalculationException.class,
                    () -> service.task(successor, version.taskId())).httpStatus());
        }
        String key = id();
        for (String cycle : List.of("2025-H1", "2025-Y")) {
            var selected = List.copyOf(months.subList(0, cycle.endsWith("Y") ? 12 : 6));
            assertEquals(selected, availableMonths(successor, cycle));
            var request = new AggregateRequest(cycle, "BASE", baseId, selected);
            Task submitted = service.submitAggregate(successor, key + cycle, id(), request);
            assertTrue(worker.runNext());
            Task task = service.task(successor, submitted.taskId());
            assertEquals("SUCCEEDED", task.status(), task.failureCode());
            assertEquals(new BigDecimal("102.33"), score(service.version(successor, task.versionId())));
            assertEquals(selected, jdbc.queryForList("""
                    SELECT monthly_version_id FROM aggregate_dependency WHERE aggregate_version_id=? ORDER BY period_id
                    """, String.class, task.versionId()));
            assertEquals(task.taskId(), service.submitAggregate(successor, key + cycle, id(), request).taskId());
            assertEquals(404, assertThrows(CalculationException.class,
                    () -> service.task(OPERATOR, task.taskId())).httpStatus());
            assertEquals(successor, jdbc.queryForObject(
                    "SELECT actor_id FROM audit_log WHERE action='SUCCEEDED' AND task_id=?", String.class, task.taskId()));
        }
        assertEquals(months.subList(6, 12), availableMonths(successor, "2025-H2"));
        assertTrue(service.aggregateInputs(successor, "2025-H1", "BASE", "OTHER-" + baseId).isEmpty());
    }

    private List<String> availableMonths(String operator, String cycle) {
        return service.aggregateInputs(operator, cycle, "BASE", baseId).stream()
                .map(ResultAccess.Version::versionId).toList();
    }

    @Test
    void unpublishedSupersededAndForeignCorrectionInputsCannotBeShared() {
        String predecessor = "previous-" + id();
        List<String> months = new ArrayList<>();
        for (int month = 1; month <= 6; month++) {
            Task task = service.submitMonthly(predecessor, id(), id(), input(month, true, "1.00"));
            assertTrue(worker.runNext());
            String version = service.task(predecessor, task.taskId()).versionId();
            months.add(version);
            if (month > 1) access.recordPublication(version, new ResultAccess.Publication(id(), "PUBLICIZED", 1));
        }
        var request = new AggregateRequest("2025-H1", "BASE", baseId, months);
        assertEquals(months.subList(1, 6), availableMonths(OPERATOR, "2025-H1"));
        rejectAggregate(request);
        String publication = id();
        access.recordPublication(months.getFirst(), new ResultAccess.Publication(publication, "PUBLICIZED", 1));
        Task queued = service.submitAggregate(OPERATOR, id(), id(), request);
        access.recordPublication(months.getFirst(), new ResultAccess.Publication(publication, "SUPERSEDED", 2));
        assertTrue(worker.runNext());
        assertFailedWithoutResult(queued, "INVALID_MONTHLY_VERSION");

        // Model a workflow revision linked to another operator's original calculation.
        Task revised = service.submitMonthly("workflow", id(), id(), input(1, true, "4.00"));
        assertTrue(worker.runNext());
        jdbc.update("UPDATE calc_task SET original_version_id=? WHERE task_id=?", months.getFirst(), revised.taskId());
        months.set(0, service.task("workflow", revised.taskId()).versionId());
        assertEquals(months.subList(1, 6), availableMonths(OPERATOR, "2025-H1"));
        assertEquals(months, availableMonths(predecessor, "2025-H1"));
        rejectAggregate(request);
        access.recordPublication(months.getFirst(), new ResultAccess.Publication(id(), "PUBLICIZED", 1));
        assertEquals(new BigDecimal("102.83"), score(complete(service.submitAggregate(OPERATOR, id(), id(), request))));
    }

    @Test
    void supersededAfterScoringCannotCommitAnAggregate() {
        List<String> months = new ArrayList<>();
        for (int month = 1; month <= 6; month++) {
            String version = complete(submit(input(month, true, "1.00"))).versionId();
            access.recordPublication(version, new ResultAccess.Publication(version, "PUBLICIZED", 1));
            months.add(version);
        }
        String successor = "publication-race";
        Task task = service.submitAggregate(successor, id(), id(), new AggregateRequest("2025-H1", "BASE", baseId, months));
        assertTrue(worker.runNext());
        Task failed = service.task(successor, task.taskId());
        assertEquals("FAILED", failed.status());
        assertEquals("INVALID_MONTHLY_VERSION", failed.failureCode());
        assertEquals(months.subList(1, 6), availableMonths(successor, "2025-H1"));
        assertEquals(0, count("SELECT COUNT(*) FROM result_version WHERE task_id=?", task.taskId()));
        assertEquals(0, count("SELECT COUNT(*) FROM audit_log WHERE task_id=? AND action='SUCCEEDED'", task.taskId()));
    }

    @Test
    void aSupersededMonthCannotBeReusedEvenByItsOriginalOperator() {
        List<String> months = new ArrayList<>();
        for (int month = 1; month <= 6; month++) {
            months.add(complete(submit(input(month, true, "1.00"))).versionId());
        }
        access.recordPublication(months.getFirst(), new ResultAccess.Publication(id(), "SUPERSEDED", 2));
        assertEquals(months.subList(1, 6), availableMonths(OPERATOR, "2025-H1"));
        rejectAggregate(new AggregateRequest("2025-H1", "BASE", baseId, months));
    }

    private void rejectAggregate(AggregateRequest request) {
        Task task = service.submitAggregate(OPERATOR, id(), id(), request);
        assertTrue(worker.runNext());
        assertFailedWithoutResult(task, "INVALID_MONTHLY_VERSION");
    }

    @Test
    void firstHalfUsesExactlyThePinnedMonthlyVersions() {
        List<String> versions = new ArrayList<>();
        MonthlyRequest january = input(1, true, "1.00");
        for (int month = 1; month <= 6; month++) {
            Task monthly = submit(month == 1 ? january : input(month, true, "1.00"));
            assertTrue(worker.runNext());
            versions.add(successfulVersion(monthly).versionId());
        }

        // A second task with identical inputs must not expire a pinned version.
        Task revised = submit(january);
        assertTrue(worker.runNext());
        assertEquals(2, successfulVersion(revised).businessVersion());

        AggregateRequest request = new AggregateRequest("2025-H1", "BASE", baseId, versions);
        Task aggregate = service.submitAggregate(OPERATOR, id(), id(), request);
        assertTrue(worker.runNext());
        Version result = successfulVersion(aggregate);
        assertEquals(new BigDecimal("102.33"), score(result));
        assertEquals(versions, jdbc.queryForList("""
                SELECT monthly_version_id FROM aggregate_dependency
                WHERE aggregate_version_id = ? AND base_id = ? ORDER BY period_id
                """, String.class, result.versionId(), baseId));

        List<String> invalid = new ArrayList<>(versions);
        invalid.set(0, id());
        Task missing = service.submitAggregate(OPERATOR, id(), id(),
                new AggregateRequest("2025-H1", "BASE", baseId, invalid));
        assertTrue(worker.runNext());
        assertFailedWithoutResult(missing, "INVALID_MONTHLY_VERSION");
    }

    @Test
    void changedMonthInvalidatesOnlyDependentCyclesAndKeepsPublishedHistory() {
        List<String> months = new ArrayList<>();
        for (int month = 1; month <= 12; month++) {
            months.add(complete(submit(input(month, true, "2.00"))).versionId());
        }
        String january = months.getFirst();
        var h1 = new AggregateRequest("2025-H1", "BASE", baseId, List.copyOf(months.subList(0, 6)));
        String key = id();
        Version first = complete(service.submitAggregate(OPERATOR, key, id(), h1));
        Version second = complete(service.submitAggregate(OPERATOR, id(), id(),
                new AggregateRequest("2025-H2", "BASE", baseId, months.subList(6, 12))));
        Version year = complete(service.submitAggregate(OPERATOR, id(), id(),
                new AggregateRequest("2025-Y", "BASE", baseId, months)));
        access.recordPublication(january, new ResultAccess.Publication(id(), "PUBLICIZED", 1));

        Version replacement = complete(submit(input(1, true, "14.00")));
        assertFalse(availableMonths(OPERATOR, "2025-H1").contains(january));
        assertTrue(availableMonths("successor", "2025-H1").isEmpty());
        for (String expired : List.of(january, first.versionId(), year.versionId())) {
            assertEquals("STALE", service.version(OPERATOR, expired).calcStatus());
        }
        for (String valid : List.of(months.get(1), second.versionId(), replacement.versionId())) {
            assertEquals("CALCULATED", service.version(OPERATOR, valid).calcStatus());
        }
        assertEquals(january, queries.results(OPERATOR, Map.of("period_id","2025-01","base_id",baseId), true).versionId());
        assertEquals("103.33", queries.results(OPERATOR, Map.of("version_id",first.versionId()), false)
                .items().getFirst().totalScore());
        assertEquals(first.versionId(), service.submitAggregate(OPERATOR, key, id(), h1).versionId());
        assertFalse(worker.runNext());
        Task rejected = service.submitAggregate(OPERATOR, id(), id(), h1);
        assertTrue(worker.runNext());
        assertFailedWithoutResult(rejected, "SOURCE_STALE");

        months.set(0, replacement.versionId());
        Version revised = complete(service.submitAggregate(OPERATOR, id(), id(),
                new AggregateRequest("2025-H1", "BASE", baseId, months.subList(0, 6))));
        assertEquals(new BigDecimal("105.33"), score(revised));
    }

    @Test
    void unpinnedLookupFindsTheRightBaseForResultsDashboardAndExports() {
        YearMonth month = YearMonth.of(2025, 9);
        var alice = new Employee("A-" + id(), baseId, Qualification.CREW);
        var bob = new Employee("B-" + id(), baseId + "-B", Qualification.CREW);
        Version a = withAttendance(alice, month, 0);
        access.recordPublication(a.versionId(), new ResultAccess.Publication(id(), "FINALIZED", 1));
        Version b = withAttendance(bob, month, 1);
        access.recordPublication(b.versionId(), new ResultAccess.Publication(id(), "PUBLICIZED", 1));

        var lookup = Map.of("period_id", month.toString(), "employee_id", alice.employeeId());
        var page = queries.results(OPERATOR, lookup, true);
        assertEquals(a.versionId(), page.versionId());
        assertEquals(1, page.total());
        assertEquals(alice.employeeId(), page.items().getFirst().employeeId());
        var stats = dashboard.read(OPERATOR, lookup);
        assertEquals(a.versionId(), stats.versionId());
        assertEquals(1, stats.participantCount());
        assertEquals("101.00", stats.averageScore());
        var export = exports.create(OPERATOR, id(), id(), new ResultExports.Request(lookup, "CSV"));
        assertEquals(a.versionId(), export.versionId());
        String csv = new String(exports.download(OPERATOR, export.taskId(), id()), StandardCharsets.UTF_8);
        assertTrue(csv.contains(alice.employeeId()));
        assertFalse(csv.contains(bob.employeeId()));

        var pinned = queries.results(OPERATOR, Map.of("version_id", b.versionId(), "employee_id", alice.employeeId()), true);
        assertEquals(b.versionId(), pinned.versionId());
        assertEquals(0, pinned.total());
        assertEquals(b.versionId(), queries.results(OPERATOR,
                Map.of("period_id", month.toString(), "base_id", bob.baseId()), true).versionId());
        assertNull(queries.results(OPERATOR,
                Map.of("period_id", month.toString(), "employee_id", id()), true).versionId());
        var combined = queries.results(OPERATOR, Map.of("period_id", month.toString()), true);
        assertNull(combined.versionId());
        assertEquals(2, combined.total());
        assertEquals(Map.of(alice.baseId(), a.versionId(), bob.baseId(), b.versionId()), combined.scope().baseVersions());
    }

    @Test
    void exportKeepsTheVersionSelectedBeforeSupersession() {
        String version = complete(submit(input(4, true, "1.00"))).versionId();
        var request = new ResultExports.Request(Map.of("version_id", version), "CSV");
        String key = id();
        assertExportBlocked(() -> exports.create(OPERATOR, key, id(), request));
        assertEquals(0, count("SELECT COUNT(*) FROM result_export WHERE version_id=?", version));
        String notice = id();
        access.recordPublication(version, new ResultAccess.Publication(notice, "PUBLICIZED", 1));
        var saved = exports.create(OPERATOR, key, id(), request);
        assertTrue(new String(exports.download(OPERATOR, saved.taskId(), id()), StandardCharsets.UTF_8).contains("PUBLICIZED"));
        access.recordPublication(version, new ResultAccess.Publication(notice, "FINALIZED", 2));
        assertTrue(new String(exports.download(OPERATOR, saved.taskId(), id()), StandardCharsets.UTF_8).contains("FINALIZED"));
        access.recordPublication(version, new ResultAccess.Publication(notice, "SUPERSEDED", 3));
        assertExportBlocked(() -> exports.create(OPERATOR, id(), id(), request));
        assertEquals(saved.taskId(), exports.create(OPERATOR, key, id(), request).taskId());
        assertEquals(version, exports.task(OPERATOR, saved.taskId()).versionId());
        assertTrue(new String(exports.download(OPERATOR, saved.taskId(), id()), StandardCharsets.UTF_8).contains(version));
        assertEquals(1, queries.results(OPERATOR, request.filters(), true).total());
    }

    @Test
    void exportRemainsAvailableUntilTheFormalPublicationIsReplaced() {
        Version original = complete(submit(input(2, true, "1.00")));
        access.recordPublication(original.versionId(), new ResultAccess.Publication(id(), "FINALIZED", 1));
        var request = new ResultExports.Request(Map.of("version_id", original.versionId()), "CSV");
        var saved = exports.create(OPERATOR, id(), id(), request);
        complete(submit(input(2, true, "8.00")));
        assertEquals(original.versionId(), exports.create(OPERATOR, id(), id(), request).versionId());
        assertTrue(new String(exports.download(OPERATOR, saved.taskId(), id()), StandardCharsets.UTF_8)
                .contains(original.versionId()));
    }

    private void assertExportBlocked(Runnable operation) {
        CalculationException failure = assertThrows(CalculationException.class, operation::run);
        assertEquals(409, failure.httpStatus());
        assertEquals("RESULT_NOT_EXPORTABLE", failure.code());
    }

    @Test
    void dashboardChangesFromPrivateTeamToPublishedBaseWithoutLosingHistory() {
        String team = id(), other = id();
        String january = rosterMonth(1, team, other, null);
        access.recordPublication(january, new ResultAccess.Publication(id(), "FINALIZED", 1));
        String february = rosterMonth(2, team, other, team);
        var filter = Map.of("version_id", february);
        indicators.record("event", february, new DashboardIndicators.Reading("BASE", baseId, 8, Instant.now()));
        indicators.record("event", february, new DashboardIndicators.Reading("TEAM", team, 3, Instant.now()));
        indicators.record("event", february, new DashboardIndicators.Reading("TEAM", other, 5, Instant.now()));
        var preview = dashboard.read(OPERATOR, filter);
        assertEquals(baseId, preview.scope().baseId());
        assertEquals(team, preview.scope().version().requestedTeamId());
        assertEquals(team, preview.scope().teamId());
        assertEquals(preview.scope(), queries.results(OPERATOR, filter, true).scope());
        assertEquals(1, preview.participantCount());
        assertEquals(3, preview.pendingEvents());
        assertEquals(List.of(new Dashboard.Trend("2025-01", january, 1, "101.00"),
                new Dashboard.Trend("2025-02", february, 1, "101.00")), preview.trend());
        assertEquals(403, assertThrows(CalculationException.class, () -> dashboard.read(OPERATOR,
                Map.of("version_id", february, "team_id", other))).httpStatus());

        access.recordPublication(february, new ResultAccess.Publication(id(), "PUBLICIZED", 1));
        var published = dashboard.read(OPERATOR, filter);
        assertEquals(team, published.scope().version().requestedTeamId());
        assertNull(published.scope().teamId());
        assertEquals(published.scope(), queries.results(OPERATOR, filter, true).scope());
        assertEquals(2, published.participantCount());
        assertEquals(8, published.pendingEvents());
        assertEquals(List.of(new Dashboard.Trend("2025-01", january, 2, "100.50"),
                new Dashboard.Trend("2025-02", february, 2, "100.50")), published.trend());
        var byTeam = Map.of("version_id", february, "team_id", other);
        var filtered = dashboard.read(OPERATOR, byTeam);
        assertEquals(other, filtered.scope().teamId());
        assertEquals(1, filtered.participantCount());
        assertEquals(5, filtered.pendingEvents());
        assertEquals(List.of("100.00", "100.00"), filtered.trend().stream().map(Dashboard.Trend::averageScore).toList());
        var page = queries.results(OPERATOR, byTeam, true);
        assertEquals(filtered.scope(), page.scope());
        assertEquals(1, page.total());
        assertEquals(2, page.items().getFirst().rankNo());
        assertEquals(2, page.items().getFirst().groupSize());
    }

    @Test
    void dashboardUsesAuthorizedTeamAcrossDifferentPublishingTeams() {
        String team = id(), other = id();
        String first = rosterMonth(1, team, other, other);
        String second = rosterMonth(2, team, other, team);
        for (String v : List.of(first, second)) {
            access.recordPublication(v, new ResultAccess.Publication(id(), "FINALIZED", 1));
        }
        var named = new NamedParameterJdbcTemplate(jdbc);
        var teamBoard = new Dashboard(new ResultAccess(named, jdbc, "TEAM:" + other), named, indicators,
                java.util.Optional.empty());
        var board = teamBoard.read(OPERATOR, Map.of("version_id", second));
        assertEquals(team, board.scope().version().requestedTeamId());
        assertEquals(other, board.scope().teamId());
        assertEquals(List.of(new Dashboard.Trend("2025-01", first, 1, "100.00"),
                new Dashboard.Trend("2025-02", second, 1, "100.00")), board.trend());
        assertEquals(403, assertThrows(CalculationException.class, () -> teamBoard.read(OPERATOR,
                Map.of("version_id", second, "team_id", team))).httpStatus());
    }

    @Test
    void dashboardHistoryPrefersOneCurrentPublicationAndExcludesSupersededMonths() {
        String team = id(), other = id(), notice = id();
        String january = rosterMonth(1, team, other, other);
        access.recordPublication(january, new ResultAccess.Publication(notice, "PUBLICIZED", 1));
        String draft = rosterMonth(1, team, other, null);
        String february = rosterMonth(2, team, other, null);
        var filter = Map.of("version_id", february);
        assertEquals(List.of(january, february),
                dashboard.read(OPERATOR, filter).trend().stream().map(Dashboard.Trend::versionId).toList());
        access.recordPublication(january, new ResultAccess.Publication(notice, "SUPERSEDED", 2));
        assertEquals(List.of(draft, february),
                dashboard.read(OPERATOR, filter).trend().stream().map(Dashboard.Trend::versionId).toList());
        access.recordPublication(february, new ResultAccess.Publication(id(), "PUBLICIZED", 1));
        assertEquals(List.of(february),
                dashboard.read(OPERATOR, filter).trend().stream().map(Dashboard.Trend::versionId).toList());
    }

    @Test
    void dashboardNeverExpandsPrivateTeamHistoryToTheWholeBase() {
        String team = id(), other = id();
        String first = rosterMonth(1, team, other, team);
        String second = rosterMonth(2, team, other, null);
        assertEquals(List.of(new Dashboard.Trend("2025-02", second, 2, "100.50")),
                dashboard.read(OPERATOR, Map.of("version_id", second)).trend());
        assertEquals(List.of(new Dashboard.Trend("2025-02", second, 1, "100.00")),
                dashboard.read(OPERATOR, Map.of("version_id", second, "team_id", other)).trend());
        assertEquals(List.of(new Dashboard.Trend("2025-01", first, 1, "101.00"),
                        new Dashboard.Trend("2025-02", second, 1, "101.00")),
                dashboard.read(OPERATOR, Map.of("version_id", second, "team_id", team)).trend());
        access.recordPublication(second, new ResultAccess.Publication(id(), "PUBLICIZED", 1));
        assertEquals(List.of(new Dashboard.Trend("2025-02", second, 1, "101.00")),
                dashboard.read(OPERATOR, Map.of("version_id", second, "team_id", team)).trend());
    }

    private String rosterMonth(int month, String team, String other, String initiator) {
        var period = YearMonth.of(2025, month);
        var second = new Employee("E2", baseId, Qualification.CREW);
        String snapshot = id();
        snapshots.register(new InputSnapshot(snapshot, period.toString(), "BASE", baseId, "P1", "E1",
                List.of(employee, second), List.of(new Attendance("E1", period, 20, 0, 500),
                new Attendance("E2", period, 20, 1, 500)), List.of()));
        Version version = complete(submit(new MonthlyRequest(period.toString(), "BASE", baseId, "CABIN-1.1", snapshot)));
        // The local adapter lacks the team metadata supplied by remote personnel snapshots.
        jdbc.update("UPDATE result_detail SET team_id=IF(employee_id='E1', ?, ?) WHERE version_id=?",
                team, other, version.versionId());
        jdbc.update("UPDATE calc_task SET requested_team_id=? WHERE task_id=?", initiator, version.taskId());
        return version.versionId();
    }

    @Test
    void scopeAndEmployeeMustMatchOneAuthorizedRowAndKeepTheOriginalBaseRank() {
        var month = YearMonth.of(2025, 10);
        String snapshot = id(), team = id(), otherTeam = id();
        var first = new Employee(id(), baseId, Qualification.CREW);
        var second = new Employee(id(), baseId, Qualification.CREW);
        snapshots.register(new InputSnapshot(snapshot, month.toString(), "BASE", baseId, "P1", "E1",
                List.of(first, second), List.of(new Attendance(first.employeeId(),month,20,0,500),
                new Attendance(second.employeeId(),month,20,1,500)), List.of()));
        Version a = complete(submit(new MonthlyRequest(month.toString(), "BASE", baseId, "CABIN-1.1", snapshot)));
        // The local snapshot adapter has no teams. Populate the same two team fields as a remote roster.
        jdbc.update("UPDATE result_detail SET team_id=IF(employee_id=?, ?, ?) WHERE version_id=?",
                first.employeeId(), otherTeam, team, a.versionId());
        access.recordPublication(a.versionId(), new ResultAccess.Publication(id(), "PUBLICIZED", 1));
        var other = new Employee(id(), baseId + "-B", Qualification.CREW);
        Version b = withAttendance(other, month, 0);
        access.recordPublication(b.versionId(), new ResultAccess.Publication(id(), "PUBLICIZED", 1));
        var filter = Map.of("period_id", month.toString(), "team_id", team);
        var page = queries.results(OPERATOR, filter, true);
        assertEquals(a.versionId(), page.versionId());
        assertEquals(1, page.total());
        assertEquals(2, page.items().getFirst().rankNo());
        assertEquals(2, page.items().getFirst().groupSize());
        assertEquals(1, dashboard.read(OPERATOR, filter).participantCount());
        assertNull(queries.results(OPERATOR, Map.of("period_id", month.toString(), "team_id", team,
                "employee_id", first.employeeId()), true).versionId());

        var named = new NamedParameterJdbcTemplate(jdbc);
        var teamAccess = new ResultAccess(named, jdbc, "TEAM:" + team);
        var teamQuery = new ResultQueries(teamAccess, named, jdbc, true);
        assertNull(teamQuery.results(OPERATOR, Map.of("period_id",month.toString(),
                "employee_id",first.employeeId()), true).versionId());
        assertEquals(403, assertThrows(CalculationException.class, () -> teamQuery.results(OPERATOR,
                Map.of("period_id",month.toString(),"team_id",otherTeam), true)).httpStatus());
        assertEquals(a.versionId(), teamQuery.results(OPERATOR, Map.of("period_id",month.toString()), true).versionId());
    }

    @Test
    void companyStatisticsUseEachBasesEffectivePublication() {
        var month = YearMonth.of(2025,11);
        var a = new Employee(id(), baseId, Qualification.CREW);
        var b = new Employee(id(), baseId + "-B", Qualification.CREW);
        String snap = id();
        snapshots.register(new InputSnapshot(snap, month.toString(), "ALL", "CO-SIM", "P1", "E1",
                List.of(a,b), List.of(new Attendance(a.employeeId(),month,20,0,500),
                new Attendance(b.employeeId(),month,20,1,500)), List.of()));
        Version company = complete(submit(new MonthlyRequest(month.toString(),"ALL","CO-SIM","CABIN-1.1",snap)));
        access.recordPublication(company.versionId(), new ResultAccess.Publication(id(), "PUBLICIZED", 1, 100, 1));
        Version recentBase = withAttendance(b,month,1);
        access.recordPublication(recentBase.versionId(), new ResultAccess.Publication(id(), "PUBLICIZED", 1, 200, 2));
        var all = dashboard.read(OPERATOR, Map.of("period_id",month.toString()));
        assertNull(all.versionId());
        assertEquals(Map.of(a.baseId(), company.versionId(), b.baseId(), recentBase.versionId()), all.scope().baseVersions());
        assertEquals(2, all.participantCount());
        assertEquals("100.50", all.averageScore());
        assertEquals(company.versionId(), queries.results(OPERATOR,
                Map.of("period_id",month.toString(), "employee_id",a.employeeId()), true).versionId());
        assertEquals(0, access.versions(OPERATOR,
                Map.of("period_id",month.toString(), "employee_id",a.employeeId(),"base_id",b.baseId())).size());
    }

    @Test
    void halfYearLookupSelectsTheEmployeesPublishedBaseBeforeFilteringGrades() {
        var a = new Employee(id(), baseId, Qualification.CREW);
        var b = new Employee(id(), baseId + "-B", Qualification.CREW);
        for (var person : List.of(a,b)) {
            List<String> ids = new ArrayList<>();
            for (int m = 7; m <= 12; m++) {
                ids.add(withAttendance(person, YearMonth.of(2025,m), 0).versionId());
            }
            Version half = complete(service.submitAggregate(OPERATOR, id(), id(),
                    new AggregateRequest("2025-H2", "BASE", person.baseId(), ids)));
            access.recordPublication(half.versionId(), new ResultAccess.Publication(id(), "PUBLICIZED", 1));
        }
        var filter = Map.of("cycle_id","2025-H2","employee_id",a.employeeId());
        var page = queries.results(OPERATOR, filter, false);
        assertEquals(1, page.total());
        assertEquals(a.baseId(), page.items().getFirst().baseId());
        assertEquals(page.versionId(), dashboard.read(OPERATOR,filter).versionId());
        var hidden = queries.results(OPERATOR, Map.of("cycle_id","2025-H2","employee_id",a.employeeId(),"grade","E"), false);
        assertEquals(page.versionId(), hidden.versionId());
        assertEquals(0, hidden.total());
    }

    @Test
    void inputDigestDetectsChangedAttendanceWithoutExpiringAnotherBase() {
        YearMonth period = YearMonth.of(2025, 4);
        var other = new Employee("E2", baseId + "-B", Qualification.CREW);
        Version original = withAttendance(employee, period, 0);
        Version independent = withAttendance(other, period, 0);
        Version duplicate = withAttendance(employee, period, 0);
        assertEquals("CALCULATED", service.version(OPERATOR, original.versionId()).calcStatus());

        Version replacement = withAttendance(employee, period, 1);
        assertEquals("STALE", service.version(OPERATOR, original.versionId()).calcStatus());
        assertEquals("STALE", service.version(OPERATOR, duplicate.versionId()).calcStatus());
        assertEquals("CALCULATED", service.version(OPERATOR, independent.versionId()).calcStatus());
        assertEquals(new BigDecimal("100.00"), score(replacement));
    }

    private Version withAttendance(Employee person, YearMonth period, int absent) {
        String snapshot = id();
        snapshots.register(new InputSnapshot(snapshot, period.toString(), "BASE", person.baseId(), "P1", "E1",
                List.of(person), List.of(new Attendance(person.employeeId(), period, 20, absent, 500)), List.of()));
        return complete(submit(new MonthlyRequest(period.toString(), "BASE", person.baseId(), "CABIN-1.1", snapshot)));
    }

    @Test
    void failedReplacementAndLateOldSnapshotCannotDisplaceTheCurrentVersion() {
        MonthlyRequest original = input(2, true, "1.00");
        Version first = complete(submit(original));
        Task failed = submit(input(2, false, "7.00"));
        assertTrue(worker.runNext());
        assertFailedWithoutResult(failed, "MISSING_ATTENDANCE");
        assertEquals("CALCULATED", service.version(OPERATOR, first.versionId()).calcStatus());
        Version current = complete(submit(input(2, true, "3.00")));
        assertEquals("STALE", complete(submit(original)).calcStatus());
        assertEquals("CALCULATED", service.version(OPERATOR, current.versionId()).calcStatus());
    }

    private Version complete(Task task) {
        assertTrue(worker.runNext());
        return successfulVersion(task);
    }

    private MonthlyRequest input(int month, boolean complete, String points) {
        YearMonth period = YearMonth.of(2025, month);
        String snapshotId = id();
        List<Attendance> attendance = complete
                ? List.of(new Attendance(employee.employeeId(), period, 20, 0, 3000)) : List.of();
        Event event = new Event(id(), employee.employeeId(), SourceType.NOTICE, null,
                period.atDay(10), new BigDecimal(points), true);
        snapshots.register(new InputSnapshot(snapshotId, period.toString(), "BASE", baseId,
                id(), id(), List.of(employee), attendance, List.of(event)));
        return new MonthlyRequest(period.toString(), "BASE", baseId, "CABIN-1.1", snapshotId);
    }

    private Task submit(MonthlyRequest request) {
        return service.submitMonthly(OPERATOR, id(), id(), request);
    }

    private Version successfulVersion(Task task) {
        Task finished = service.task(OPERATOR, task.taskId());
        assertEquals("SUCCEEDED", finished.status(), finished.failureMessage());
        assertNotNull(finished.versionId());
        return service.version(OPERATOR, finished.versionId());
    }

    private void assertFailedWithoutResult(Task task, String code) {
        Task failed = service.task(OPERATOR, task.taskId());
        assertEquals("FAILED", failed.status());
        assertEquals(code, failed.failureCode());
        assertNull(failed.versionId());
        assertEquals(0, count("SELECT COUNT(*) FROM result_version WHERE task_id = ?", task.taskId()));
    }

    private BigDecimal score(Version version) {
        return jdbc.queryForObject("SELECT total_score FROM result_detail WHERE version_id = ? AND employee_id = ?",
                BigDecimal.class, version.versionId(), employee.employeeId());
    }

    private int count(String sql, String id) {
        return jdbc.queryForObject(sql, Integer.class, id);
    }

    private static String id() {
        return UUID.randomUUID().toString();
    }

    private static <T> List<T> concurrently(int threads, Callable<T> action) throws Exception {
        CyclicBarrier start = new CyclicBarrier(threads);
        try (var executor = Executors.newFixedThreadPool(threads)) {
            List<Future<T>> futures = new ArrayList<>();
            for (int i = 0; i < threads; i++) {
                futures.add(executor.submit(() -> {
                    start.await(10, TimeUnit.SECONDS);
                    return action.call();
                }));
            }
            List<T> results = new ArrayList<>();
            for (Future<T> future : futures) {
                results.add(future.get(20, TimeUnit.SECONDS));
            }
            return results;
        }
    }
}
