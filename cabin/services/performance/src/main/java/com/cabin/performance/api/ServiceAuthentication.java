package com.cabin.performance.api;

import jakarta.servlet.FilterChain;
import jakarta.servlet.ServletException;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import org.springframework.core.env.Environment;
import org.springframework.security.authentication.UsernamePasswordAuthenticationToken;
import org.springframework.security.core.authority.SimpleGrantedAuthority;
import org.springframework.security.core.context.SecurityContextHolder;
import org.springframework.web.filter.OncePerRequestFilter;

import java.io.IOException;
import java.nio.charset.StandardCharsets;
import java.security.MessageDigest;
import java.util.List;
import java.util.Map;

public final class ServiceAuthentication extends OncePerRequestFilter {
    private final Map<String, String> tokens;

    public ServiceAuthentication(Environment environment) {
        tokens = Map.of("event", environment.getProperty("performance.tokens.event", ""),
                "personnel", environment.getProperty("performance.tokens.personnel", ""),
                "workflow", environment.getProperty("performance.tokens.workflow", ""));
    }

    @Override
    protected void doFilterInternal(HttpServletRequest request, HttpServletResponse response, FilterChain chain)
            throws ServletException, IOException {
        response.setHeader("X-Trace-Id", CalculationController.traceId(request));
        String header = request.getHeader("Authorization");
        if (header != null && header.startsWith("Bearer ")) {
            String name = request.getHeader("X-Service-Name");
            String token = name == null ? "" : tokens.getOrDefault(name, "");
            if (token.isBlank() || !MessageDigest.isEqual(token.getBytes(StandardCharsets.UTF_8),
                    header.substring(7).getBytes(StandardCharsets.UTF_8))) {
                response.sendError(HttpServletResponse.SC_UNAUTHORIZED);
                return;
            }
            var auth = UsernamePasswordAuthenticationToken.authenticated(name, null,
                    List.of(new SimpleGrantedAuthority(name)));
            SecurityContextHolder.getContext().setAuthentication(auth);
        }
        chain.doFilter(request, response);
    }
}
