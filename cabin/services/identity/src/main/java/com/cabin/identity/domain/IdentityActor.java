package com.cabin.identity.domain;

/** The authenticated account. Roles, scope and employee link always come from the identity database. */
public record IdentityActor(String userId, String username, String employeeId, String roleCode,
                            String scopeType, String scopeId, int version, String sessionId,
                            String tokenHash) {
    public boolean hasRole(String... roles) {
        for (String role : roles) {
            if (role.equals(roleCode)) return true;
        }
        return false;
    }
}
