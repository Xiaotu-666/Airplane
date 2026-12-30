package com.cabin.identity;

import static org.junit.jupiter.api.Assertions.*;

import java.net.URI;
import java.net.http.HttpClient;
import java.net.http.HttpRequest;
import java.net.http.HttpResponse;
import java.nio.file.Path;
import java.time.Duration;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;
import java.util.UUID;
import org.junit.jupiter.api.MethodOrderer;
import org.junit.jupiter.api.Order;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.TestMethodOrder;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.test.context.DynamicPropertyRegistry;
import org.springframework.test.context.DynamicPropertySource;
import tools.jackson.core.type.TypeReference;
import tools.jackson.databind.ObjectMapper;

@SpringBootTest(webEnvironment = SpringBootTest.WebEnvironment.RANDOM_PORT, properties = {
        "spring.datasource.url=jdbc:h2:mem:identity_it;MODE=MySQL;DATABASE_TO_LOWER=TRUE;DB_CLOSE_DELAY=-1",
        "spring.datasource.driver-class-name=org.h2.Driver",
        "spring.datasource.username=sa",
        "spring.datasource.password=",
        "cabin.identity.bootstrap-password=TestPassw0rd!",
        "cabin.identity.token-ttl-seconds=3600",
        "cabin.tokens.gateway=gw-test-token",
        "cabin.tokens.workflow=wf-test-token",
        "cabin.tokens.event=evt-test-token",
        "cabin.tokens.personnel=personnel-test-token"
})
@TestMethodOrder(MethodOrderer.OrderAnnotation.class)
class IdentityApiIntegrationTest {
    @DynamicPropertySource
    static void seed(DynamicPropertyRegistry registry) {
        Path dir = Path.of(System.getProperty("user.dir")).resolve("src/test/resources/identity-test-seed").toAbsolutePath();
        registry.add("cabin.identity.seed-dir", dir::toString);
    }

    @Value("${local.server.port}")
    int port;

    private final HttpClient http = HttpClient.newBuilder().connectTimeout(Duration.ofSeconds(3)).build();
    private final ObjectMapper json = new ObjectMapper();
    private static String adminToken;
    private static String assistantToken;
    private static String employeeToken;
    private static int createdVersion;

    private record Reply(int status, Map<String, Object> body, String text, Map<String, List<String>> headers) {
        String str(String key) {
            Object value = body == null ? null : body.get(key);
            return value == null ? null : value.toString();
        }
    }

    private Reply call(String method, String path, String token, Object body, String idem, Map<String, String> extra) {
        try {
            HttpRequest.Builder builder = HttpRequest.newBuilder(URI.create("http://127.0.0.1:" + port + path))
                    .timeout(Duration.ofSeconds(15)).header("Accept", "application/json");
            if (token != null) builder.header("Authorization", "Bearer " + token);
            if (idem != null) builder.header("Idempotency-Key", idem);
            if (extra != null) extra.forEach(builder::header);
            if (body == null) {
                builder.method(method, HttpRequest.BodyPublishers.noBody());
            } else {
                builder.header("Content-Type", "application/json")
                        .method(method, HttpRequest.BodyPublishers.ofString(json.writeValueAsString(body)));
            }
            HttpResponse<String> response = http.send(builder.build(), HttpResponse.BodyHandlers.ofString());
            Map<String, Object> parsed = null;
            if (response.body() != null && response.body().startsWith("{")) {
                parsed = json.readValue(response.body(), new TypeReference<Map<String, Object>>() {});
            }
            return new Reply(response.statusCode(), parsed, response.body(), response.headers().map());
        } catch (Exception ex) {
            throw new RuntimeException(ex);
        }
    }

    private Reply call(String method, String path, String token, Object body, String idem) {
        return call(method, path, token, body, idem, null);
    }

    private Reply login(String username, String password) {
        return call("POST", "/api/v1/auth/login", null, Map.of("username", username, "password", password), null);
    }

    @Test
    @Order(1)
    void unauthenticatedRequestsAndLoginAreSafe() {
        Reply noToken = call("GET", "/api/v1/users", null, null, null);
        assertEquals(401, noToken.status());
        assertEquals("UNAUTHENTICATED", noToken.str("code"));
        assertNotNull(noToken.str("traceId"));
        assertFalse(noToken.str("traceId").isBlank());
        assertTrue(noToken.headers().getOrDefault("x-trace-id", List.of()).size() >= 1);

        Reply wrong = login("sim_system_admin", "wrong-password");
        assertEquals(401, wrong.status());
        assertEquals("UNAUTHENTICATED", wrong.str("code"));
        assertFalse(wrong.text().contains("wrong-password"));
        assertFalse(wrong.text().contains("password_hash"));

        Reply admin = login("sim_system_admin", "TestPassw0rd!");
        assertEquals(200, admin.status());
        assertEquals("Bearer", admin.str("token_type"));
        assertEquals("SYSTEM_ADMIN", ((Map<?, ?>) admin.body().get("user")).get("role_code"));
        adminToken = admin.str("access_token");
        assertTrue(adminToken.startsWith("cbn_"));
        assertFalse(admin.text().contains("password"));
        assertFalse(admin.text().contains("TestPassw0rd!"));

        Reply me = call("GET", "/api/v1/auth/me", adminToken, null, null);
        assertEquals(200, me.status());
        assertEquals("U-ADMIN", me.str("user_id"));
        assertEquals("SYSTEM_ADMIN", me.str("role_code"));
        assertFalse(me.body().containsKey("password_hash"));

        Reply forged = call("GET", "/api/v1/auth/me", adminToken, null, null,
                Map.of("X-Role-Code", "EMPLOYEE", "X-Scope-Type", "SELF", "X-User-Id", "U-E0001"));
        assertEquals("SYSTEM_ADMIN", forged.str("role_code"));
        assertEquals("U-ADMIN", forged.str("user_id"));

        Reply staffLogin = login("sim_team_assistant_01_01", "TestPassw0rd!");
        assistantToken = staffLogin.str("access_token");
        Reply employeeLogin = login("sim_emp_0001", "TestPassw0rd!");
        employeeToken = employeeLogin.str("access_token");
        assertEquals("EMPLOYEE", ((Map<?, ?>) employeeLogin.body().get("user")).get("role_code"));
        assertEquals("SELF", ((Map<?, ?>) employeeLogin.body().get("user")).get("scope_type"));
    }

    @Test
    @Order(2)
    void internalIdentityContractsMatchPersonnelEventAndGateway() {
        assertEquals(401, call("GET", "/internal/v1/session", assistantToken, null, null).status());
        assertEquals(403, call("GET", "/internal/v1/session", assistantToken, null, null,
                Map.of("X-Internal-Token", "evt-test-token")).status());
        var personnel = Map.of("X-Internal-Token", "personnel-test-token");
        Reply session = call("GET", "/internal/v1/session", assistantToken, null, null, personnel);
        assertEquals(200, session.status());
        assertEquals("U-TA-01-01", session.str("subject_id"));
        assertEquals("TEAM_ASSISTANT", session.str("role"));
        assertEquals("TEAM", session.str("scope"));
        assertEquals("TEAM-01-01", session.str("team_id"));
        assertNull(session.body().get("employee_id"));

        Reply own = call("GET", "/internal/v1/session", employeeToken, null, null, personnel);
        assertEquals("SELF", own.str("scope"));
        assertEquals("SIM-E0001", own.str("employee_id"));
        assertEquals(401, call("GET", "/internal/v1/session", "cbn_not-a-session", null, null, personnel).status());

        Map<String, Object> asked = Map.of("token", employeeToken);
        assertEquals(401, call("POST", "/internal/v1/auth/introspect", null, asked, null).status());
        Reply invalidService = call("POST", "/internal/v1/auth/introspect", "wrong-service-token", asked, null,
                Map.of("X-Service-Name", "workflow"));
        assertEquals(403, invalidService.status());
        Reply introspect = call("POST", "/internal/v1/auth/introspect", "wf-test-token", asked, null,
                Map.of("X-Service-Name", "workflow"));
        assertEquals(200, introspect.status());
        assertEquals(Boolean.TRUE, introspect.body().get("active"));
        assertEquals("EMPLOYEE", introspect.str("role_code"));
        assertEquals("SELF", introspect.str("scope_type"));
        assertEquals("SIM-E0001", introspect.str("employee_id"));

        Reply inactive = call("POST", "/internal/v1/auth/introspect", "gw-test-token", Map.of("token", "invalid"), null,
                Map.of("X-Service-Name", "gateway"));
        assertEquals(200, inactive.status());
        assertEquals(Boolean.FALSE, inactive.body().get("active"));
    }

    @Test
    @Order(3)
    void accountManagementEnforcesRoleScopeIdempotencyAndVersions() {
        Reply asAssistant = call("GET", "/api/v1/users", assistantToken, null, null);
        assertEquals(403, asAssistant.status());
        Reply forged = call("POST", "/api/v1/users", assistantToken,
                Map.of("username", "forged"), "forge-1", Map.of("X-Role-Code", "SYSTEM_ADMIN"));
        assertEquals(403, forged.status());

        Reply list = call("GET", "/api/v1/users?page=1&page_size=100", adminToken, null, null);
        assertEquals(200, list.status());
        assertEquals(7, ((Number) list.body().get("total")).intValue());
        assertFalse(list.text().contains("password"));
        assertEquals("U-ADMIN", ((Map<?, ?>) ((List<?>) list.body().get("items")).getFirst()).get("user_id"));

        Reply auditorLogin = login("sim_auditor", "TestPassw0rd!");
        String auditorToken = auditorLogin.str("access_token");
        assertEquals(200, call("GET", "/api/v1/users", auditorToken, null, null).status());
        assertEquals(403, call("POST", "/api/v1/users", auditorToken, Map.of(), "auditor-create").status());

        Map<String, Object> badScope = new LinkedHashMap<>();
        badScope.put("user_id", "U-BAD");
        badScope.put("username", "bad_scope_user");
        badScope.put("role_code", "EMPLOYEE");
        badScope.put("scope_type", "SELF");
        badScope.put("scope_id", "SIM-E0999");
        badScope.put("employee_id", "SIM-E0001");
        badScope.put("initial_password", "AnotherPassw0rd!");
        Reply mismatch = call("POST", "/api/v1/users", adminToken, badScope, "bad-scope-1");
        assertEquals(422, mismatch.status());
        assertEquals("INVALID_SCOPE", mismatch.str("code"));

        Reply employeeAsTeam = call("POST", "/api/v1/users", adminToken,
                Map.of("user_id", "U-BAD2", "username", "bad_team_user", "role_code", "TEAM_LEADER",
                        "scope_type", "SELF", "scope_id", "TEAM-01-01", "initial_password", "AnotherPassw0rd!"),
                "bad-scope-2");
        assertEquals(422, employeeAsTeam.status());
        assertEquals(422, call("POST", "/api/v1/users", adminToken,
                Map.of("username", "weak_user", "role_code", "TEAM_LEADER", "scope_type", "TEAM",
                        "scope_id", "TEAM-01-01", "initial_password", "short"), "weak-1").status());

        Map<String, Object> create = new LinkedHashMap<>();
        create.put("user_id", "U-NEW-TA");
        create.put("username", "new_team_assistant");
        create.put("employee_id", null);
        create.put("role_code", "TEAM_ASSISTANT");
        create.put("scope_type", "TEAM");
        create.put("scope_id", "TEAM-01-01");
        create.put("status", "ACTIVE");
        create.put("initial_password", "NewPassw0rd!");
        String createKey = "create-1";
        Reply made = call("POST", "/api/v1/users", adminToken, create, createKey);
        assertEquals(201, made.status());
        assertEquals("U-NEW-TA", made.str("user_id"));
        assertEquals(1, ((Number) made.body().get("version")).intValue());
        assertFalse(made.text().contains("password"));

        Reply replay = call("POST", "/api/v1/users", adminToken, create, createKey);
        assertEquals(201, replay.status());
        assertEquals("U-NEW-TA", replay.str("user_id"));
        assertEquals(((Number) made.body().get("version")).intValue(),
                ((Number) replay.body().get("version")).intValue());
        Map<String, Object> changed = new LinkedHashMap<>(create);
        changed.put("username", "another_name");
        Reply conflictKey = call("POST", "/api/v1/users", adminToken, changed, createKey);
        assertEquals(409, conflictKey.status());
        assertEquals("IDEMPOTENCY_CONFLICT", conflictKey.str("code"));

        Map<String, Object> sameName = new LinkedHashMap<>(create);
        sameName.put("user_id", "U-ANOTHER-ID");
        Reply duplicate = call("POST", "/api/v1/users", adminToken, sameName, "create-2");
        assertEquals(409, duplicate.status());
        assertEquals("USERNAME_EXISTS", duplicate.str("code"));
        Reply sameId = call("POST", "/api/v1/users", adminToken, create, "create-3");
        assertEquals(409, sameId.status());
        assertEquals("USER_EXISTS", sameId.str("code"));

        Reply newLogin = login("new_team_assistant", "NewPassw0rd!");
        assertEquals(200, newLogin.status());
        String newToken = newLogin.str("access_token");
        assertEquals("TEAM_ASSISTANT", ((Map<?, ?>) newLogin.body().get("user")).get("role_code"));

        Map<String, Object> disable = new LinkedHashMap<>();
        disable.put("status", "INACTIVE");
        disable.put("expected_version", 1);
        Reply disabled = call("PUT", "/api/v1/users/U-NEW-TA", adminToken, disable, "disable-1");
        assertEquals(200, disabled.status());
        assertEquals("INACTIVE", disabled.str("status"));
        assertEquals(2, ((Number) disabled.body().get("version")).intValue());
        assertEquals(401, call("GET", "/api/v1/auth/me", newToken, null, null).status());
        Reply refusedLogin = login("new_team_assistant", "NewPassw0rd!");
        assertEquals(403, refusedLogin.status());
        assertEquals("ACCOUNT_DISABLED", refusedLogin.str("code"));

        Reply stale = call("PUT", "/api/v1/users/U-NEW-TA", adminToken, Map.of(
                "status", "ACTIVE", "expected_version", 1), "enable-stale");
        assertEquals(409, stale.status());
        assertEquals("VERSION_CONFLICT", stale.str("code"));

        Reply enabled = call("PUT", "/api/v1/users/U-NEW-TA", adminToken, Map.of(
                "status", "ACTIVE", "expected_version", 2), "enable-2");
        assertEquals(200, enabled.status());
        assertEquals("ACTIVE", enabled.str("status"));
        assertEquals(3, ((Number) enabled.body().get("version")).intValue());
        String activeToken = login("new_team_assistant", "NewPassw0rd!").str("access_token");
        assertNotNull(activeToken);

        Reply reset = call("POST", "/api/v1/users/U-NEW-TA/reset-password", adminToken,
                Map.of("new_password", "ResetPassw0rd!", "expected_version", 3), "reset-1");
        assertEquals(200, reset.status());
        assertEquals(4, ((Number) reset.body().get("version")).intValue());
        assertEquals(401, call("GET", "/api/v1/auth/me", activeToken, null, null).status());
        assertEquals(401, login("new_team_assistant", "NewPassw0rd!").status());
        Reply resetLogin = login("new_team_assistant", "ResetPassw0rd!");
        assertEquals(200, resetLogin.status());
        String resetToken = resetLogin.str("access_token");

        Reply selfDisable = call("PUT", "/api/v1/users/U-ADMIN", adminToken, Map.of(
                "status", "INACTIVE", "expected_version", 1), "self-disable");
        assertEquals(409, selfDisable.status());
        assertEquals("SELF_LOCKOUT", selfDisable.str("code"));

        Reply logout = call("POST", "/api/v1/auth/logout", resetToken, null, "logout-1");
        assertEquals(204, logout.status());
        assertEquals(401, call("GET", "/api/v1/auth/me", resetToken, null, null).status());
        assertEquals(204, call("POST", "/api/v1/auth/logout", resetToken, null, "logout-1").status());

        Reply roles = call("GET", "/api/v1/roles?page_size=100", employeeToken, null, null);
        assertEquals(200, roles.status());
        assertEquals(6, ((Number) roles.body().get("total")).intValue());
        assertTrue(roles.text().contains("SYSTEM_ADMIN"));
        assertTrue(roles.text().contains("identity:user:create"));
        createdVersion = 4;
    }

    @Test
    @Order(4)
    void auditTrailIsPersistentAndReadableByAdminAndAuditor() {
        Reply audits = call("GET", "/api/v1/identity-audits?object_type=USER&object_id=U-NEW-TA&page_size=100",
                adminToken, null, null);
        assertEquals(200, audits.status());
        assertTrue(((Number) audits.body().get("total")).intValue() >= 4);
        List<?> items = (List<?>) audits.body().get("items");
        Map<?, ?> first = (Map<?, ?>) items.getFirst();
        assertTrue(first.containsKey("before_version"));
        assertTrue(first.containsKey("after_version"));
        assertTrue(first.containsKey("traceId"));
        assertTrue(first.containsKey("occurred_at"));
        assertTrue(first.containsKey("action"));
        assertEquals("identity", first.get("service"));
        assertEquals("U-ADMIN", first.get("actor_id"));
        Reply employee = call("GET", "/api/v1/identity-audits", employeeToken, null, null);
        assertEquals(403, employee.status());
    }
}
