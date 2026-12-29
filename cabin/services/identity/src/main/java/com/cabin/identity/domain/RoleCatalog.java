package com.cabin.identity.domain;

import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;

/** Role and scope matrix from the task description. The server, not the browser, enforces it. */
public final class RoleCatalog {
    private RoleCatalog() {}

    public record Role(String code, String name, List<String> actions) {}

    private static final Map<String, Role> ROLES = new LinkedHashMap<>();
    static {
        role("SYSTEM_ADMIN", "系统管理员", "identity:user:read", "identity:user:create", "identity:user:update",
                "identity:user:reset-password", "identity:role:read", "identity:audit:read");
        role("TEAM_ASSISTANT", "队助理", "personnel:directory:read", "personnel:import", "personnel:assignment:write",
                "event:draft:write", "event:submit", "performance:calculation:team", "workflow:review:read");
        role("TEAM_LEADER", "队负责人", "personnel:directory:read", "event:review", "workflow:review:pre",
                "appeal:investigate", "audit:read");
        role("DEPT_REVIEWER", "部门审核人", "workflow:review:final", "publication:publish", "publication:finalize",
                "appeal:decide", "event:rule:manage", "event:correction:review", "performance:calculation:company",
                "audit:read");
        role("EMPLOYEE", "员工", "performance:result:self", "appeal:submit:self");
        role("AUDITOR", "审计员", "performance:result:read", "workflow:publication:read", "audit:read",
                "identity:user:read");
    }

    private static void role(String code, String name, String... actions) {
        ROLES.put(code, new Role(code, name, List.of(actions)));
    }

    public static List<Role> all() {
        return List.copyOf(ROLES.values());
    }

    public static boolean exists(String code) {
        return code != null && ROLES.containsKey(code);
    }

    public static String name(String code) {
        Role role = ROLES.get(code);
        return role == null ? code : role.name();
    }

    /** Role, scope type and scope id cannot be combined freely. */
    public static void requireValidScope(String role, String scopeType, String scopeId, String employeeId) {
        boolean valid = switch (role == null ? "" : role) {
            case "SYSTEM_ADMIN", "DEPT_REVIEWER", "AUDITOR" ->
                    "ALL".equals(scopeType) && "CO-SIM".equals(scopeId);
            case "TEAM_LEADER", "TEAM_ASSISTANT" ->
                    "TEAM".equals(scopeType) && validTeam(scopeId);
            case "EMPLOYEE" ->
                    "SELF".equals(scopeType) && employeeId != null && !employeeId.isBlank()
                            && employeeId.equals(scopeId);
            default -> false;
        };
        if (!valid) {
            throw IdentityException.invalid("INVALID_SCOPE", "角色与数据范围不匹配", "scope_type");
        }
    }

    public static boolean validTeam(String teamId) {
        return teamId != null && teamId.matches("TEAM-[A-Za-z0-9._-]{1,80}");
    }
}
