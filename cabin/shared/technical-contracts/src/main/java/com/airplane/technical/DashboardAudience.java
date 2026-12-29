package com.airplane.technical;

import java.time.Instant;
import java.util.List;
import java.util.Map;

public record DashboardAudience(List<String> employee_ids,List<String> period_ids) {
    public Map<String,List<String>> parameters() {
        if (employee_ids==null || employee_ids.isEmpty() || period_ids==null || period_ids.isEmpty()) {
            throw ApiError.invalid("INVALID_SCOPE","统计须指定人员和考核月");
        }
        return Map.of("employees",employee_ids,"periods",period_ids);
    }

    public record Observation(Integer count,Instant observed_at) {}
}
