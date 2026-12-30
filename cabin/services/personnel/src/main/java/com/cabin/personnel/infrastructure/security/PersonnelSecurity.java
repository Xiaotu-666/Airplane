package com.cabin.personnel.infrastructure.security;

import com.cabin.personnel.api.exception.*;
import jakarta.servlet.*;
import jakarta.servlet.http.*;
import java.io.IOException;
import java.net.URI;
import java.net.http.HttpClient;
import java.time.Duration;
import java.util.*;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.context.annotation.*;
import org.springframework.http.client.JdkClientHttpRequestFactory;
import org.springframework.security.authentication.UsernamePasswordAuthenticationToken;
import org.springframework.security.config.annotation.web.builders.HttpSecurity;
import org.springframework.security.config.http.SessionCreationPolicy;
import org.springframework.security.core.context.SecurityContextHolder;
import org.springframework.security.web.SecurityFilterChain;
import org.springframework.security.web.authentication.AnonymousAuthenticationFilter;
import org.springframework.web.client.*;
import org.springframework.web.filter.OncePerRequestFilter;
import tools.jackson.databind.ObjectMapper;

@Configuration
public class PersonnelSecurity {
    @Bean
    SecurityFilterChain chain(HttpSecurity http,ObjectMapper json,
            @Value("${CABIN_TOKEN_PERFORMANCE:}") String performanceToken,
            @Value("${CABIN_TOKEN_WORKFLOW:}") String workflowToken,
            @Value("${CABIN_TOKEN_EVENT:}") String eventToken,
            @Value("${CABIN_TOKEN_PERSONNEL:}") String personnelToken,
            @Value("${PERSONNEL_IDENTITY_URL:}") String url) throws Exception {
        var factory=new JdkClientHttpRequestFactory(HttpClient.newBuilder()
            .connectTimeout(Duration.ofSeconds(2)).build());
        factory.setReadTimeout(Duration.ofSeconds(3));
        var client=RestClient.builder().requestFactory(factory).build();
        var filter=new OncePerRequestFilter() {
            @Override
            protected void doFilterInternal(HttpServletRequest req,HttpServletResponse res,FilterChain chain)
                    throws ServletException,IOException {
                String trace=req.getHeader("X-Trace-Id");
                if (trace==null || !trace.matches("[A-Za-z0-9._-]{1,128}")) trace=UUID.randomUUID().toString();
                req.setAttribute("traceId",trace);
                res.setHeader("X-Trace-Id",trace);
                if (req.getServletPath().startsWith("/internal/")) {
                    String auth=req.getHeader("Authorization");
                    Problem denied=null;
                    String path=req.getServletPath();
                    String caller=req.getHeader("X-Service-Name");
                    boolean workflow=path.startsWith("/internal/v1/source-guards")
                        || path.equals("/internal/v1/personnel-audits") || path.equals("/internal/v1/attendance-corrections");
                    boolean event="event".equals(caller) && path.equals("/internal/v1/employee-references");
                    String peer=workflow?"workflow":event?"event":"performance";
                    String token=workflow?workflowToken:event?eventToken:performanceToken;
                    boolean sharedToken=(!"performance".equals(peer) && token.equals(performanceToken))
                        || (!"workflow".equals(peer) && token.equals(workflowToken))
                        || (!"event".equals(peer) && token.equals(eventToken));
                    if (token.isBlank() || sharedToken || auth==null || !java.security.MessageDigest.isEqual(
                            ("Bearer "+token).getBytes(java.nio.charset.StandardCharsets.UTF_8),
                            auth.getBytes(java.nio.charset.StandardCharsets.UTF_8))) {
                        denied=new Problem(401,"UNAUTHORIZED","需要有效的服务凭据");
                    } else if (!peer.equals(caller)) {
                        denied=Problem.forbidden();
                    }
                    if (denied!=null) {
                        res.setStatus(denied.status);
                        res.setContentType("application/json;charset=UTF-8");
                        json.writeValue(res.getOutputStream(),ApiErrors.body(denied,req));
                        return;
                    }
                    SecurityContextHolder.getContext().setAuthentication(
                        UsernamePasswordAuthenticationToken.authenticated(peer,null,
                            List.of(new org.springframework.security.core.authority.SimpleGrantedAuthority(
                                workflow?"WORKFLOW":event?"REFERENCE_READ":"SNAPSHOT_READ"))));
                } else if (req.getServletPath().startsWith("/api/")) {
                    try {
                        Actor actor=authenticate(client,url,req.getHeader("Authorization"),trace,personnelToken);
                        boolean importing=req.getServletPath().startsWith("/api/v1/imports/");
                        boolean assigning=req.getServletPath().equals("/api/v1/assignments")
                            || req.getServletPath().startsWith("/api/v1/assignments/");
                        if (!"GET".equals(req.getMethod()) &&
                                !(req.getServletPath().startsWith("/api/v1/exports/") ? actor.canExport() :
                                    req.getServletPath().startsWith("/api/v1/attendance-corrections") ?
                                    Set.of("TEAM_ASSISTANT","DEPT_REVIEWER").contains(actor.role()) :
                                    assigning ? actor.assignmentWriter() :
                                    importing ? actor.canImport() : actor.writable())) throw Problem.forbidden();
                        SecurityContextHolder.getContext().setAuthentication(
                            UsernamePasswordAuthenticationToken.authenticated(actor,null,List.of()));
                        res.setHeader("X-Personnel-Write",Boolean.toString(actor.writable()));
                        res.setHeader("X-Personnel-Export",Boolean.toString(actor.canExport()));
                        res.setHeader("X-Attendance-Import",Boolean.toString(actor.canImport()));
                        res.setHeader("X-Attendance-Corrections",Boolean.toString(
                            Set.of("TEAM_ASSISTANT","DEPT_REVIEWER","AUDITOR").contains(actor.role())));
                        res.setHeader("X-Directory-Import",actor.writable()?"employees":
                            actor.canImport()?"employees,assignments":"");
                    } catch (Problem p) {
                        res.setStatus(p.status);
                        res.setContentType("application/json;charset=UTF-8");
                        json.writeValue(res.getOutputStream(),ApiErrors.body(p,req));
                        return;
                    }
                }
                chain.doFilter(req,res);
            }
        };
        return http.csrf(c -> c.disable()).sessionManagement(s -> s.sessionCreationPolicy(SessionCreationPolicy.STATELESS))
            .authorizeHttpRequests(a -> a.requestMatchers("/actuator/health","/actuator/health/**").permitAll()
                .requestMatchers("/internal/v1/employee-references").hasAnyAuthority("REFERENCE_READ","SNAPSHOT_READ")
                .requestMatchers("/internal/v1/personnel-snapshots","/internal/v1/personnel-snapshots/*",
                        "/internal/v1/input-versions","/internal/v1/dashboard-indicators").hasAuthority("SNAPSHOT_READ")
                .requestMatchers("/internal/v1/source-guards","/internal/v1/source-guards/**",
                    "/internal/v1/personnel-audits","/internal/v1/attendance-corrections").hasAuthority("WORKFLOW")
                .requestMatchers("/api/v1/exports/employees","/api/v1/exports/assignments",
                    "/api/v1/export-tasks/*","/api/v1/export-tasks/*/download").authenticated()
                .requestMatchers("/api/v1/attendance-corrections","/api/v1/attendance-corrections/**",
                    "/api/v1/employees","/api/v1/employees/*","/api/v1/organizations",
                    "/api/v1/attendance","/api/v1/attendance/*/revisions","/api/v1/attendance/completeness",
                    "/api/v1/imports/attendance","/api/v1/imports/employees","/api/v1/imports/assignments",
                    "/api/v1/assignments","/api/v1/assignments/**")
                .authenticated().anyRequest().denyAll())
            .addFilterBefore(filter,AnonymousAuthenticationFilter.class).build();
    }

    private static Actor authenticate(RestClient client,String url,String header,String trace,String personnelToken) {
        var unauthorized=new Problem(401,"UNAUTHORIZED","请先登录或更新令牌");
        var unavailable=new Problem(503,"DEPENDENCY_UNAVAILABLE","身份服务未配置或暂时不可用");
        if (header==null || !header.matches("(?i)Bearer [^\\s]{1,8192}")) throw unauthorized;
        if (url.isBlank()) throw unavailable;
        try {
            Actor actor=client.get().uri(URI.create(url)).header("Authorization",header)
                .header("X-Internal-Token",personnelToken).header("X-Trace-Id",trace).retrieve().body(Actor.class);
            if (actor==null) throw unavailable;
            actor.check();
            return actor;
        } catch (HttpClientErrorException.Unauthorized ex) { throw unauthorized; }
        catch (HttpClientErrorException.Forbidden ex) { throw Problem.forbidden(); }
        catch (RestClientException | IllegalArgumentException ex) { throw unavailable; }
    }
}
