package com.cabin.personnel.api.controller;

import com.cabin.personnel.api.exception.Problem;
import java.time.Instant;
import java.time.LocalDateTime;
import java.time.OffsetDateTime;
import java.time.ZoneOffset;
import java.util.List;
import java.util.Map;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.jdbc.core.namedparam.NamedParameterJdbcTemplate;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RestController;

@RestController
class PersonnelDashboardController {
    record Audience(List<String> employee_ids) {}
    record Observation(Integer count,Instant observed_at) {}

    private final NamedParameterJdbcTemplate db;
    private final Instant fixed;

    PersonnelDashboardController(NamedParameterJdbcTemplate db,@Value("${CABIN_FIXED_CLOCK:}") String clock) {
        this.db=db;
        this.fixed=clock.isBlank()?null:OffsetDateTime.parse(clock).toInstant();
    }

    @PostMapping("/internal/v1/dashboard-indicators")
    Observation assigned(@RequestBody Audience audience) {
        if (audience.employee_ids()==null || audience.employee_ids().isEmpty()) throw Problem.invalid("统计须指定人员");
        Instant now=fixed==null?Instant.now():fixed;
        int count=db.queryForObject("""
            SELECT COUNT(DISTINCT employee_id) FROM assignments WHERE status='APPROVED'
            AND employee_id IN (:employees) AND start_at<=:now AND end_at>=:now
            """,Map.of("employees",audience.employee_ids(),"now",LocalDateTime.ofInstant(now,ZoneOffset.UTC)),Integer.class);
        return new Observation(count,now);
    }
}
