package com.airplane.technical;

import java.util.Arrays;
import java.util.Map;
import static com.airplane.technical.Values.*;

public record Actor(String id,String role,String scopeType,String scopeId,String employeeId,
                    String service,String traceId) {
    public static Actor user(Map<String,Object> identity,String trace) {
        if (!Boolean.TRUE.equals(identity.get("active"))) throw new ApiError(401,"UNAUTHENTICATED","会话已失效");
        String role=choice(identity,"role_code","SYSTEM_ADMIN","TEAM_ASSISTANT","TEAM_LEADER","DEPT_REVIEWER","EMPLOYEE","AUDITOR");
        String scope=choice(identity,"scope_type","ALL","TEAM","SELF");
        String scopeId=required(identity,"scope_id");
        String employee=text(identity,"employee_id");
        if (role.equals("EMPLOYEE") && (!scope.equals("SELF") || employee.isBlank() || !employee.equals(scopeId))
            || (role.equals("TEAM_ASSISTANT") || role.equals("TEAM_LEADER")) && !scope.equals("TEAM")
            || (role.equals("SYSTEM_ADMIN") || role.equals("DEPT_REVIEWER") || role.equals("AUDITOR")) && !scope.equals("ALL"))
            throw ApiError.denied();
        return new Actor(identifier(identity,"user_id"),role,scope,scopeId,employee,"",trace);
    }

    public static Actor internal(String service,String trace) {
        return new Actor(service,"SERVICE","ALL","CO-SIM","",service,trace);
    }

    public void require(String... roles) {
        if (!Arrays.asList(roles).contains(role)) throw ApiError.denied();
    }

    public void requireService(String... allowed) {
        if(service.isBlank() || !Arrays.asList(allowed).contains(service)) throw ApiError.denied();
    }

    public boolean sees(Map<String,Object> person) {
        return switch(scopeType) {
            case "ALL" -> true;
            case "TEAM" -> scopeId.equals(text(person,"team_id"));
            case "SELF" -> employeeId.equals(text(person,"employee_id"));
            default -> false;
        };
    }

    public void check(Map<String,Object> person) {
        if(!sees(person)) throw ApiError.denied();
    }
}
