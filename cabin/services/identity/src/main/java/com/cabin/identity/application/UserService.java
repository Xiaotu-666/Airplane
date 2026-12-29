package com.cabin.identity.application;

import com.cabin.identity.domain.IdentityActor;
import com.cabin.identity.domain.IdentityException;
import com.cabin.identity.domain.RoleCatalog;
import java.nio.charset.StandardCharsets;
import java.time.Clock;
import java.time.Instant;
import java.util.ArrayList;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Locale;
import java.util.Map;
import java.util.Objects;
import java.util.TreeMap;
import java.util.UUID;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.stereotype.Service;
import org.springframework.transaction.support.TransactionTemplate;
import tools.jackson.core.type.TypeReference;
import tools.jackson.databind.ObjectMapper;

/** Account administration. Only SYSTEM_ADMIN writes; AUDITOR may read. Business roles never manage accounts. */
@Service
public class UserService {
    private static final String USERNAME_PATTERN = "[A-Za-z0-9_.-]{3,100}";
    private static final String ID_PATTERN = "[A-Za-z0-9._-]{1,100}";

    private final JdbcTemplate db;
    private final TransactionTemplate tx;
    private final PasswordEncoder encoder;
    private final IdentityAuditService audit;
    private final ObjectMapper json;
    private final Clock clock;

    public UserService(JdbcTemplate db, TransactionTemplate tx, PasswordEncoder encoder,
                       IdentityAuditService audit, ObjectMapper json, Clock clock) {
        this.db = db;
        this.tx = tx;
        this.encoder = encoder;
        this.audit = audit;
        this.json = json;
        this.clock = clock;
    }

    public Map<String, Object> list(IdentityActor actor, Map<String, String> params) {
        requireReader(actor);
        int page = IdentityAuditService.intParam(params.get("page"), 1, "page");
        int size = IdentityAuditService.intParam(params.get("page_size"), 20, "page_size");
        if (page < 1 || size < 1 || size > 100) {
            throw IdentityException.invalid("INVALID_PAGE", "page>=1，page_size为1至100", "page");
        }
        StringBuilder where = new StringBuilder(" WHERE 1=1");
        List<Object> args = new ArrayList<>();
        String q = params.get("q");
        if (q != null && !q.isBlank()) {
            String like = "%" + q.strip().toLowerCase(Locale.ROOT) + "%";
            where.append(" AND (LOWER(username) LIKE ? OR LOWER(user_id) LIKE ? OR LOWER(COALESCE(employee_id,'')) LIKE ?)");
            args.add(like);
            args.add(like);
            args.add(like);
        }
        String role = params.get("role_code");
        if (role != null && !role.isBlank()) {
            if (!RoleCatalog.exists(role)) {
                throw IdentityException.invalid("INVALID_ROLE", "未知角色", "role_code");
            }
            where.append(" AND role_code=?");
            args.add(role);
        }
        String status = params.get("status");
        if (status != null && !status.isBlank()) {
            if (!List.of("ACTIVE", "INACTIVE").contains(status)) {
                throw IdentityException.invalid("INVALID_STATUS", "未知账号状态", "status");
            }
            where.append(" AND status=?");
            args.add(status);
        }
        String scope = params.get("scope_type");
        if (scope != null && !scope.isBlank()) {
            if (!List.of("ALL", "TEAM", "SELF").contains(scope)) {
                throw IdentityException.invalid("INVALID_SCOPE", "未知范围类型", "scope_type");
            }
            where.append(" AND scope_type=?");
            args.add(scope);
        }
        Long total = db.queryForObject("SELECT COUNT(*) FROM users" + where, Long.class, args.toArray());
        List<Object> pageArgs = new ArrayList<>(args);
        pageArgs.add(size);
        pageArgs.add((long) (page - 1) * size);
        List<Map<String, Object>> items = db.query("SELECT * FROM users" + where
                        + " ORDER BY user_id LIMIT ? OFFSET ?", AuthService.USER_ROW, pageArgs.toArray())
                .stream().map(this::publicUser).toList();
        Map<String, Object> result = new LinkedHashMap<>();
        result.put("items", items);
        result.put("page", page);
        result.put("page_size", size);
        result.put("total", total == null ? 0 : total);
        return result;
    }

    public Map<String, Object> get(IdentityActor actor, String userId) {
        if (!actor.hasRole("SYSTEM_ADMIN", "AUDITOR") && !actor.userId().equals(userId)) {
            throw IdentityException.forbidden("只能查看本人账号");
        }
        return publicUser(find(userId));
    }

    public Map<String, Object> create(IdentityActor actor, String key, Map<String, Object> body, String trace) {
        requireAdmin(actor);
        requireKey(key);
        String payloadHash = payloadHash(body);
        return tx.execute(txStatus -> {
            Map<String, Object> replay = replay(actor.userId(), "USER_CREATE", key, payloadHash);
            if (replay != null) return replay;
            String userId = optionalString(body, "user_id");
            if (userId == null || userId.isBlank()) {
                userId = "U-" + UUID.randomUUID().toString().replace("-", "").substring(0, 16).toUpperCase(Locale.ROOT);
            }
            userId = userId.strip();
            if (!userId.matches(ID_PATTERN)) {
                throw IdentityException.invalid("INVALID_USER_ID", "账号编号格式非法", "user_id");
            }
            String username = requiredUsername(body);
            String role = requiredRole(body);
            String scopeType = requiredScopeType(body);
            String employeeId = optionalEmployee(body);
            String scopeId = requiredScopeId(body, scopeType, employeeId, role);
            String status = optionalStatus(body, "ACTIVE");
            String password = password(body.get("initial_password"), "initial_password", true);
            RoleCatalog.requireValidScope(role, scopeType, scopeId, employeeId);
            if (!db.queryForList("SELECT 1 FROM users WHERE user_id=?", Integer.class, userId).isEmpty()) {
                throw IdentityException.conflict("USER_EXISTS", "账号编号已存在");
            }
            if (!db.queryForList("SELECT 1 FROM users WHERE username=?", Integer.class, username).isEmpty()) {
                throw IdentityException.conflict("USERNAME_EXISTS", "登录名已存在");
            }
            String now = Instant.now(clock).toString();
            db.update("""
                    INSERT INTO users(user_id,username,employee_id,role_code,scope_type,scope_id,status,version,
                        password_hash,created_at,updated_at) VALUES(?,?,?,?,?,?,?,?,?,?,?)
                    """, userId, username, employeeId, role, scopeType, scopeId, status, 1,
                    encoder.encode(password), now, now);
            audit.record(actor.userId(), actor.roleCode(), "USER", userId, "USER_CREATE", null, 1, "SUCCESS",
                    trace, "创建账号 " + username + "，角色 " + role + "，范围 " + scopeType + ":" + scopeId);
            Map<String, Object> response = publicUser(find(userId));
            remember(actor.userId(), "USER_CREATE", key, payloadHash, response);
            return response;
        });
    }

    public Map<String, Object> update(IdentityActor actor, String key, String userId, Map<String, Object> body,
                                      String trace) {
        requireAdmin(actor);
        requireKey(key);
        String payloadHash = payloadHash(body);
        return tx.execute(txStatus -> {
            Map<String, Object> replay = replay(actor.userId(), "USER_UPDATE:" + userId, key, payloadHash);
            if (replay != null) return replay;
            Map<String, Object> current = find(userId);
            int actual = ((Number) current.get("version")).intValue();
            int expected = requiredExpectedVersion(body);
            if (expected != actual) {
                throw IdentityException.conflict("VERSION_CONFLICT", "账号已被其他操作修改，请刷新后重试");
            }
            String username = body.containsKey("username") ? requiredUsername(body)
                    : (String) current.get("username");
            String role = body.containsKey("role_code") ? requiredRole(body) : (String) current.get("role_code");
            String scopeType = body.containsKey("scope_type") ? requiredScopeType(body)
                    : (String) current.get("scope_type");
            String employeeId = body.containsKey("employee_id") ? optionalEmployee(body)
                    : (String) current.get("employee_id");
            String scopeId;
            if (body.containsKey("scope_id")) {
                scopeId = requiredScopeId(body, scopeType, employeeId, role);
            } else {
                scopeId = (String) current.get("scope_id");
                if ("SELF".equals(scopeType) && (employeeId == null || !employeeId.equals(scopeId))) {
                    throw IdentityException.invalid("INVALID_SCOPE", "员工账号的范围编号必须等于本人员工编号", "scope_id");
                }
                if (("TEAM".equals(scopeType) && !RoleCatalog.validTeam(scopeId))
                        || ("ALL".equals(scopeType) && !"CO-SIM".equals(scopeId))) {
                    throw IdentityException.invalid("INVALID_SCOPE", "请同时提供与新范围匹配的 scope_id", "scope_id");
                }
            }
            String status = optionalStatus(body, (String) current.get("status"));
            RoleCatalog.requireValidScope(role, scopeType, scopeId, employeeId);
            boolean changed = !Objects.equals(username, current.get("username"))
                    || !Objects.equals(role, current.get("role_code"))
                    || !Objects.equals(scopeType, current.get("scope_type"))
                    || !Objects.equals(scopeId, current.get("scope_id"))
                    || !Objects.equals(employeeId, current.get("employee_id"))
                    || !Objects.equals(status, current.get("status"));
            if (!changed) {
                Map<String, Object> unchanged = publicUser(current);
                remember(actor.userId(), "USER_UPDATE:" + userId, key, payloadHash, unchanged);
                return unchanged;
            }
            if (actor.userId().equals(userId)
                    && (!"ACTIVE".equals(status) || !Objects.equals(role, current.get("role_code"))
                    || !Objects.equals(scopeType, current.get("scope_type"))
                    || !Objects.equals(scopeId, current.get("scope_id")))) {
                throw IdentityException.conflict("SELF_LOCKOUT", "不能停用自己或修改自己的角色和数据范围");
            }
            boolean removingAdmin = "SYSTEM_ADMIN".equals(current.get("role_code"))
                    && "ACTIVE".equals(current.get("status"))
                    && (!"SYSTEM_ADMIN".equals(role) || !"ACTIVE".equals(status));
            if (removingAdmin) {
                Integer others = db.queryForObject("""
                        SELECT COUNT(*) FROM users WHERE role_code='SYSTEM_ADMIN' AND status='ACTIVE' AND user_id<>?
                        """, Integer.class, userId);
                if (others == null || others == 0) {
                    throw IdentityException.conflict("LAST_ADMIN", "必须至少保留一个启用中的系统管理员");
                }
            }
            if (!Objects.equals(username, current.get("username"))
                    && !db.queryForList("SELECT 1 FROM users WHERE username=? AND user_id<>?", Integer.class,
                    username, userId).isEmpty()) {
                throw IdentityException.conflict("USERNAME_EXISTS", "登录名已存在");
            }
            String now = Instant.now(clock).toString();
            db.update("""
                    UPDATE users SET username=?,employee_id=?,role_code=?,scope_type=?,scope_id=?,status=?,
                        version=version+1,updated_at=? WHERE user_id=? AND version=?
                    """, username, employeeId, role, scopeType, scopeId, status, now, userId, expected);
            // Any account or grant change invalidates all previously issued tokens for that account.
            db.update("UPDATE identity_sessions SET revoked_at_ms=? WHERE user_id=? AND revoked_at_ms IS NULL",
                    clock.millis(), userId);
            audit.record(actor.userId(), actor.roleCode(), "USER", userId, "USER_UPDATE", actual, actual + 1,
                    "SUCCESS", trace, "更新账号，状态 " + status + "，角色 " + role + "，范围 " + scopeType + ":" + scopeId);
            Map<String, Object> response = publicUser(find(userId));
            remember(actor.userId(), "USER_UPDATE:" + userId, key, payloadHash, response);
            return response;
        });
    }

    public Map<String, Object> resetPassword(IdentityActor actor, String key, String userId,
                                             Map<String, Object> body, String trace) {
        requireAdmin(actor);
        requireKey(key);
        String payloadHash = payloadHash(body);
        return tx.execute(status -> {
            Map<String, Object> replay = replay(actor.userId(), "PASSWORD_RESET:" + userId, key, payloadHash);
            if (replay != null) return replay;
            Map<String, Object> current = find(userId);
            int actual = ((Number) current.get("version")).intValue();
            int expected = requiredExpectedVersion(body);
            if (expected != actual) {
                throw IdentityException.conflict("VERSION_CONFLICT", "账号已被其他操作修改，请刷新后重试");
            }
            String password = password(body.get("new_password"), "new_password", true);
            db.update("UPDATE users SET password_hash=?,version=version+1,updated_at=? WHERE user_id=? AND version=?",
                    encoder.encode(password), Instant.now(clock).toString(), userId, expected);
            db.update("UPDATE identity_sessions SET revoked_at_ms=? WHERE user_id=? AND revoked_at_ms IS NULL",
                    clock.millis(), userId);
            audit.record(actor.userId(), actor.roleCode(), "USER", userId, "PASSWORD_RESET", actual, actual + 1,
                    "SUCCESS", trace, "重置密码并撤销该账号的现有会话");
            Map<String, Object> response = publicUser(find(userId));
            remember(actor.userId(), "PASSWORD_RESET:" + userId, key, payloadHash, response);
            return response;
        });
    }

    public List<Map<String, Object>> roles() {
        List<Map<String, Object>> items = new ArrayList<>();
        for (RoleCatalog.Role role : RoleCatalog.all()) {
            Map<String, Object> row = new LinkedHashMap<>();
            row.put("role_code", role.code());
            row.put("role_name", role.name());
            row.put("allowed_actions", role.actions());
            items.add(row);
        }
        return items;
    }

    private Map<String, Object> find(String userId) {
        return db.query("SELECT * FROM users WHERE user_id=?", AuthService.USER_ROW, userId).stream()
                .findFirst().orElseThrow(() -> new IdentityException(404, "USER_NOT_FOUND", "账号不存在"));
    }

    private Map<String, Object> publicUser(Map<String, Object> row) {
        Map<String, Object> result = new LinkedHashMap<>();
        for (String key : List.of("user_id", "username", "employee_id", "role_code", "scope_type", "scope_id",
                "status", "version")) {
            result.put(key, row.get(key));
        }
        return result;
    }

    private static void requireAdmin(IdentityActor actor) {
        if (!"SYSTEM_ADMIN".equals(actor.roleCode()) || !"ALL".equals(actor.scopeType())) {
            throw IdentityException.forbidden("仅系统管理员可以维护账号");
        }
    }

    private static void requireReader(IdentityActor actor) {
        if (!actor.hasRole("SYSTEM_ADMIN", "AUDITOR")) {
            throw IdentityException.forbidden("仅系统管理员和审计员可以查询账号");
        }
    }

    private static void requireKey(String key) {
        if (key == null || key.isBlank() || key.length() > 200 || !key.equals(key.strip())) {
            throw IdentityException.invalid("MISSING_IDEMPOTENCY_KEY", "需要合法的 Idempotency-Key 请求头",
                    "Idempotency-Key");
        }
    }

    private static String optionalString(Map<String, Object> body, String key) {
        return AuthService.text(body, key);
    }

    private static String requiredUsername(Map<String, Object> body) {
        String value = AuthService.text(body, "username");
        if (value == null || value.isBlank()) {
            throw IdentityException.invalid("REQUIRED_FIELD", "登录名不能为空", "username");
        }
        value = value.strip();
        if (!value.matches(USERNAME_PATTERN)) {
            throw IdentityException.invalid("INVALID_USERNAME", "登录名须为3至100位字母、数字或 . _ -", "username");
        }
        return value;
    }

    private static String requiredRole(Map<String, Object> body) {
        String value = AuthService.text(body, "role_code");
        if (!RoleCatalog.exists(value)) {
            throw IdentityException.invalid("INVALID_ROLE", "未知角色", "role_code");
        }
        return value;
    }

    private static String requiredScopeType(Map<String, Object> body) {
        String value = AuthService.text(body, "scope_type");
        if (!List.of("ALL", "TEAM", "SELF").contains(value)) {
            throw IdentityException.invalid("INVALID_SCOPE", "数据范围须为 ALL、TEAM 或 SELF", "scope_type");
        }
        return value;
    }

    private static String optionalEmployee(Map<String, Object> body) {
        String value = AuthService.text(body, "employee_id");
        if (value == null || value.isBlank()) return null;
        value = value.strip();
        if (!value.matches(ID_PATTERN)) {
            throw IdentityException.invalid("INVALID_FIELD", "员工编号格式非法", "employee_id");
        }
        return value;
    }

    private static String requiredScopeId(Map<String, Object> body, String scopeType, String employeeId,
                                          String role) {
        String value = AuthService.text(body, "scope_id");
        if (value == null || value.isBlank()) {
            throw IdentityException.invalid("REQUIRED_FIELD", "数据范围编号不能为空", "scope_id");
        }
        value = value.strip();
        if (value.length() > 100 || !value.matches(ID_PATTERN)) {
            throw IdentityException.invalid("INVALID_SCOPE", "数据范围编号格式非法", "scope_id");
        }
        if ("SELF".equals(scopeType) && (employeeId == null || !employeeId.equals(value))) {
            throw IdentityException.invalid("INVALID_SCOPE", "员工账号的范围编号必须等于本人员工编号", "scope_id");
        }
        return value;
    }

    private static String optionalStatus(Map<String, Object> body, String defaultValue) {
        String value = body.containsKey("status") ? AuthService.text(body, "status") : defaultValue;
        if (!List.of("ACTIVE", "INACTIVE").contains(value)) {
            throw IdentityException.invalid("INVALID_STATUS", "账号状态须为 ACTIVE 或 INACTIVE", "status");
        }
        return value;
    }

    private static String password(Object value, String field, boolean required) {
        if (value == null && !required) return null;
        if (!(value instanceof String password) || password.isEmpty()) {
            throw IdentityException.invalid("REQUIRED_FIELD", "初始凭据不能为空", field);
        }
        if (password.length() < 8) {
            throw IdentityException.invalid("WEAK_PASSWORD", "凭据至少 8 个字符", field);
        }
        if (password.getBytes(StandardCharsets.UTF_8).length > 72) {
            throw IdentityException.invalid("WEAK_PASSWORD", "凭据 UTF-8 编码不能超过 72 字节", field);
        }
        return password;
    }

    private static int requiredExpectedVersion(Map<String, Object> body) {
        Object value = body.get("expected_version");
        if (value instanceof Number number && number.intValue() == number.longValue()) {
            return number.intValue();
        }
        throw IdentityException.invalid("INVALID_NUMBER", "expected_version 须为整数", "expected_version");
    }

    private String payloadHash(Map<String, Object> body) {
        return AuthService.digest(canonicalJson(body));
    }

    private String canonicalJson(Object value) {
        return json.writeValueAsString(canonical(value));
    }

    private Object canonical(Object value) {
        if (value instanceof Map<?, ?> map) {
            Map<String, Object> sorted = new TreeMap<>();
            map.forEach((k, v) -> sorted.put(String.valueOf(k), canonical(v)));
            return sorted;
        }
        if (value instanceof List<?> list) {
            return list.stream().map(this::canonical).toList();
        }
        return value;
    }

    private Map<String, Object> replay(String actorId, String operation, String key, String payloadHash) {
        List<Map<String, Object>> found = db.query("""
                SELECT payload_hash,response_json FROM identity_idempotency
                WHERE actor_id=? AND operation=? AND idem_key=?
                """, (rs, n) -> {
            Map<String, Object> row = new LinkedHashMap<>();
            row.put("payload_hash", rs.getString("payload_hash"));
            row.put("response_json", rs.getString("response_json"));
            return row;
        }, actorId, operation, key);
        if (found.isEmpty()) return null;
        Map<String, Object> record = found.getFirst();
        if (!payloadHash.equals(record.get("payload_hash"))) {
            throw IdentityException.conflict("IDEMPOTENCY_CONFLICT", "同一幂等键的请求内容已变化");
        }
        return json.readValue((String) record.get("response_json"), new TypeReference<Map<String, Object>>() {});
    }

    private void remember(String actorId, String operation, String key, String payloadHash,
                          Map<String, Object> response) {
        db.update("""
                INSERT INTO identity_idempotency(actor_id,operation,idem_key,payload_hash,response_json,created_at)
                VALUES(?,?,?,?,?,?)
                """, actorId, operation, key, payloadHash, json.writeValueAsString(response),
                Instant.now(clock).toString());
    }
}
