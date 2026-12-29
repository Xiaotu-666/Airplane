package com.airplane.technical;

import jakarta.servlet.FilterChain;
import jakarta.servlet.ServletException;
import jakarta.servlet.http.*;
import org.slf4j.MDC;
import org.springframework.context.annotation.*;
import org.springframework.core.env.Environment;
import org.springframework.security.authentication.UsernamePasswordAuthenticationToken;
import org.springframework.security.config.annotation.web.builders.HttpSecurity;
import org.springframework.security.config.http.SessionCreationPolicy;
import org.springframework.security.core.context.SecurityContextHolder;
import org.springframework.security.web.SecurityFilterChain;
import org.springframework.security.web.authentication.UsernamePasswordAuthenticationFilter;
import org.springframework.web.filter.OncePerRequestFilter;
import java.io.IOException;
import java.security.MessageDigest;
import java.nio.charset.StandardCharsets;
import java.time.*;
import java.util.*;
import static com.airplane.technical.Values.*;

@Configuration
public class ApiSecurity {
    @Bean public org.springframework.security.core.userdetails.UserDetailsService delegatedIdentityOnly() {
        return name -> { throw new org.springframework.security.core.userdetails.UsernameNotFoundException("Identity is validated by the identity service"); };
    }
    @Bean public Clock businessClock(Environment env) {
        String fixed=env.getProperty("cabin.clock.fixed","");
        return fixed.isBlank()?Clock.system(ZoneId.of("Asia/Shanghai")):
            Clock.fixed(OffsetDateTime.parse(fixed).toInstant(),ZoneId.of("Asia/Shanghai"));
    }

    @Bean public SecurityFilterChain cabinSecurity(HttpSecurity http,Remote remote,Environment env) throws Exception {
        http.csrf(c->c.disable()).formLogin(c->c.disable()).httpBasic(c->c.disable())
            .sessionManagement(c->c.sessionCreationPolicy(SessionCreationPolicy.STATELESS))
            .authorizeHttpRequests(c->c.requestMatchers("/actuator/health/**","/error").permitAll().anyRequest().authenticated())
            .addFilterBefore(new OncePerRequestFilter() {
                @Override protected boolean shouldNotFilter(HttpServletRequest request) {
                    return !request.getRequestURI().startsWith("/api/v1/") && !request.getRequestURI().startsWith("/internal/v1/");
                }
                @Override protected void doFilterInternal(HttpServletRequest req,HttpServletResponse res,FilterChain chain)
                    throws ServletException,IOException {
                    String trace=Optional.ofNullable(req.getHeader("X-Trace-Id")).filter(s->s.matches("[A-Za-z0-9._:-]{1,100}"))
                        .orElseGet(()->UUID.randomUUID().toString());
                    res.setHeader("X-Trace-Id",trace);
                    MDC.put("traceId",trace);
                    Remote.beginRequest();
                    try {
                        String auth=req.getHeader("Authorization");
                        if(auth==null || !auth.startsWith("Bearer ") || auth.substring(7).isBlank())
                            throw new ApiError(401,"UNAUTHENTICATED","请先登录");
                        Actor actor;
                        if(req.getRequestURI().startsWith("/internal/v1/")) {
                            String name=Optional.ofNullable(req.getHeader("X-Service-Name")).orElse("");
                            if(!Set.of("identity","personnel","performance","workflow","event","gateway").contains(name))
                                throw ApiError.denied();
                            String expected=env.getProperty("cabin.tokens."+name,"");
                            if(expected.isBlank()||!MessageDigest.isEqual(expected.getBytes(StandardCharsets.UTF_8),auth.substring(7).getBytes(StandardCharsets.UTF_8)))
                                throw ApiError.denied();
                            actor=Actor.internal(name,trace);
                        } else {
                            actor=Actor.user(remote.post("identity","/internal/v1/auth/introspect",map("token",auth.substring(7)),null,trace),trace);
                        }
                        req.setAttribute("actor",actor);
                        SecurityContextHolder.getContext().setAuthentication(
                            UsernamePasswordAuthenticationToken.authenticated(actor,null,List.of()));
                        chain.doFilter(req,res);
                    } catch(ApiError e) {
                        res.setStatus(e.status); res.setContentType("application/json;charset=UTF-8");
                        res.getWriter().write(json(map("code",e.code,"message",e.getMessage(),"traceId",trace,"details",e.details)));
                    } finally {
                        MDC.remove("traceId");
                        Remote.endRequest();
                        SecurityContextHolder.clearContext();
                    }
                }
            },UsernamePasswordAuthenticationFilter.class);
        return http.build();
    }
}
