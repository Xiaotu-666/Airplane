package com.cabin.personnel.infrastructure.security;

import com.cabin.personnel.api.exception.Problem;

public record Actor(String subject_id,String role,String scope,String team_id,String employee_id) {
    public boolean canExport() { return !"AUDITOR".equals(role); }
    public boolean assignmentWriter() {
        return "TEAM".equals(scope) && ("TEAM_ASSISTANT".equals(role) || "TEAM_LEADER".equals(role));
    }
    public boolean writable() { return "SYSTEM_ADMIN".equals(role) && "ALL".equals(scope); }
    public boolean canImport() {
        return writable() || ("TEAM_ASSISTANT".equals(role) && "TEAM".equals(scope));
    }

    public void check() {
        boolean valid = switch (role == null ? "" : role) {
            case "SYSTEM_ADMIN","AUDITOR","DEPT_REVIEWER" -> "ALL".equals(scope);
            case "TEAM_LEADER","TEAM_ASSISTANT" -> "TEAM".equals(scope) && present(team_id);
            case "EMPLOYEE" -> "SELF".equals(scope) && present(employee_id);
            default -> false;
        };
        if (!valid || !present(subject_id)) throw Problem.forbidden();
    }

    private static boolean present(String s) { return s != null && !s.isBlank() && s.length()<=64; }
}
