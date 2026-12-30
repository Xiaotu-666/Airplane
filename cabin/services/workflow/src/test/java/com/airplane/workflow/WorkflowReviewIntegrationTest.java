package com.airplane.workflow;

import static org.junit.jupiter.api.Assertions.*;

import com.airplane.technical.SqlStore;
import com.sun.net.httpserver.HttpExchange;
import com.sun.net.httpserver.HttpServer;
import java.io.IOException;
import java.net.InetSocketAddress;
import java.net.URI;
import java.net.http.HttpClient;
import java.net.http.HttpRequest;
import java.net.http.HttpResponse;
import java.nio.charset.StandardCharsets;
import java.time.Duration;
import java.util.ArrayList;
import java.util.Collections;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;
import java.util.concurrent.Executors;
import org.junit.jupiter.api.AfterAll;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.test.context.DynamicPropertyRegistry;
import org.springframework.test.context.DynamicPropertySource;
import tools.jackson.core.type.TypeReference;
import tools.jackson.databind.ObjectMapper;

@SpringBootTest(webEnvironment = SpringBootTest.WebEnvironment.RANDOM_PORT, properties = {
        "spring.datasource.url=jdbc:h2:mem:workflow_a_it;MODE=MySQL;DATABASE_TO_LOWER=TRUE;DB_CLOSE_DELAY=-1",
        "spring.datasource.driver-class-name=org.h2.Driver",
        "spring.datasource.username=sa",
        "spring.datasource.password=",
        "cabin.tokens.workflow=wf-test-token",
        "cabin.tokens.event=event-test-token",
        "cabin.clock.fixed=2025-04-02T10:00:00+08:00",
        "cabin.appeals.poll-ms=3600000",
        "cabin.outbox.poll-ms=3600000"
})
class WorkflowReviewIntegrationTest {
    static final Stub STUB = new Stub();
    static {
        STUB.start();
    }

    @DynamicPropertySource
    static void peers(DynamicPropertyRegistry registry) {
        registry.add("cabin.peers.identity", STUB::base);
        registry.add("cabin.peers.performance", STUB::base);
        registry.add("cabin.peers.event", STUB::base);
        registry.add("cabin.peers.personnel", STUB::base);
    }

    @AfterAll
    static void stop() {
        STUB.stop();
    }

    @Value("${local.server.port}")
    int port;
    @Autowired
    SqlStore store;
    private final HttpClient http = HttpClient.newBuilder().connectTimeout(Duration.ofSeconds(3)).build();
    private final ObjectMapper json = new ObjectMapper();

    private record Reply(int status, Map<String, Object> body, String text) {
        String str(String key) {
            Object value = body == null ? null : body.get(key);
            return value == null ? null : value.toString();
        }
        int num(String key) {
            return ((Number) body.get(key)).intValue();
        }
        @SuppressWarnings("unchecked")
        List<String> strings(String key) {
            return (List<String>) body.get(key);
        }
    }

    private Reply call(String method, String path, String token, Object body, String idem) {
        try {
            HttpRequest.Builder builder = HttpRequest.newBuilder(URI.create("http://127.0.0.1:" + port + path))
                    .timeout(Duration.ofSeconds(15)).header("Accept", "application/json");
            if (token != null) builder.header("Authorization", "Bearer " + token);
            if (idem != null) builder.header("Idempotency-Key", idem);
            if (body == null) builder.method(method, HttpRequest.BodyPublishers.noBody());
            else builder.header("Content-Type", "application/json")
                    .method(method, HttpRequest.BodyPublishers.ofString(json.writeValueAsString(body)));
            HttpResponse<String> response = http.send(builder.build(), HttpResponse.BodyHandlers.ofString());
            Map<String, Object> parsed = null;
            if (response.body() != null && response.body().startsWith("{")) {
                parsed = json.readValue(response.body(), new TypeReference<Map<String, Object>>() {});
            }
            return new Reply(response.statusCode(), parsed, response.body());
        } catch (Exception ex) {
            throw new RuntimeException(ex);
        }
    }

    private Reply pre(String token, String version, String key, String decision, String comment, int expected) {
        Map<String, Object> body = new LinkedHashMap<>();
        body.put("decision", decision);
        body.put("comment", comment);
        body.put("expected_version", expected);
        return call("POST", "/api/v1/reviews/" + version + "/pre-review", token, body, key);
    }

    private Reply fin(String token, String version, String key, String decision, String comment, int expected) {
        Map<String, Object> body = new LinkedHashMap<>();
        body.put("decision", decision);
        body.put("comment", comment);
        body.put("expected_version", expected);
        return call("POST", "/api/v1/reviews/" + version + "/final-review", token, body, key);
    }

    private static Map<String, Object> publishBody(String version, String scopeType, String scopeId, String start,
                                                   int expected, String period) {
        Map<String, Object> body = new LinkedHashMap<>();
        body.put("period_id", period);
        body.put("scope_type", scopeType);
        body.put("scope_id", scopeId);
        body.put("version_id", version);
        body.put("start_at", start);
        body.put("expected_version", expected);
        return body;
    }

    @Test
    void teamPreReviewFinalReviewPublicationWindowDuplicateAndArchive() {
        assertEquals("BASE-01", STUB.candidates.get("VER-1").get("scope_id"));

        // Initial view is virtual: CALCULATED with expected_version 1. Only the two relevant team leaders may act.
        Reply initial = call("GET", "/api/v1/reviews/VER-1", "tl1", null, null);
        assertEquals(200, initial.status());
        assertEquals("CALCULATED", initial.str("status"));
        assertEquals(1, initial.num("version"));
        assertEquals(2, initial.strings("teams").size());
        assertTrue(initial.strings("available_actions").contains("PRE_REVIEW"));
        Reply listTl1 = call("GET", "/api/v1/reviews?status=CALCULATED", "tl1", null, null);
        assertEquals(200, listTl1.status());
        assertTrue(listTl1.text().contains("VER-1"));
        assertFalse(listTl1.text().contains("VER-SEP-OTHER"));
        assertEquals(403, call("GET", "/api/v1/reviews", "emp1", null, null).status());
        assertEquals(403, call("GET", "/api/v1/reviews/VER-1", "tl3", null, null).status());
        assertEquals(200, call("GET", "/api/v1/reviews/VER-1", "ta", null, null).status());

        // Team 1 approves. Idempotent replay returns the original response even after state moved.
        Reply first = pre("tl1", "VER-1", "pre-t1-r1", "APPROVE", "一队通过", 1);
        assertEquals(200, first.status());
        assertEquals("CALCULATED", first.str("status"));
        assertEquals(2, first.num("version"));
        Reply replay = pre("tl1", "VER-1", "pre-t1-r1", "APPROVE", "一队通过", 1);
        assertEquals(200, replay.status());
        assertEquals(2, replay.num("version"));
        assertEquals("CALCULATED", replay.str("status"));
        Reply again = pre("tl1", "VER-1", "pre-t1-r1-new-key", "APPROVE", "一队通过", 2);
        assertEquals(409, again.status());
        assertEquals("ALREADY_REVIEWED", again.str("code"));
        assertEquals(403, pre("tl3", "VER-1", "pre-t3-r1", "APPROVE", "非本队", 2).status());
        assertEquals(403, pre("ta", "VER-1", "pre-ta-r1", "APPROVE", "无预审权", 2).status());

        // Final review is impossible until every relevant team has approved.
        Reply earlyFinal = fin("dept", "VER-1", "final-too-early", "APPROVE", "通过", 2);
        assertEquals(409, earlyFinal.status());
        assertEquals("INVALID_STATE", earlyFinal.str("code"));
        Reply noComment = pre("tl2", "VER-1", "pre-t2-reject-empty", "REJECT", "   ", 2);
        assertEquals(422, noComment.status());
        assertEquals("REQUIRED_FIELD", noComment.str("code"));

        // A rejection records its reason and starts a new review round; old approvals no longer count.
        Reply rejected = pre("tl2", "VER-1", "pre-t2-r1-reject", "REJECT", "二队认为分数有误", 2);
        assertEquals(200, rejected.status());
        assertEquals("CALCULATED", rejected.str("status"));
        assertEquals(3, rejected.num("version"));
        assertEquals(2, rejected.num("round_no"));
        Reply afterReject = call("GET", "/api/v1/reviews/VER-1", "tl1", null, null);
        assertEquals(2, afterReject.num("round_no"));
        assertTrue(afterReject.strings("pending_teams").containsAll(List.of("TEAM-01-01", "TEAM-01-02")));
        assertTrue(afterReject.strings("pre_reviews").isEmpty());
        Reply history = call("GET", "/api/v1/reviews/VER-1", "dept", null, null);
        assertTrue(history.text().contains("二队认为分数有误"));

        // Both teams approve in round 2; the last approver becomes the submitter for duty separation.
        assertEquals("CALCULATED", pre("tl1", "VER-1", "pre-t1-r2", "APPROVE", "一队复核通过", 3).str("status"));
        Reply ready = pre("tl2", "VER-1", "pre-t2-r2", "APPROVE", "二队复核通过", 4);
        assertEquals(200, ready.status());
        assertEquals("PRE_REVIEWED", ready.str("status"));
        assertEquals(5, ready.num("version"));
        Reply detail = call("GET", "/api/v1/reviews/VER-1", "dept", null, null);
        assertEquals("U-TL-2", detail.str("submitted_by"));
        assertTrue(detail.strings("available_actions").contains("FINAL_REVIEW"));
        assertFalse(detail.strings("available_actions").contains("PUBLISH"));

        // Optimistic lock and role constraints on final review.
        Reply staleFinal = fin("dept", "VER-1", "final-stale", "APPROVE", "终审通过", 4);
        assertEquals(409, staleFinal.status());
        assertEquals("VERSION_CONFLICT", staleFinal.str("code"));
        assertEquals(403, fin("tl1", "VER-1", "final-by-leader", "APPROVE", "越权", 5).status());
        Reply approved = fin("dept", "VER-1", "final-r1", "APPROVE", "部门终审通过", 5);
        assertEquals(200, approved.status());
        assertEquals("APPROVED", approved.str("status"));
        assertEquals(6, approved.num("version"));

        // Publication is only for the department, only for the matching immutable version/scope.
        Map<String, Object> correct = publishBody("VER-1", "BASE", "BASE-01",
                "2025-03-30T09:00:00+08:00", 6, "2025-03");
        assertEquals(403, call("POST", "/api/v1/publications", "tl1", correct, "pub-by-leader").status());
        Map<String, Object> wrongScope = publishBody("VER-1", "ALL", "CO-SIM",
                "2025-03-30T09:00:00+08:00", 6, "2025-03");
        Reply mismatch = call("POST", "/api/v1/publications", "dept", wrongScope, "pub-wrong-scope");
        assertEquals(422, mismatch.status());
        assertEquals("PUBLICATION_SCOPE_MISMATCH", mismatch.str("code"));
        Reply overdue = call("POST", "/api/v1/publications", "dept",
                publishBody("VER-1", "BASE", "BASE-01", "2025-03-30T09:00:00+08:00", 5, "2025-03"), "pub-old-version");
        assertEquals(409, overdue.status());
        assertEquals("VERSION_CONFLICT", overdue.str("code"));

        Reply published = call("POST", "/api/v1/publications", "dept", correct, "pub-ver-1");
        assertEquals(201, published.status());
        String pubId = published.str("publication_id");
        assertNotNull(pubId);
        assertTrue(pubId.startsWith("PUB-"));
        assertEquals("PUBLICIZED", published.str("status"));
        assertEquals("2025-04-01T09:00:00+08:00", published.str("end_at"));
        assertEquals(1, published.num("version"));
        assertEquals(1, published.num("result_version"));
        assertEquals("U-DEPT", published.str("approved_by"));
        assertEquals(Boolean.FALSE, published.body().get("appeal_open"));
        assertEquals(200, STUB.notificationsContains("VER-1|" + pubId + "|PUBLICIZED|1"), 200);
        int notificationCount = STUB.notifications.size();

        // Duplicate publication under a fresh key returns the original resource and does not extend or notify again.
        Reply duplicate = call("POST", "/api/v1/publications", "dept", correct, "pub-ver-1-duplicate-key");
        assertEquals(201, duplicate.status());
        assertEquals(pubId, duplicate.str("publication_id"));
        assertEquals("2025-04-01T09:00:00+08:00", duplicate.str("end_at"));
        assertEquals(notificationCount, STUB.notifications.size());
        assertEquals(1, ((Number) call("GET", "/api/v1/publications?publication_id=" + pubId, "dept", null, null)
                .body().get("total")).intValue());

        // Publication listing is filtered by the employee, team or company scope.
        Reply deptList = call("GET", "/api/v1/publications?page_size=100", "dept", null, null);
        assertEquals(200, deptList.status());
        assertTrue(deptList.text().contains(pubId));
        assertTrue(call("GET", "/api/v1/publications?page_size=100", "tl1", null, null).text().contains(pubId));
        assertTrue(call("GET", "/api/v1/publications?page_size=100", "ta", null, null).text().contains(pubId));
        Reply otherTeam = call("GET", "/api/v1/publications?page_size=100", "tl3", null, null);
        assertEquals(0, ((Number) otherTeam.body().get("total")).intValue());
        assertTrue(call("GET", "/api/v1/publications?page_size=100", "emp1", null, null).text().contains(pubId));
        Reply otherEmployee = call("GET", "/api/v1/publications?page_size=100", "emp2", null, null);
        assertEquals(0, ((Number) otherEmployee.body().get("total")).intValue());
        assertTrue(((Number) call("GET", "/api/v1/publications?page_size=100", "auditor", null, null)
                .body().get("total")).intValue() >= 1);
        assertEquals(403, call("GET", "/api/v1/publications/" + pubId, "tl3", null, null).status());

        // Archive is blocked by an active appeal and allowed only after the window ends and appeals are closed.
        store.db.update("""
                INSERT INTO appeals(appeal_id,publication_id,target_version_id,employee_id,base_id,team_id,
                    submitted_at,reason,status,version,active_key,trace_id) VALUES(?,?,?,?,?,?,?,?,?,?,?,?)
                """, "AP-TEST", pubId, "VER-1", "SIM-E0001", "BASE-01", "TEAM-01-01",
                "2025-03-31T10:00:00+08:00", "模拟申诉", "SUBMITTED", 1, "ap-active-test", "test");
        Reply blocked = call("POST", "/api/v1/publications/" + pubId + "/finalize", "dept",
                Map.of("expected_version", 1, "comment", "归档"), "finalize-blocked");
        assertEquals(409, blocked.status());
        assertEquals("OPEN_APPEALS", blocked.str("code"));
        assertTrue(blocked.text().contains("AP-TEST"));
        store.db.update("UPDATE appeals SET status='CLOSED',active_key=NULL WHERE appeal_id='AP-TEST'");
        Reply finalized = call("POST", "/api/v1/publications/" + pubId + "/finalize", "dept",
                Map.of("expected_version", 1, "comment", "公示结束归档"), "finalize-ok");
        assertEquals(200, finalized.status());
        assertEquals("FINALIZED", finalized.str("status"));
        assertEquals(2, finalized.num("version"));
        assertEquals(200, STUB.notificationsContains("VER-1|" + pubId + "|FINALIZED|2"));
        Reply archived = call("GET", "/api/v1/publications/" + pubId, "dept", null, null);
        assertEquals("FINALIZED", archived.str("status"));
        assertEquals(2, archived.num("version"));

        // A new version for the same period/scope supersedes the old publication and opens a fresh 48h window.
        pre("tl1", "VER-2", "pre-v2-t1", "APPROVE", "新版一队通过", 1);
        pre("tl2", "VER-2", "pre-v2-t2", "APPROVE", "新版二队通过", 2);
        fin("dept", "VER-2", "final-v2", "APPROVE", "新版终审通过", 3);
        Reply v2 = call("POST", "/api/v1/publications", "dept",
                publishBody("VER-2", "BASE", "BASE-01", "2025-04-02T09:00:00+08:00", 4, "2025-03"), "pub-ver-2");
        assertEquals(201, v2.status());
        String pub2 = v2.str("publication_id");
        assertNotEquals(pubId, pub2);
        assertEquals("2025-04-04T09:00:00+08:00", v2.str("end_at"));
        assertEquals(Boolean.TRUE, v2.body().get("appeal_open"));
        assertEquals(200, STUB.notificationsContains("VER-1|" + pubId + "|SUPERSEDED|3"));
        assertEquals(200, STUB.notificationsContains("VER-2|" + pub2 + "|PUBLICIZED|1"));
        Reply oldNow = call("GET", "/api/v1/publications/" + pubId, "dept", null, null);
        assertEquals("SUPERSEDED", oldNow.str("status"));
        assertEquals(3, oldNow.num("version"));
        Reply oldReview = call("GET", "/api/v1/reviews/VER-1", "dept", null, null);
        assertEquals("SUPERSEDED", oldReview.str("status"));
        Reply tooEarly = call("POST", "/api/v1/publications/" + pub2 + "/finalize", "dept",
                Map.of("expected_version", 1), "finalize-active-window");
        assertEquals(409, tooEarly.status());
        assertEquals("PUBLICATION_ACTIVE", tooEarly.str("code"));
        assertEquals(403, call("POST", "/api/v1/publications/" + pub2 + "/finalize", "tl1",
                Map.of("expected_version", 1), "finalize-by-leader").status());

        // A changed source surfaces SOURCE_STALE from performance and does not advance the workflow state.
        STUB.staleVersion = "VER-1";
        Reply stale = pre("tl1", "VER-1", "pre-stale-source", "APPROVE", "来源已变", 9);
        assertEquals(409, stale.status());
        assertEquals("SOURCE_STALE", stale.str("code"));
        STUB.staleVersion = "";

        // The final approver must not be the same account that submitted/pre-approved this result.
        Reply sepReady = pre("dual-leader", "VER-SEP", "pre-sep", "APPROVE", "唯一相关队通过", 1);
        assertEquals("PRE_REVIEWED", sepReady.str("status"));
        Reply separation = fin("dual-dept", "VER-SEP", "final-sep", "APPROVE", "自审", 2);
        assertEquals(403, separation.status());
        assertEquals("SEPARATION_OF_DUTIES", separation.str("code"));

        // Persistent workflow audit projection is readable and filters global vs team actions.
        Reply publicationAudit = call("GET", "/api/v1/audits?object_type=PUBLICATION&object_id=" + pubId
                + "&page_size=100", "dept", null, null);
        assertEquals(200, publicationAudit.status());
        assertTrue(((Number) publicationAudit.body().get("total")).intValue() >= 3);
        assertTrue(publicationAudit.text().contains("FINALIZE"));
        assertTrue(publicationAudit.text().contains("SUPERSEDED"));
        assertEquals(200, call("GET", "/api/v1/audits?object_type=PUBLICATION&page_size=10", "auditor", null, null).status());
        Reply teamAudit = call("GET", "/api/v1/audits?object_type=REVIEW&object_id=VER-1&page_size=100",
                "tl1", null, null);
        assertEquals(200, teamAudit.status());
        assertTrue(teamAudit.text().contains("PRE_REVIEW_APPROVE"));
        assertFalse(teamAudit.text().contains("FINAL_REVIEW_APPROVE"));
    }

    /** Minimal identity + performance HTTP collaborators; no production code depends on this class. */
    static final class Stub {
        final ObjectMapper json = new ObjectMapper();
        final HttpServer server;
        final Map<String, Map<String, Object>> candidates = new LinkedHashMap<>();
        final Map<String, Map<String, Object>> tokens = new LinkedHashMap<>();
        final List<String> notifications = Collections.synchronizedList(new ArrayList<>());
        volatile String staleVersion = "";

        Stub() {
            try {
                server = HttpServer.create(new InetSocketAddress("127.0.0.1", 0), 0);
            } catch (IOException ex) {
                throw new RuntimeException(ex);
            }
            addCandidate("VER-1", 1, List.of("TEAM-01-01", "TEAM-01-02"));
            addCandidate("VER-2", 2, List.of("TEAM-01-01", "TEAM-01-02"));
            addCandidate("VER-SEP", 1, List.of("TEAM-01-01"));
            addCandidate("VER-SEP-OTHER", 1, List.of("TEAM-04-01"));
            tokens.put("tl1", actor("U-TL-1", "TEAM_LEADER", "TEAM", "TEAM-01-01", ""));
            tokens.put("tl2", actor("U-TL-2", "TEAM_LEADER", "TEAM", "TEAM-01-02", ""));
            tokens.put("tl3", actor("U-TL-3", "TEAM_LEADER", "TEAM", "TEAM-01-03", ""));
            tokens.put("ta", actor("U-TA-1", "TEAM_ASSISTANT", "TEAM", "TEAM-01-01", ""));
            tokens.put("dept", actor("U-DEPT", "DEPT_REVIEWER", "ALL", "CO-SIM", ""));
            tokens.put("auditor", actor("U-AUDITOR", "AUDITOR", "ALL", "CO-SIM", ""));
            tokens.put("emp1", actor("U-E0001", "EMPLOYEE", "SELF", "SIM-E0001", "SIM-E0001"));
            tokens.put("emp2", actor("U-E0002", "EMPLOYEE", "SELF", "SIM-E0002", "SIM-E0002"));
            tokens.put("dual-leader", actor("U-DUAL", "TEAM_LEADER", "TEAM", "TEAM-01-01", ""));
            tokens.put("dual-dept", actor("U-DUAL", "DEPT_REVIEWER", "ALL", "CO-SIM", ""));
            server.createContext("/", this::handle);
            server.setExecutor(Executors.newCachedThreadPool());
        }

        void addCandidate(String id, int businessVersion, List<String> teams) {
            Map<String, Object> row = new LinkedHashMap<>();
            row.put("version_id", id);
            row.put("period_id", "2025-03");
            row.put("scope_type", "BASE");
            row.put("scope_id", "BASE-01");
            row.put("business_version", businessVersion);
            row.put("calc_status", "CALCULATED");
            row.put("created_at", "2025-04-01T00:00:00Z");
            row.put("teams", new ArrayList<>(teams));
            candidates.put(id, row);
        }

        static Map<String, Object> actor(String id, String role, String scope, String scopeId, String employee) {
            Map<String, Object> m = new LinkedHashMap<>();
            m.put("user_id", id);
            m.put("role_code", role);
            m.put("scope_type", scope);
            m.put("scope_id", scopeId);
            m.put("employee_id", employee);
            return m;
        }

        String base() {
            return "http://127.0.0.1:" + server.getAddress().getPort();
        }

        void start() {
            server.start();
        }

        void stop() {
            server.stop(0);
        }

        int notificationsContains(String expected) {
            synchronized (notifications) {
                return notifications.contains(expected) ? 200 : 404;
            }
        }

        @SuppressWarnings("unchecked")
        private void handle(HttpExchange exchange) throws IOException {
            try {
                String method = exchange.getRequestMethod();
                String path = exchange.getRequestURI().getPath();
                byte[] raw = exchange.getRequestBody().readAllBytes();
                Map<String, Object> body = raw.length == 0 ? Map.of()
                        : json.readValue(new String(raw, StandardCharsets.UTF_8), new TypeReference<Map<String, Object>>() {});
                if (path.equals("/internal/v1/auth/introspect")) {
                    Map<String, Object> user = tokens.get(String.valueOf(body.get("token")));
                    if (user == null) {
                        send(exchange, 200, Map.of("active", false));
                    } else {
                        Map<String, Object> result = new LinkedHashMap<>(user);
                        result.put("active", true);
                        result.put("username", user.get("user_id"));
                        send(exchange, 200, result);
                    }
                    return;
                }
                if (path.equals("/internal/v1/review-candidates") && method.equals("GET")) {
                    send(exchange, 200, Map.of("items", new ArrayList<>(candidates.values()), "total", candidates.size()));
                    return;
                }
                if (path.startsWith("/internal/v1/review-candidates/") && method.equals("GET")) {
                    Map<String, Object> candidate = candidates.get(path.substring("/internal/v1/review-candidates/".length()));
                    if (candidate == null) send(exchange, 404, Map.of("code", "VERSION_NOT_FOUND", "message", "不存在"));
                    else send(exchange, 200, candidate);
                    return;
                }
                if (path.startsWith("/internal/v1/result-versions/")) {
                    String[] rest = path.substring("/internal/v1/result-versions/".length()).split("/");
                    String id = rest[0];
                    Map<String, Object> candidate = candidates.get(id);
                    if (candidate == null) {
                        send(exchange, 404, Map.of("code", "VERSION_NOT_FOUND", "message", "不存在"));
                        return;
                    }
                    if (rest.length == 2 && rest[1].equals("verify") && method.equals("POST")) {
                        if (staleVersion.equals(id)) {
                            send(exchange, 409, Map.of("code", "SOURCE_STALE", "message", "候选版本已过期"));
                            return;
                        }
                        Map<String, Object> version = new LinkedHashMap<>();
                        version.put("version_id", id);
                        version.put("business_version", candidate.get("business_version"));
                        version.put("calc_status", candidate.get("calc_status"));
                        version.put("period_key", candidate.get("period_id"));
                        version.put("scope_type", candidate.get("scope_type"));
                        version.put("scope_id", candidate.get("scope_id"));
                        version.put("task_id", "TASK-TEST");
                        send(exchange, 200, version);
                        return;
                    }
                    if (rest.length == 2 && rest[1].equals("publication-inputs")) {
                        // This fixture has no external source snapshots. The team test exercises both guards.
                        send(exchange, 200, Map.of("items", List.of()));
                        return;
                    }
                    if (rest.length == 2 && rest[1].equals("publication") && method.equals("PUT")) {
                        notifications.add(id + "|" + body.get("publication_id") + "|" + body.get("status") + "|" + body.get("version"));
                        exchange.sendResponseHeaders(204, -1);
                        exchange.close();
                        return;
                    }
                    if (rest.length == 3 && rest[1].equals("employees") && method.equals("GET")) {
                        String employee = rest[2];
                        if (!"SIM-E0001".equals(employee)) {
                            send(exchange, 404, Map.of("code", "VERSION_NOT_FOUND", "message", "不存在"));
                            return;
                        }
                        send(exchange, 200, Map.of("version_id", id, "employee_id", employee, "base_id", "BASE-01",
                                "team_id", "TEAM-01-01", "period_id", candidate.get("period_id")));
                        return;
                    }
                }
                send(exchange, 404, Map.of("code", "NOT_FOUND", "message", "stub path"));
            } catch (Exception error) {
                send(exchange, 500, Map.of("code", "STUB_FAILURE", "message", String.valueOf(error)));
            }
        }

        private void send(HttpExchange exchange, int status, Object value) throws IOException {
            byte[] bytes = json.writeValueAsString(value).getBytes(StandardCharsets.UTF_8);
            exchange.getResponseHeaders().set("Content-Type", "application/json");
            exchange.sendResponseHeaders(status, bytes.length);
            exchange.getResponseBody().write(bytes);
            exchange.close();
        }
    }
}
