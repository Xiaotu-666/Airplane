package com.cabin.gateway;

import java.net.URI;
import java.nio.charset.StandardCharsets;
import java.time.Duration;
import java.util.Base64;
import java.util.List;
import java.util.Map;
import java.util.UUID;
import java.util.regex.Matcher;
import java.util.regex.Pattern;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.slf4j.MDC;
import org.springframework.cloud.gateway.filter.GatewayFilterChain;
import org.springframework.cloud.gateway.filter.GlobalFilter;
import org.springframework.core.Ordered;
import org.springframework.core.env.Environment;
import org.springframework.core.io.buffer.DataBuffer;
import org.springframework.http.HttpHeaders;
import org.springframework.http.HttpMethod;
import org.springframework.http.HttpStatus;
import org.springframework.http.MediaType;
import org.springframework.http.server.reactive.ServerHttpRequest;
import org.springframework.http.server.reactive.ServerHttpResponse;
import org.springframework.stereotype.Component;
import org.springframework.web.reactive.function.client.WebClient;
import org.springframework.web.reactive.function.client.WebClientResponseException;
import org.springframework.web.server.ServerWebExchange;
import reactor.core.publisher.Mono;
import tools.jackson.databind.ObjectMapper;

/**
 * Entry authentication and policy boundary. Business services still verify the user token or the
 * signed gateway claims themselves; this filter never trusts client-supplied role/scope headers.
 */
@Component
public class AuthRoutingFilter implements GlobalFilter, Ordered {
    private static final Logger LOG = LoggerFactory.getLogger(AuthRoutingFilter.class);
    private static final Pattern BEARER = Pattern.compile("(?i)^Bearer ([^\\s]{1,512})$");
    private static final Pattern TRACE = Pattern.compile("[A-Za-z0-9._:-]{1,100}");
    private static final List<String> INTERNAL_HEADERS = List.of("X-Service-Name", "X-Subject-Id", "X-Role",
            "X-Role-Code", "X-Employee-Id", "X-Team-Id", "X-User-Id", "X-Scope", "X-Scope-Type", "X-Scope-Id",
            "X-Internal-Token", "X-Cabin-Actor-Id", "X-Cabin-Actor-Role", "X-Cabin-Scope-Type", "X-Cabin-Scope-Id",
            "X-Cabin-Gateway-Secret", "X-Cabin-Employee-Id");

    private final WebClient identity;
    private final ObjectMapper json;
    private final String gatewayToken;
    private final String operatorPassword;
    private final String operator;
    private final String sharedSecret;

    public AuthRoutingFilter(Environment environment, ObjectMapper json) {
        this.json = json;
        this.gatewayToken = environment.getProperty("cabin.gateway.token", "");
        this.operatorPassword = environment.getProperty("cabin.gateway.performance.password", "");
        this.operator = environment.getProperty("cabin.gateway.performance.operator", "performance-operator");
        this.sharedSecret = environment.getProperty("cabin.gateway.performance.secret", "");
        String identityUrl = environment.getProperty("cabin.gateway.identity-url", "");
        this.identity = WebClient.builder().baseUrl(identityUrl).build();
    }

    @Override
    public int getOrder() {
        return -100;
    }

    @Override
    public Mono<Void> filter(ServerWebExchange exchange, GatewayFilterChain chain) {
        ServerHttpRequest original = exchange.getRequest();
        String path = original.getURI().getPath();
        String supplied = original.getHeaders().getFirst("X-Trace-Id");
        String trace = supplied != null && TRACE.matcher(supplied).matches() ? supplied : UUID.randomUUID().toString();
        MDC.put("traceId", trace);
        ServerHttpResponse response = exchange.getResponse();
        response.getHeaders().set("X-Trace-Id", trace);
        exchange.getAttributes().put("cabin.trace", trace);
        ServerHttpRequest clean = original.mutate().headers(headers -> {
            for (String name : INTERNAL_HEADERS) headers.remove(name);
            headers.set("X-Trace-Id", trace);
        }).build();
        ServerWebExchange safe = exchange.mutate().request(clean).build();
        Mono<Void> result;
        if (!path.startsWith("/api/v1/")) {
            result = chain.filter(safe);
        } else if ("POST".equalsIgnoreCase(original.getMethod().name()) && "/api/v1/auth/login".equals(path)) {
            result = chain.filter(safe);
        } else {
            result = authenticate(clean, trace)
                    .flatMap(actor -> {
                        if (!path.startsWith("/api/v1/") || isIdentityOnly(path)) {
                            return chain.filter(safe);
                        }
                        if (isPerformance(path)) {
                            return routePerformance(safe, chain, actor, trace);
                        }
                        return chain.filter(safe);
                    });
        }
        return result.onErrorResume(GatewayFailure.class,
                        failure -> GatewayFailure.write(exchange, failure.status, failure.code, failure.getMessage(),
                                trace, json))
                .doFinally(signal -> MDC.remove("traceId"));
    }

    private Mono<Map<String, Object>> authenticate(ServerHttpRequest request, String trace) {
        String authorization = request.getHeaders().getFirst(HttpHeaders.AUTHORIZATION);
        Matcher matcher = authorization == null ? null : BEARER.matcher(authorization);
        if (matcher == null || !matcher.matches()) {
            return Mono.error(new GatewayFailure(401, "UNAUTHENTICATED", "请先登录或更新令牌"));
        }
        if (gatewayToken.isBlank()) {
            return Mono.error(new GatewayFailure(503, "DEPENDENCY_UNAVAILABLE", "网关尚未配置身份服务凭据"));
        }
        String token = matcher.group(1);
        return identity.post().uri("/internal/v1/auth/introspect")
                .header(HttpHeaders.AUTHORIZATION, "Bearer " + gatewayToken)
                .header("X-Service-Name", "gateway").header("X-Trace-Id", trace)
                .contentType(MediaType.APPLICATION_JSON).bodyValue(Map.of("token", token))
                .retrieve().bodyToMono(new org.springframework.core.ParameterizedTypeReference<Map<String, Object>>() {})
                .timeout(Duration.ofSeconds(4))
                .flatMap(actor -> {
                    if (!Boolean.TRUE.equals(actor.get("active"))) {
                        return Mono.error(new GatewayFailure(401, "UNAUTHENTICATED", "请先登录或更新令牌"));
                    }
                    return Mono.just(actor);
                })
                .onErrorMap(WebClientResponseException.class,
                        error -> new GatewayFailure(503, "DEPENDENCY_UNAVAILABLE", "身份服务暂时不可用"))
                .onErrorMap(error -> !(error instanceof GatewayFailure),
                        error -> new GatewayFailure(503, "DEPENDENCY_UNAVAILABLE", "身份服务暂时不可用"));
    }

    private Mono<Void> routePerformance(ServerWebExchange exchange, GatewayFilterChain chain,
                                        Map<String, Object> actor, String trace) {
        String method = exchange.getRequest().getMethod().name();
        String path = exchange.getRequest().getURI().getPath();
        String role = text(actor.get("role_code"));
        if ("POST".equals(method) && "/api/v1/exports/results".equals(path)
                && List.of("SYSTEM_ADMIN", "AUDITOR").contains(role)) {
            return GatewayFailure.write(exchange, 403, "FORBIDDEN", "当前账号无绩效导出权限", trace, json);
        }
        if (operatorPassword.isBlank() || sharedSecret.isBlank()) {
            return GatewayFailure.write(exchange, 503, "DEPENDENCY_UNAVAILABLE", "网关尚未配置绩效路由凭据", trace, json);
        }
        String basic = Base64.getEncoder().encodeToString((operator + ":" + operatorPassword)
                .getBytes(StandardCharsets.UTF_8));
        ServerHttpRequest request = exchange.getRequest().mutate().headers(headers -> {
            headers.set(HttpHeaders.AUTHORIZATION, "Basic " + basic);
            headers.set("X-Cabin-Gateway-Secret", sharedSecret);
            headers.set("X-Cabin-Actor-Id", text(actor.get("user_id")));
            headers.set("X-Cabin-Actor-Role", role);
            headers.set("X-Cabin-Scope-Type", text(actor.get("scope_type")));
            headers.set("X-Cabin-Scope-Id", text(actor.get("scope_id")));
        }).build();
        return chain.filter(exchange.mutate().request(request).build());
    }

    private static boolean isIdentityOnly(String path) {
        return path.startsWith("/api/v1/auth/") || path.startsWith("/api/v1/users")
                || path.equals("/api/v1/roles") || path.equals("/api/v1/identity-audits");
    }

    private static boolean isPerformance(String path) {
        if (path.startsWith("/api/v1/export-tasks/")) {
            return !path.startsWith("/api/v1/export-tasks/PER-") && !path.startsWith("/api/v1/export-tasks/EXP-");
        }
        return path.startsWith("/api/v1/performance/") || path.startsWith("/api/v1/calculations")
                || path.startsWith("/api/v1/result-versions/") || path.startsWith("/api/v1/results")
                || path.equals("/api/v1/dashboard") || path.equals("/api/v1/exports/results");
    }

    private static String text(Object value) {
        return value == null ? "" : value.toString();
    }

    private static final class GatewayFailure extends RuntimeException {
        final int status;
        final String code;

        GatewayFailure(int status, String code, String message) {
            super(message);
            this.status = status;
            this.code = code;
        }

        static Mono<Void> write(ServerWebExchange exchange, int status, String code, String message, String trace,
                                ObjectMapper json) {
            ServerHttpResponse response = exchange.getResponse();
            response.setStatusCode(HttpStatus.valueOf(status));
            response.getHeaders().setContentType(MediaType.APPLICATION_JSON);
            try {
                byte[] bytes = json.writeValueAsBytes(Map.of("code", code, "message", message, "traceId", trace,
                        "details", List.of()));
                DataBuffer buffer = response.bufferFactory().wrap(bytes);
                return response.writeWith(Mono.just(buffer));
            } catch (RuntimeException error) {
                return response.setComplete();
            }
        }
    }
}
