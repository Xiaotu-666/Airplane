package com.cabin.identity.web;

import com.cabin.identity.application.AuthService;
import com.cabin.identity.domain.IdentityActor;
import jakarta.servlet.FilterChain;
import jakarta.servlet.ServletException;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import java.io.IOException;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;
import java.util.UUID;
import org.slf4j.MDC;
import org.springframework.core.Ordered;
import org.springframework.core.annotation.Order;
import org.springframework.dao.DataAccessException;
import org.springframework.stereotype.Component;
import org.springframework.web.filter.OncePerRequestFilter;
import tools.jackson.databind.ObjectMapper;

/** Trace propagation plus bearer validation for every protected public API. */
@Component
@Order(Ordered.HIGHEST_PRECEDENCE + 20)
public class IdentityAuthFilter extends OncePerRequestFilter {
    private final AuthService auth;
    private final ObjectMapper json;

    public IdentityAuthFilter(AuthService auth, ObjectMapper json) {
        this.auth = auth;
        this.json = json;
    }

    @Override
    protected void doFilterInternal(HttpServletRequest request, HttpServletResponse response, FilterChain chain)
            throws ServletException, IOException {
        String supplied = request.getHeader("X-Trace-Id");
        String trace = supplied != null && supplied.matches("[A-Za-z0-9._:-]{1,100}")
                ? supplied : UUID.randomUUID().toString();
        request.setAttribute("traceId", trace);
        response.setHeader("X-Trace-Id", trace);
        MDC.put("traceId", trace);
        try {
            String path = request.getRequestURI();
            boolean protectedApi = path.startsWith("/api/") && !publicApi(request.getMethod(), path);
            if (protectedApi) {
                IdentityActor actor;
                try {
                    actor = auth.authenticate(AuthService.bearerToken(request.getHeader("Authorization")));
                } catch (DataAccessException unavailable) {
                    reject(response, 503, "DEPENDENCY_UNAVAILABLE", "身份服务数据库暂时不可用", trace);
                    return;
                }
                if (actor == null) {
                    reject(response, 401, "UNAUTHENTICATED", "请先登录或更新令牌", trace);
                    return;
                }
                request.setAttribute("identityActor", actor);
            }
            chain.doFilter(request, response);
        } finally {
            MDC.remove("traceId");
        }
    }

    private static boolean publicApi(String method, String path) {
        return ("POST".equals(method) && "/api/v1/auth/login".equals(path))
                || ("POST".equals(method) && "/api/v1/auth/logout".equals(path));
    }

    private void reject(HttpServletResponse response, int status, String code, String message, String trace)
            throws IOException {
        response.setStatus(status);
        response.setContentType("application/json;charset=UTF-8");
        response.setCharacterEncoding("UTF-8");
        Map<String, Object> body = new LinkedHashMap<>();
        body.put("code", code);
        body.put("message", message);
        body.put("traceId", trace);
        body.put("details", List.of());
        json.writeValue(response.getOutputStream(), body);
    }
}
