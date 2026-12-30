package com.cabin.gateway;

import static org.junit.jupiter.api.Assertions.*;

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
import java.util.Base64;
import java.util.List;
import java.util.Map;
import java.util.concurrent.Executors;
import org.junit.jupiter.api.AfterAll;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.test.context.DynamicPropertyRegistry;
import org.springframework.test.context.DynamicPropertySource;
import tools.jackson.core.type.TypeReference;
import tools.jackson.databind.ObjectMapper;

@SpringBootTest(webEnvironment = SpringBootTest.WebEnvironment.RANDOM_PORT, properties = {
        "cabin.gateway.token=gw-test-token",
        "cabin.gateway.performance.secret=gateway-shared-secret",
        "cabin.gateway.performance.operator=performance-operator",
        "cabin.gateway.performance.password=operator-password"
})
class GatewayPolicyIntegrationTest {
    static final ObjectMapper JSON = new ObjectMapper();
    static final Stub IDENTITY = new Stub("identity");
    static final Stub PERFORMANCE = new Stub("performance");
    static final Stub PERSONNEL = new Stub("personnel");
    static final Stub EVENT = new Stub("event");
    static {
        IDENTITY.start();
        PERFORMANCE.start();
        PERSONNEL.start();
        EVENT.start();
    }

    @DynamicPropertySource
    static void targets(DynamicPropertyRegistry registry) {
        registry.add("IDENTITY_URL", IDENTITY::base);
        registry.add("PERFORMANCE_URL", PERFORMANCE::base);
        registry.add("PERSONNEL_URL", PERSONNEL::base);
        registry.add("EVENT_URL", EVENT::base);
        registry.add("WORKFLOW_URL", PERFORMANCE::base);
        registry.add("CABIN_FRONTEND_DIR", () -> java.nio.file.Path.of("target", "no-frontend").toAbsolutePath().toString());
    }

    @AfterAll
    static void stop() {
        IDENTITY.stop();
        PERFORMANCE.stop();
        PERSONNEL.stop();
        EVENT.stop();
    }

    @Value("${local.server.port}")
    int port;
    private final HttpClient http = HttpClient.newBuilder().connectTimeout(Duration.ofSeconds(3)).build();

    private HttpResponse<String> call(String method, String path, String token, String body, Map<String, String> headers) {
        try {
            HttpRequest.Builder builder = HttpRequest.newBuilder(URI.create("http://127.0.0.1:" + port + path))
                    .timeout(Duration.ofSeconds(15)).header("Accept", "application/json");
            if (token != null) builder.header("Authorization", "Bearer " + token);
            if (headers != null) headers.forEach(builder::header);
            if (body != null) builder.header("Content-Type", "application/json");
            builder.method(method, body == null ? HttpRequest.BodyPublishers.noBody()
                    : HttpRequest.BodyPublishers.ofString(body));
            return http.send(builder.build(), HttpResponse.BodyHandlers.ofString());
        } catch (Exception ex) {
            throw new RuntimeException(ex);
        }
    }

    private static Map<String, Object> map(HttpResponse<String> response) {
        return JSON.readValue(response.body(), new TypeReference<Map<String, Object>>() {});
    }

    @Test
    void authenticatesAtEntryStripsForgeriesAndForwardsScopedPerformanceGrant() {
        HttpResponse<String> anonymous = call("GET", "/api/v1/users", null, null, null);
        assertEquals(401, anonymous.statusCode());
        assertEquals("UNAUTHENTICATED", map(anonymous).get("code"));
        assertNotNull(anonymous.headers().firstValue("X-Trace-Id").orElse(null));
        assertEquals(0, PERFORMANCE.hits.size());

        HttpResponse<String> health = call("GET", "/actuator/health", null, null, null);
        assertEquals(200, health.statusCode());

        // Login is routed to identity without a bearer; no introspection is required for this public endpoint.
        HttpResponse<String> login = call("POST", "/api/v1/auth/login", null,
                "{\"username\":\"sim_emp_0001\",\"password\":\"secret\"}", null);
        assertEquals(200, login.statusCode());
        assertEquals("identity", map(login).get("target"));
        assertEquals("/api/v1/auth/login", map(login).get("path"));

        // Identity-owned admin lookup is routed to identity and the client cannot inject an identity header.
        HttpResponse<String> users = call("GET", "/api/v1/users?page=1", "admin-token", null,
                Map.of("X-Cabin-Actor-Id", "hacker", "X-Role-Code", "SYSTEM_ADMIN", "X-Service-Name", "workflow",
                        "X-Cabin-Gateway-Secret", "forged", "X-Trace-Id", "trace-gateway-1"));
        assertEquals(200, users.statusCode());
        Map<String, Object> identityEcho = map(users);
        assertEquals("identity", identityEcho.get("target"));
        assertEquals("Bearer admin-token", identityEcho.get("authorization"));
        assertEquals("null", identityEcho.get("x-cabin-actor-id"));
        assertEquals("null", identityEcho.get("x-role-code"));
        assertEquals("null", identityEcho.get("x-service-name"));
        assertEquals("null", identityEcho.get("x-cabin-gateway-secret"));
        assertEquals("trace-gateway-1", identityEcho.get("x-trace-id"));
        assertEquals("trace-gateway-1", users.headers().firstValue("X-Trace-Id").orElse(""));

        // Team leader's request is converted to the operator credential with a signed effective scope.
        HttpResponse<String> results = call("GET", "/api/v1/results?period_id=2025-03", "tl-token", null,
                Map.of("X-Cabin-Actor-Id", "U-ADMIN", "X-Cabin-Actor-Role", "SYSTEM_ADMIN",
                        "X-Cabin-Scope-Type", "ALL", "X-Cabin-Scope-Id", "CO-SIM", "X-Cabin-Gateway-Secret", "forged",
                        "X-Service-Name", "performance"));
        assertEquals(200, results.statusCode());
        Map<String, Object> echo = map(results);
        assertEquals("performance", echo.get("target"));
        String basic = Base64.getEncoder().encodeToString("performance-operator:operator-password".getBytes(StandardCharsets.UTF_8));
        assertEquals("Basic " + basic, echo.get("authorization"));
        assertEquals("U-TL-01-01", echo.get("x-cabin-actor-id"));
        assertEquals("TEAM_LEADER", echo.get("x-cabin-actor-role"));
        assertEquals("TEAM", echo.get("x-cabin-scope-type"));
        assertEquals("TEAM-01-01", echo.get("x-cabin-scope-id"));
        assertEquals("gateway-shared-secret", echo.get("x-cabin-gateway-secret"));
        assertFalse(String.valueOf(echo.get("authorization")).contains("tl-token"));

        HttpResponse<String> versions = call("GET", "/api/v1/result-versions", "emp-token", null, null);
        assertEquals(200, versions.statusCode());
        assertEquals("performance", map(versions).get("target"));
        assertEquals("Basic " + basic, map(versions).get("authorization"));
        assertEquals("SIM-E0001", map(versions).get("x-cabin-employee-id"));

        // Export write restriction is enforced at the gateway before forwarding.
        HttpResponse<String> adminExport = call("POST", "/api/v1/exports/results", "admin-token",
                "{\"format\":\"CSV\",\"filters\":{\"version_id\":\"V1\"}}", Map.of("Idempotency-Key", "k1"));
        assertEquals(403, adminExport.statusCode());
        assertEquals("FORBIDDEN", map(adminExport).get("code"));
        HttpResponse<String> auditorExport = call("POST", "/api/v1/exports/results", "auditor-token",
                "{\"format\":\"CSV\",\"filters\":{\"version_id\":\"V1\"}}", Map.of("Idempotency-Key", "k2"));
        assertEquals(403, auditorExport.statusCode());
        HttpResponse<String> employeeExport = call("POST", "/api/v1/exports/results", "emp-token",
                "{\"format\":\"CSV\",\"filters\":{\"version_id\":\"V1\"}}", Map.of("Idempotency-Key", "k3"));
        assertEquals(200, employeeExport.statusCode());
        assertEquals("SELF", PERFORMANCE.lastEcho().get("x-cabin-scope-type"));
        assertEquals("SIM-E0001", PERFORMANCE.lastEcho().get("x-cabin-scope-id"));
        assertEquals("U-E0001", PERFORMANCE.lastEcho().get("x-cabin-actor-id"));
        assertEquals("SIM-E0001", PERFORMANCE.lastEcho().get("x-cabin-employee-id"));

        HttpResponse<String> invalid = call("GET", "/api/v1/results", "revoked-token", null, null);
        assertEquals(401, invalid.statusCode());
        assertEquals(1, (long) invalid.body().chars().filter(ch -> ch == '{').count());
        assertEquals("UNAUTHENTICATED", map(invalid).get("code"));

        HttpResponse<String> internal = call("GET", "/internal/v1/auth/introspect", null, null, null);
        assertEquals(404, internal.statusCode());
        assertEquals(0, IDENTITY.introspectCount("direct-call"), "internal paths are not routed by the gateway");
    }

    @Test
    void keepsExportStatusAndDownloadWithTheirOwningServices() {
        var targets = Map.of("PER-audit", "personnel", "EXP-audit", "event");
        for (var target : targets.entrySet()) {
            for (String suffix : List.of("", "/download")) {
                String path = "/api/v1/export-tasks/" + target.getKey() + suffix;
                var response = call("GET", path, "tl-token", null, null);
                assertEquals(200, response.statusCode(), path);
                assertEquals(target.getValue(), map(response).get("target"), path);
                assertEquals("Bearer tl-token", map(response).get("authorization"));
            }
        }
    }

    @Test
    void returnsRetryableErrorWhenTheEventServiceExceedsItsResponseTimeout() {
        String trace = "gateway-slow-event";
        long start = System.nanoTime();
        var response = call("GET", "/api/v1/events?page_size=20", "tl-token", null, Map.of("X-Trace-Id", trace));
        Duration elapsed = assertTimeoutResponse(response, trace, start);
        assertTrue(elapsed.compareTo(Duration.ofSeconds(7)) < 0, () -> "Single call elapsed " + elapsed);
        assertTrue(String.valueOf(map(response).get("message")).contains("请稍后重试"));
    }

    @Test
    void sharesTheRequestBudgetBetweenAuthenticationAndImport() {
        String trace = "gateway-slow-import";
        long start = System.nanoTime();
        var response = call("POST", "/api/v1/imports/events", "slow-identity-token", "{}",
                Map.of("X-Trace-Id", trace, "Idempotency-Key", "import-replay-key"));
        Duration elapsed = assertTimeoutResponse(response, trace, start);
        assertTrue(elapsed.compareTo(Duration.ofSeconds(9)) >= 0, () -> "Shared budget elapsed " + elapsed);
        assertEquals(1, EVENT.hits.stream().filter(hit -> trace.equals(hit.get("x-trace-id"))).count());
        assertTrue(String.valueOf(map(response).get("message")).contains("原幂等键重试"));
    }

    private Duration assertTimeoutResponse(HttpResponse<String> response, String trace, long start) {
        Duration elapsed = Duration.ofNanos(System.nanoTime() - start);
        assertTrue(elapsed.compareTo(Duration.ofSeconds(10)) < 0, () -> "Gateway elapsed " + elapsed);
        assertEquals(503, response.statusCode());
        assertEquals(trace, response.headers().firstValue("X-Trace-Id").orElseThrow());
        assertEquals(trace, map(response).get("traceId"));
        assertEquals("DEPENDENCY_UNAVAILABLE", map(response).get("code"));
        System.out.printf("Gateway timeout %s returned %d after %d ms%n", trace, response.statusCode(), elapsed.toMillis());
        return elapsed;
    }

    static final class Stub {
        final String target;
        final HttpServer server;
        final List<Map<String, Object>> hits = new java.util.concurrent.CopyOnWriteArrayList<>();

        Stub(String target) {
            this.target = target;
            try {
                server = HttpServer.create(new InetSocketAddress("127.0.0.1", 0), 0);
            } catch (IOException ex) {
                throw new RuntimeException(ex);
            }
            server.createContext("/", this::handle);
            server.setExecutor(Executors.newCachedThreadPool());
        }

        void start() {
            server.start();
        }

        void stop() {
            server.stop(0);
        }

        String base() {
            return "http://127.0.0.1:" + server.getAddress().getPort();
        }

        Map<String, Object> lastEcho() {
            return hits.getLast();
        }

        int introspectCount(String token) {
            return (int) hits.stream().filter(h -> token.equals(h.get("request_token"))).count();
        }

        private void handle(HttpExchange exchange) throws IOException {
            try {
                String path = exchange.getRequestURI().getPath();
                byte[] bytes = exchange.getRequestBody().readAllBytes();
                String requestToken = "";
                if (path.equals("/internal/v1/auth/introspect")) {
                    Map<String, Object> body = JSON.readValue(new String(bytes, StandardCharsets.UTF_8),
                            new TypeReference<Map<String, Object>>() {});
                    requestToken = String.valueOf(body.get("token"));
                    if ("slow-identity-token".equals(requestToken)) {
                        Thread.sleep(3500);
                    }
                    var auth = exchange.getRequestHeaders().getFirst("Authorization");
                    var service = exchange.getRequestHeaders().getFirst("X-Service-Name");
                    boolean callerOk = "Bearer gw-test-token".equals(auth) && "gateway".equals(service);
                    Map<String, Object> actor = new java.util.LinkedHashMap<>();
                    actor.put("active", callerOk && actorFor(requestToken) != null);
                    if (Boolean.TRUE.equals(actor.get("active"))) actor.putAll(actorFor(requestToken));
                    send(exchange, 200, actor);
                    return;
                }
                if (target.equals("identity")) {
                    Map<String, Object> echo = echo(exchange, path, bytes);
                    hits.add(echo);
                    send(exchange, 200, echo);
                    return;
                }
                Map<String, Object> echo = echo(exchange, path, bytes);
                echo.put("target", target);
                hits.add(echo);
                if ("gateway-slow-event".equals(echo.get("x-trace-id"))) {
                    Thread.sleep(12000);
                } else if ("gateway-slow-import".equals(echo.get("x-trace-id"))) {
                    Thread.sleep(8000);
                }
                send(exchange, 200, echo);
            } catch (Exception error) {
                send(exchange, 500, Map.of("error", String.valueOf(error)));
            }
        }

        private Map<String, Object> echo(HttpExchange exchange, String path, byte[] bytes) {
            Map<String, Object> echo = new java.util.LinkedHashMap<>();
            var h = exchange.getRequestHeaders();
            echo.put("request_token", "");
            echo.put("target", target);
            echo.put("path", path);
            echo.put("method", exchange.getRequestMethod());
            echo.put("body", new String(bytes, StandardCharsets.UTF_8));
            echo.put("authorization", String.valueOf(h.getFirst("Authorization")));
            echo.put("x-cabin-actor-id", String.valueOf(h.getFirst("X-Cabin-Actor-Id")));
            echo.put("x-cabin-actor-role", String.valueOf(h.getFirst("X-Cabin-Actor-Role")));
            echo.put("x-cabin-scope-type", String.valueOf(h.getFirst("X-Cabin-Scope-Type")));
            echo.put("x-cabin-scope-id", String.valueOf(h.getFirst("X-Cabin-Scope-Id")));
            echo.put("x-cabin-employee-id", String.valueOf(h.getFirst("X-Cabin-Employee-Id")));
            echo.put("x-cabin-gateway-secret", String.valueOf(h.getFirst("X-Cabin-Gateway-Secret")));
            echo.put("x-service-name", String.valueOf(h.getFirst("X-Service-Name")));
            echo.put("x-role-code", String.valueOf(h.getFirst("X-Role-Code")));
            echo.put("x-trace-id", String.valueOf(h.getFirst("X-Trace-Id")));
            return echo;
        }

        private static Map<String, Object> actorFor(String token) {
            return switch (token) {
                case "admin-token" -> actor("U-ADMIN", "SYSTEM_ADMIN", "ALL", "CO-SIM", "");
                case "tl-token", "slow-identity-token" -> actor("U-TL-01-01", "TEAM_LEADER", "TEAM", "TEAM-01-01", "");
                case "auditor-token" -> actor("U-AUDIT", "AUDITOR", "ALL", "CO-SIM", "");
                case "emp-token" -> actor("U-E0001", "EMPLOYEE", "SELF", "SIM-E0001", "SIM-E0001");
                default -> null;
            };
        }

        private static Map<String, Object> actor(String id, String role, String scope, String scopeId, String employee) {
            Map<String, Object> actor = new java.util.LinkedHashMap<>();
            actor.put("user_id", id);
            actor.put("role_code", role);
            actor.put("scope_type", scope);
            actor.put("scope_id", scopeId);
            actor.put("employee_id", employee);
            return actor;
        }

        private void send(HttpExchange exchange, int status, Object value) throws IOException {
            byte[] bytes = JSON.writeValueAsString(value).getBytes(StandardCharsets.UTF_8);
            exchange.getResponseHeaders().set("Content-Type", "application/json");
            exchange.sendResponseHeaders(status, bytes.length);
            exchange.getResponseBody().write(bytes);
            exchange.close();
        }
    }
}
