package com.airplane.event.application;

import com.airplane.technical.Actor;
import com.airplane.technical.ApiError;
import com.airplane.technical.Remote;
import com.airplane.technical.SqlStore;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.springframework.core.io.ClassPathResource;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.jdbc.datasource.DataSourceTransactionManager;
import org.springframework.jdbc.datasource.DriverManagerDataSource;
import org.springframework.jdbc.datasource.init.ResourceDatabasePopulator;
import org.springframework.transaction.support.TransactionTemplate;

import java.nio.charset.StandardCharsets;
import java.time.Clock;
import java.util.List;
import java.util.Map;
import java.util.Set;
import java.util.UUID;

import static com.airplane.technical.Values.map;
import static com.airplane.technical.Values.text;
import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.junit.jupiter.api.Assertions.assertThrows;
import static org.mockito.Mockito.mock;
import static org.mockito.Mockito.when;

class FullAttendanceRewardTest {
    private static final String PERIOD = "2025-08";
    private static final String BASE = "BASE-01";
    private static final String OTHER_BASE = "BASE-02";
    private static final String TEAM = "TEAM-01-01";
    private static final String LEGACY_RULE = "LEGACY-REWARD";
    private static final Actor DEPARTMENT = new Actor("reviewer", "DEPT_REVIEWER", "ALL", "CO-SIM", "", "", "attendance-test");
    private static final Actor ASSISTANT = new Actor("assistant", "TEAM_ASSISTANT", "TEAM", TEAM, "", "", "attendance-test");
    private static final Actor LEADER = new Actor("leader", "TEAM_LEADER", "TEAM", TEAM, "", "", "attendance-test");
    private static final Actor PERFORMANCE = Actor.internal("performance", "attendance-test");
    private static final Actor WORKFLOW = Actor.internal("workflow", "attendance-test");

    private final Map<String, Object> employee = map("employee_id", "SIM-E0001", "base_id", BASE,
            "team_id", TEAM, "qualification", "CABIN", "status", "ACTIVE");
    private SqlStore store;
    private EventService events;
    private SourceService sources;

    @BeforeEach
    void startDatabase() {
        var dataSource = new DriverManagerDataSource(
                "jdbc:h2:mem:" + UUID.randomUUID() + ";MODE=MySQL;DATABASE_TO_LOWER=TRUE;DB_CLOSE_DELAY=-1", "sa", "");
        new ResourceDatabasePopulator(new ClassPathResource("technical-schema.sql"),
                new ClassPathResource("event-schema.sql")).execute(dataSource);
        store = new SqlStore(new JdbcTemplate(dataSource),
                new TransactionTemplate(new DataSourceTransactionManager(dataSource)), Clock.systemUTC());
        Remote remote = mock(Remote.class);
        var otherEmployee = map("employee_id", "SIM-E0061", "base_id", OTHER_BASE,
                "team_id", "TEAM-02-01", "qualification", "CABIN", "status", "ACTIVE");
        var roster = List.of(employee, otherEmployee);
        when(remote.employees("attendance-test", PERIOD)).thenReturn(roster);
        when(remote.employees("attendance-test")).thenReturn(roster);
        when(remote.employee("SIM-E0001", "attendance-test")).thenReturn(employee);
        when(remote.get("performance", "/internal/v1/calculation-tasks/task-1/authorization", "attendance-test"))
                .thenReturn(map("authorized", true, "operator_id", "reviewer", "period_id", PERIOD, "base_ids", List.of(BASE)));
        when(remote.get("workflow", "/internal/v1/publication-commands/publish-old", "attendance-test"))
                .thenReturn(map("status", "PREPARING"));
        events = new EventService(store, remote);
        sources = new SourceService(store, remote, events);
    }

    @Test
    void reserveFullAttendanceRuleNamesAndIdsWithoutBlockingOtherAttendanceEvents() {
        assertRejected(() -> events.createRule(DEPARTMENT, "cn",
                rule("RULE-NEW", "全 勤奖励", "ATTENDANCE", "1.00")));
        assertRejected(() -> events.createRule(DEPARTMENT, "code",
                rule("RULE-FULL-ATTENDANCE", "奖励", "SERVICE", "1.00")));
        assertRejected(() -> events.insertRule(events.rule(
                rule("RULE-SEED", "Ｐｅｒｆｅｃｔ Ａｔｔｅｎｄａｎｃｅ", "ATTENDANCE", "1.00"))));

        events.createRule(DEPARTMENT, "penalty", rule("RULE-LATE", "迟到", "ATTENDANCE", "-1.00"));
        events.createRule(DEPARTMENT, "other-reward",
                rule("RULE-OTHER", "出勤改进", "ATTENDANCE", "1.00"));
        assertEquals(2, store.db.queryForObject("SELECT COUNT(*) FROM rules", Integer.class));
    }

    @Test
    void rejectLegacyRuleInOnlineEventsImportsAndApproval() {
        insertLegacyRule();
        assertRejected(() -> events.create(ASSISTANT, "create", event(LEGACY_RULE, "attempt-create")));

        String csv = """
                employee_id,rule_id,rule_version,source_type,occurred_on,received_on,source_no,description
                SIM-E0001,LEGACY-REWARD,1.0,NOTICE,2025-08-05,2025-08-05,attempt-import,重复全勤奖励
                """;
        var imported = new EventFiles(store, events).importCsv(ASSISTANT, "csv", "COMMIT", csv.getBytes(StandardCharsets.UTF_8));
        assertEquals("REJECTED", imported.get("status"));
        var error = (Map<?, ?>) ((List<?>) imported.get("errors")).getFirst();
        assertEquals("FULL_ATTENDANCE_AUTOMATIC", error.get("code"));
        assertEquals(0, store.db.queryForObject("SELECT COUNT(*) FROM events", Integer.class));

        var oldEvent = oldEvent(LEGACY_RULE, "legacy-submitted", "ATTENDANCE");
        events.insertRoot(oldEvent, ASSISTANT.id(), "legacy-submitted", "SUBMITTED");
        assertRejected(() -> events.transition(LEADER, "approve", "legacy-submitted",
                map("expected_version", 1, "decision", "APPROVE", "comment", "复测"), true));
        assertEquals("SUBMITTED", events.revision(text(events.root("legacy-submitted"), "current_revision")).get("status"));
        assertEquals("", text(events.root("legacy-submitted"), "active_revision"));
    }

    @Test
    void excludeOldApprovedRewardsAndInvalidatePreviousSourceVersionOnce() {
        insertLegacyRule();
        events.createRule(DEPARTMENT, "normal", rule("RULE-VALID", "服务表扬", "SERVICE", "1.00"));
        var legacy = oldEvent(LEGACY_RULE, "legacy-approved", "ATTENDANCE");
        var ordinary = oldEvent("RULE-VALID", "valid-approved", "SERVICE");
        events.insertRoot(legacy, ASSISTANT.id(), "legacy-approved", "APPROVED");
        events.affect(legacy, employee);
        events.insertRoot(ordinary, ASSISTANT.id(), "valid-approved", "APPROVED");
        events.affect(ordinary, employee);

        var previousWaters = sources.waters(PERIOD, Set.of(BASE));
        assertEquals(2L, previousWaters.get(BASE));
        var stale = assertThrows(ApiError.class, () -> sources.guard(WORKFLOW, "old-guard",
                map("command_id", "publish-old", "period_id", PERIOD, "scope_type", "BASE", "scope_id", BASE,
                        "expected_watermarks", previousWaters)));
        assertEquals("SOURCE_STALE", stale.code);

        var snapshot = sources.snapshot(PERFORMANCE, "new-snapshot",
                map("task_id", "task-1", "operator_id", "reviewer", "period_id", PERIOD, "rule_set_version", "CABIN-1.1",
                        "scope_type", "BASE", "scope_id", BASE));
        var page = sources.pageSnapshot(PERFORMANCE, text(snapshot, "snapshot_id"), 1, 20);
        var row = (Map<?, ?>) ((List<?>) page.get("items")).getFirst();
        var approved = (List<?>) row.get("events");
        assertEquals(1, approved.size());
        assertEquals("valid-approved", ((Map<?, ?>) approved.getFirst()).get("event_id"));

        var current = sources.versions(PERFORMANCE, PERIOD, "BASE", BASE);
        assertEquals(Map.of(BASE, 3L), current.get("watermarks"));
        assertEquals(snapshot.get("source_version"), current.get("source_version"));
        assertEquals(current, sources.versions(PERFORMANCE, PERIOD, "BASE", BASE));
        assertEquals(Map.of(OTHER_BASE, 0L), sources.versions(PERFORMANCE, PERIOD, "BASE", OTHER_BASE).get("watermarks"));
        assertEquals("APPROVED", events.revision(text(events.root("legacy-approved"), "active_revision")).get("status"));
    }

    private void insertLegacyRule() {
        store.db.update("INSERT INTO rules VALUES(?,?,?,?,?,?,?)", LEGACY_RULE, "1.0", "ATTENDANCE",
                "满勤奖励", 1, "2025-01-01", "2025-12-25");
    }

    private static Map<String, Object> rule(String id, String name, String category, String points) {
        return map("rule_id", id, "rule_version", "1.0", "category", category, "rule_name", name, "points", points,
                "effective_from", "2025-01-01", "effective_to", "2025-12-25");
    }

    private static Map<String, Object> event(String rule, String source) {
        return map("employee_id", "SIM-E0001", "rule_id", rule, "rule_version", "1.0", "source_type", "NOTICE",
                "occurred_on", "2025-08-05", "received_on", "2025-08-05", "source_no", source, "description", "全勤验收");
    }

    private static Map<String, Object> oldEvent(String rule, String source, String category) {
        var legacy = event(rule, source);
        legacy.putAll(map("period_id", PERIOD, "base_id", BASE, "team_id", TEAM, "points_snapshot", "1.00", "category", category));
        return legacy;
    }

    private static void assertRejected(Runnable operation) {
        ApiError error = assertThrows(ApiError.class, operation::run);
        assertEquals(422, error.status);
        assertEquals("FULL_ATTENDANCE_AUTOMATIC", error.code);
    }
}
