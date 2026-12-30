package com.cabin.identity.api;

import com.cabin.identity.application.AuthService;
import com.cabin.identity.application.IdentityAuditService;
import com.cabin.identity.domain.IdentityActor;
import com.cabin.identity.domain.IdentityException;
import java.nio.charset.StandardCharsets;
import java.security.MessageDigest;
import java.util.LinkedHashMap;
import java.util.Map;
import java.util.Set;
import org.springframework.core.env.Environment;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestHeader;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.RestController;

/** Internal neighbors only. The gateway never routes /internal paths. */
@RestController
@RequestMapping("/internal/v1")
public class InternalIdentityController {
    private static final Set<String> SERVICES = Set.of("gateway", "workflow", "event", "personnel", "performance");
    private final AuthService auth;
    private final Environment env;
    private final IdentityAuditService audits;

    public InternalIdentityController(AuthService auth, Environment env, IdentityAuditService audits) {
        this.auth = auth;
        this.env = env;
        this.audits = audits;
    }

    /** Personnel exchanges a user token only after authenticating its own service identity. */
    @GetMapping("/session")
    public Map<String, Object> session(@RequestHeader(value = "Authorization", required = false) String header,
                                       @RequestHeader(value = "X-Internal-Token", required = false) String serviceToken) {
        authenticateService(serviceToken == null ? null : "Bearer " + serviceToken, "personnel");
        IdentityActor actor = auth.authenticate(AuthService.bearerToken(header));
        if (actor == null) throw IdentityException.unauthorized("请先登录或更新令牌");
        Map<String, Object> result = new LinkedHashMap<>();
        result.put("subject_id", actor.userId());
        result.put("role", actor.roleCode());
        result.put("scope", actor.scopeType());
        result.put("team_id", "TEAM".equals(actor.scopeType()) ? actor.scopeId() : null);
        result.put("employee_id", actor.employeeId());
        return result;
    }

    /** Compatibility with the event/workflow technical-contracts and the gateway's entry check. */
    @PostMapping("/auth/introspect")
    public Map<String, Object> introspect(
            @RequestHeader(value = "Authorization", required = false) String authorization,
            @RequestHeader(value = "X-Service-Name", required = false) String serviceName,
            @RequestBody Map<String, Object> body) {
        authenticateService(authorization, serviceName);
        String token = AuthService.text(body, "token");
        return auth.introspect(token == null ? "" : token);
    }

    @GetMapping("/audits")
    public Map<String,Object> auditTrace(@RequestHeader(value="Authorization",required=false) String authorization,
                                        @RequestHeader(value="X-Service-Name",required=false) String serviceName,
                                        @RequestParam Map<String,String> params) {
        authenticateService(authorization, serviceName);
        if (!"workflow".equals(serviceName)) throw IdentityException.forbidden("仅流程服务可查询跨服务审计");
        return audits.trace(params);
    }

    private void authenticateService(String authorization, String serviceName) {
        String presented = AuthService.bearerToken(authorization);
        if (presented == null) throw IdentityException.unauthorized("需要服务凭据");
        if (serviceName == null || !SERVICES.contains(serviceName)) {
            throw IdentityException.forbidden("未登记的内部调用方");
        }
        String expected = env.getProperty("cabin.tokens." + serviceName, "");
        if (expected.isBlank() || !MessageDigest.isEqual(expected.getBytes(StandardCharsets.UTF_8),
                presented.getBytes(StandardCharsets.UTF_8))) {
            throw IdentityException.forbidden("服务凭据无效");
        }
    }
}
