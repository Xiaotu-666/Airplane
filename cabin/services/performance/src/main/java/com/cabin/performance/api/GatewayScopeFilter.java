package com.cabin.performance.api;

import com.cabin.performance.application.GatewayScope;
import jakarta.servlet.FilterChain;
import jakarta.servlet.ServletException;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import java.io.IOException;
import java.nio.charset.StandardCharsets;
import java.security.MessageDigest;
import java.util.Set;
import org.springframework.core.env.Environment;
import org.springframework.web.filter.OncePerRequestFilter;

/**
 * The gateway authenticates the user, then forwards the identity's data grant over the trusted
 * service network. A shared secret prevents a business client from injecting the same headers.
 */
public final class GatewayScopeFilter extends OncePerRequestFilter {
    private static final Set<String> GRANTS = Set.of("ALL", "TEAM", "BASE", "SELF");
    private final String secret;

    public GatewayScopeFilter(Environment environment) {
        this.secret = environment.getProperty("performance.gateway-secret", "");
    }

    @Override
    protected void doFilterInternal(HttpServletRequest request, HttpServletResponse response, FilterChain chain)
            throws ServletException, IOException {
        String actor = request.getHeader("X-Cabin-Actor-Id");
        String role = request.getHeader("X-Cabin-Actor-Role");
        String grant = request.getHeader("X-Cabin-Scope-Type");
        String scope = request.getHeader("X-Cabin-Scope-Id");
        String employee = request.getHeader("X-Cabin-Employee-Id");
        boolean claimsPresent = actor != null || role != null || grant != null || scope != null || employee != null
                || request.getHeader("X-Cabin-Gateway-Secret") != null;
        if (!claimsPresent) {
            chain.doFilter(request, response);
            return;
        }
        String presented = request.getHeader("X-Cabin-Gateway-Secret");
        boolean secretOk = !secret.isBlank() && presented != null
                && MessageDigest.isEqual(secret.getBytes(StandardCharsets.UTF_8),
                presented.getBytes(StandardCharsets.UTF_8));
        if (!secretOk || actor == null || role == null || grant == null || scope == null
                || actor.isBlank() || actor.length() > 100 || !role.matches("[A-Z_]{3,40}")
                || !GRANTS.contains(grant) || !scope.matches("[A-Za-z0-9._-]{1,100}")
                || !consistent(grant, scope, employee, role)) {
            response.setStatus(HttpServletResponse.SC_FORBIDDEN);
            response.setContentType("application/json;charset=UTF-8");
            response.getWriter().write("{\"code\":\"SCOPE_SIGNATURE_INVALID\",\"message\":\"网关头校验失败\","
                    + "\"traceId\":\"" + CalculationController.traceId(request) + "\",\"details\":[]}");
            return;
        }
        GatewayScope.set(new GatewayScope.Scope(actor, role, grant, scope));
        try {
            chain.doFilter(request, response);
        } finally {
            GatewayScope.clear();
        }
    }

    private static boolean consistent(String grant, String scope, String employee, String role) {
        return switch (grant) {
            case "ALL" -> "CO-SIM".equals(scope);
            case "SELF" -> "EMPLOYEE".equals(role) && scope.equals(employee);
            case "TEAM" -> scope.matches("TEAM-[A-Za-z0-9._-]{1,80}");
            case "BASE" -> scope.matches("BASE-[A-Za-z0-9._-]{1,80}");
            default -> false;
        };
    }
}
