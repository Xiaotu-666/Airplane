package com.cabin.identity.api;

import com.cabin.identity.application.AuthService;
import com.cabin.identity.application.IdentityAuditService;
import com.cabin.identity.application.UserService;
import com.cabin.identity.domain.IdentityActor;
import com.cabin.identity.domain.IdentityException;
import jakarta.servlet.http.HttpServletRequest;
import java.util.ArrayList;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.PutMapping;
import org.springframework.web.bind.annotation.RequestAttribute;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestHeader;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.ResponseStatus;
import org.springframework.web.bind.annotation.RestController;

@RestController
@RequestMapping("/api/v1")
public class IdentityController {
    private final AuthService auth;
    private final UserService users;
    private final IdentityAuditService audits;

    public IdentityController(AuthService auth, UserService users, IdentityAuditService audits) {
        this.auth = auth;
        this.users = users;
        this.audits = audits;
    }

    @PostMapping("/auth/login")
    public Map<String, Object> login(@RequestBody Map<String, Object> body, HttpServletRequest request) {
        return auth.login(body, trace(request));
    }

    @GetMapping("/auth/me")
    public Map<String, Object> me(@RequestAttribute("identityActor") IdentityActor actor) {
        return auth.me(actor);
    }

    @PostMapping("/auth/logout")
    @ResponseStatus(HttpStatus.NO_CONTENT)
    public void logout(@RequestHeader(value = "Authorization", required = false) String authorization,
                       @RequestHeader(value = "Idempotency-Key", required = false) String key,
                       HttpServletRequest request) {
        if (key == null || key.isBlank() || key.length() > 200) {
            throw IdentityException.invalid("MISSING_IDEMPOTENCY_KEY", "需要合法的 Idempotency-Key 请求头",
                    "Idempotency-Key");
        }
        auth.logout(authorization, trace(request));
    }

    @GetMapping("/users")
    public Map<String, Object> list(@RequestAttribute("identityActor") IdentityActor actor,
                                    @RequestParam Map<String, String> params) {
        return users.list(actor, params);
    }

    @GetMapping("/users/{userId}")
    public Map<String, Object> get(@RequestAttribute("identityActor") IdentityActor actor,
                                   @PathVariable String userId) {
        return users.get(actor, userId);
    }

    @PostMapping("/users")
    @ResponseStatus(HttpStatus.CREATED)
    public Map<String, Object> create(@RequestAttribute("identityActor") IdentityActor actor,
                                      @RequestHeader(value = "Idempotency-Key", required = false) String key,
                                      @RequestBody Map<String, Object> body, HttpServletRequest request) {
        return users.create(actor, key, body, trace(request));
    }

    @PutMapping("/users/{userId}")
    public Map<String, Object> update(@RequestAttribute("identityActor") IdentityActor actor,
                                      @PathVariable String userId,
                                      @RequestHeader(value = "Idempotency-Key", required = false) String key,
                                      @RequestBody Map<String, Object> body, HttpServletRequest request) {
        return users.update(actor, key, userId, body, trace(request));
    }

    @PostMapping("/users/{userId}/reset-password")
    public Map<String, Object> resetPassword(@RequestAttribute("identityActor") IdentityActor actor,
                                             @PathVariable String userId,
                                             @RequestHeader(value = "Idempotency-Key", required = false) String key,
                                             @RequestBody Map<String, Object> body, HttpServletRequest request) {
        return users.resetPassword(actor, key, userId, body, trace(request));
    }

    @GetMapping("/roles")
    public Map<String, Object> roles(@RequestAttribute("identityActor") IdentityActor actor,
                                     @RequestParam Map<String, String> params) {
        int page = IdentityAuditService.intParam(params.get("page"), 1, "page");
        int size = IdentityAuditService.intParam(params.get("page_size"), 20, "page_size");
        if (page < 1 || size < 1 || size > 100) {
            throw IdentityException.invalid("INVALID_PAGE", "page>=1，page_size为1至100", "page");
        }
        List<Map<String, Object>> all = users.roles();
        int from = (int) Math.min((long) (page - 1) * size, all.size());
        int to = Math.min(from + size, all.size());
        Map<String, Object> result = new LinkedHashMap<>();
        result.put("items", new ArrayList<>(all.subList(from, to)));
        result.put("page", page);
        result.put("page_size", size);
        result.put("total", all.size());
        return result;
    }

    @GetMapping("/identity-audits")
    public Map<String, Object> identityAudits(@RequestAttribute("identityActor") IdentityActor actor,
                                              @RequestParam Map<String, String> params) {
        return audits.list(actor, params);
    }

    private static String trace(HttpServletRequest request) {
        Object value = request.getAttribute("traceId");
        return value == null ? "" : value.toString();
    }
}
