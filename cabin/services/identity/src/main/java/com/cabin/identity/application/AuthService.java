package com.cabin.identity.application;

import com.cabin.identity.domain.IdentityActor;
import com.cabin.identity.domain.IdentityException;
import com.cabin.identity.domain.RoleCatalog;
import java.nio.charset.StandardCharsets;
import java.security.MessageDigest;
import java.security.NoSuchAlgorithmException;
import java.security.SecureRandom;
import java.time.Clock;
import java.util.Base64;
import java.util.HexFormat;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;
import java.util.UUID;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.jdbc.core.RowMapper;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.stereotype.Service;

/**
 * Opaque, database-backed sessions. Only a SHA-256 digest of a bearer token is stored; passwords
 * are stored as BCrypt hashes. Logout and account disable revoke sessions immediately.
 */
@Service
public class AuthService {
    private static final SecureRandom RANDOM = new SecureRandom();
    public static final RowMapper<Map<String, Object>> USER_ROW = (rs, n) -> {
        Map<String, Object> row = new LinkedHashMap<>();
        row.put("user_id", rs.getString("user_id"));
        row.put("username", rs.getString("username"));
        row.put("employee_id", rs.getString("employee_id"));
        row.put("role_code", rs.getString("role_code"));
        row.put("scope_type", rs.getString("scope_type"));
        row.put("scope_id", rs.getString("scope_id"));
        row.put("status", rs.getString("status"));
        row.put("version", rs.getInt("version"));
        row.put("password_hash", rs.getString("password_hash"));
        row.put("created_at", rs.getString("created_at"));
        row.put("updated_at", rs.getString("updated_at"));
        return row;
    };

    private final JdbcTemplate db;
    private final PasswordEncoder encoder;
    private final IdentityAuditService audit;
    private final Clock clock;
    private final long ttlSeconds;

    public AuthService(JdbcTemplate db, PasswordEncoder encoder, IdentityAuditService audit, Clock clock,
                       @Value("${cabin.identity.token-ttl-seconds:28800}") long ttlSeconds) {
        if (ttlSeconds < 1 || ttlSeconds > 2_592_000L) {
            throw new IllegalArgumentException("cabin.identity.token-ttl-seconds 必须在 1 至 2592000 之间");
        }
        this.db = db;
        this.encoder = encoder;
        this.audit = audit;
        this.clock = clock;
        this.ttlSeconds = ttlSeconds;
    }

    public Map<String, Object> publicUser(Map<String, Object> row) {
        Map<String, Object> result = new LinkedHashMap<>();
        for (String key : List.of("user_id", "username", "employee_id", "role_code", "scope_type", "scope_id",
                "status", "version")) {
            result.put(key, row.get(key));
        }
        return result;
    }

    public Map<String, Object> login(Map<String, Object> body, String trace) {
        String username = AuthService.text(body, "username");
        String password = AuthService.text(body, "password");
        if (username == null || username.isBlank() || password == null || password.isBlank()) {
            throw IdentityException.invalid("REQUIRED_FIELD", "请输入用户名和密码", "username");
        }
        username = username.strip();
        if (username.length() > 100 || password.length() > 200) {
            throw IdentityException.invalid("INVALID_FIELD", "用户名或密码过长", "username");
        }
        List<Map<String, Object>> found = db.query("SELECT * FROM users WHERE username=?", USER_ROW, username);
        Map<String, Object> user = found.isEmpty() ? null : found.getFirst();
        boolean matches = user != null && encoder.matches(password, (String) user.get("password_hash"));
        if (!matches) {
            audit.record("anonymous", null, "SESSION", username, "LOGIN", null, null, "DENIED", trace,
                    "用户名或密码错误");
            throw IdentityException.unauthorized("用户名或密码错误");
        }
        if (!"ACTIVE".equals(user.get("status"))) {
            audit.record((String) user.get("user_id"), (String) user.get("role_code"), "SESSION", username,
                    "LOGIN", null, null, "DENIED", trace, "账号已停用");
            throw new IdentityException(403, "ACCOUNT_DISABLED", "账号已停用，请联系系统管理员");
        }
        long now = clock.millis();
        long expires = now + Math.multiplyExact(ttlSeconds, 1000L);
        String token = newToken();
        String sessionId = "SES-" + UUID.randomUUID();
        db.update("""
                INSERT INTO identity_sessions(session_id,token_hash,user_id,created_at_ms,expires_at_ms)
                VALUES(?,?,?,?,?)
                """, sessionId, digest(token), user.get("user_id"), now, expires);
        audit.record((String) user.get("user_id"), (String) user.get("role_code"), "SESSION", sessionId,
                "LOGIN", null, null, "SUCCESS", trace, "登录成功");
        Map<String, Object> result = new LinkedHashMap<>();
        result.put("access_token", token);
        result.put("token_type", "Bearer");
        result.put("expires_in", ttlSeconds);
        result.put("user", publicUser(user));
        return result;
    }

    private static String newToken() {
        byte[] bytes = new byte[32];
        RANDOM.nextBytes(bytes);
        return "cbn_" + Base64.getUrlEncoder().withoutPadding().encodeToString(bytes);
    }

    public IdentityActor authenticate(String token) {
        if (token == null || token.isBlank() || token.length() > 512) return null;
        String hash = digest(token);
        List<IdentityActor> found = db.query("""
                SELECT u.user_id,u.username,u.employee_id,u.role_code,u.scope_type,u.scope_id,u.version,u.status,
                       s.session_id
                FROM identity_sessions s JOIN users u ON u.user_id=s.user_id
                WHERE s.token_hash=? AND s.revoked_at_ms IS NULL AND s.expires_at_ms>?
                """, (rs, n) -> {
            if (!"ACTIVE".equals(rs.getString("status"))) return null;
            String role = rs.getString("role_code");
            String scopeType = rs.getString("scope_type");
            String scopeId = rs.getString("scope_id");
            String employeeId = rs.getString("employee_id");
            if (!RoleCatalog.exists(role)) return null;
            try {
                RoleCatalog.requireValidScope(role, scopeType, scopeId, employeeId);
            } catch (IdentityException ex) {
                return null;
            }
            return new IdentityActor(rs.getString("user_id"), rs.getString("username"), employeeId, role,
                    scopeType, scopeId, rs.getInt("version"), rs.getString("session_id"), hash);
        }, hash, clock.millis());
        return found.isEmpty() ? null : found.getFirst();
    }

    public Map<String, Object> introspect(String token) {
        IdentityActor actor = authenticate(token);
        Map<String, Object> result = new LinkedHashMap<>();
        if (actor == null) {
            result.put("active", false);
            return result;
        }
        result.put("active", true);
        result.put("user_id", actor.userId());
        result.put("username", actor.username());
        result.put("role_code", actor.roleCode());
        result.put("scope_type", actor.scopeType());
        result.put("scope_id", actor.scopeId());
        result.put("employee_id", actor.employeeId());
        return result;
    }

    /** Logout is idempotent: an absent, expired or already revoked token is simply a no-op. */
    public void logout(String bearer, String trace) {
        String token = bearerToken(bearer);
        if (token == null) throw IdentityException.unauthorized("请先登录");
        String hash = digest(token);
        List<Map<String, Object>> sessions = db.query("""
                SELECT s.session_id,s.revoked_at_ms,s.user_id,u.role_code
                FROM identity_sessions s JOIN users u ON u.user_id=s.user_id WHERE s.token_hash=?
                """, (rs, n) -> {
            Map<String, Object> row = new LinkedHashMap<>();
            row.put("session_id", rs.getString("session_id"));
            row.put("revoked_at_ms", rs.getObject("revoked_at_ms"));
            row.put("user_id", rs.getString("user_id"));
            row.put("role_code", rs.getString("role_code"));
            return row;
        }, hash);
        if (sessions.isEmpty() || sessions.getFirst().get("revoked_at_ms") != null) return;
        Map<String, Object> session = sessions.getFirst();
        db.update("UPDATE identity_sessions SET revoked_at_ms=? WHERE session_id=? AND revoked_at_ms IS NULL",
                clock.millis(), session.get("session_id"));
        audit.record((String) session.get("user_id"), (String) session.get("role_code"), "SESSION",
                (String) session.get("session_id"), "LOGOUT", null, null, "SUCCESS", trace, "退出登录");
    }

    public Map<String, Object> me(IdentityActor actor) {
        List<Map<String, Object>> found = db.query("SELECT * FROM users WHERE user_id=?", USER_ROW, actor.userId());
        if (found.isEmpty()) throw IdentityException.unauthorized("账号不存在或已失效");
        return publicUser(found.getFirst());
    }

    public static String bearerToken(String header) {
        if (header == null) return null;
        var matcher = java.util.regex.Pattern.compile("(?i)^Bearer ([^\\s]{1,512})$").matcher(header.strip());
        return matcher.matches() ? matcher.group(1) : null;
    }

    public static String text(Map<String, Object> body, String key) {
        Object value = body == null ? null : body.get(key);
        if (value == null) return null;
        if (!(value instanceof String s)) {
            throw IdentityException.invalid("INVALID_FIELD", key + "须为字符串", key);
        }
        return s;
    }

    public static String digest(String value) {
        try {
            return HexFormat.of().formatHex(MessageDigest.getInstance("SHA-256")
                    .digest(value.getBytes(StandardCharsets.UTF_8)));
        } catch (NoSuchAlgorithmException ex) {
            throw new IllegalStateException(ex);
        }
    }
}
