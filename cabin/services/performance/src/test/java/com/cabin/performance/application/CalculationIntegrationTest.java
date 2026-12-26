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
import java.time.YearMonth;
import java.util.ArrayList;
import java.util.Base64;
import java.util.List;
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
        "spring.security.user.name=operator",
        "spring.security.user.password=test-only"
})
@EnabledIfEnvironmentVariable(named = "PERFORMANCE_DB_URL", matches = "jdbc:mysql:.*")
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
                                  ObjectMapper json) {
            return new ResultStore(jdbc, named, snapshots, json) {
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
    void firstHalfUsesExactlyThePinnedMonthlyVersions() {
        List<String> versions = new ArrayList<>();
        for (int month = 1; month <= 6; month++) {
            Task monthly = submit(input(month, true, "1.00"));
            assertTrue(worker.runNext());
            versions.add(successfulVersion(monthly).versionId());
        }

        Task revised = submit(input(1, true, "7.00"));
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
