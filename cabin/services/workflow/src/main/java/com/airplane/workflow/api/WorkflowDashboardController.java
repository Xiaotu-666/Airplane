package com.airplane.workflow.api;

import com.airplane.technical.Actor;
import com.airplane.technical.DashboardAudience;
import java.time.Clock;
import org.springframework.jdbc.core.namedparam.NamedParameterJdbcTemplate;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestAttribute;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RestController;

@RestController
class WorkflowDashboardController {
    private final NamedParameterJdbcTemplate db;
    private final Clock clock;

    WorkflowDashboardController(NamedParameterJdbcTemplate db,Clock clock) {
        this.db=db;
        this.clock=clock;
    }

    @PostMapping("/internal/v1/dashboard-indicators")
    DashboardAudience.Observation pending(@RequestAttribute Actor actor,@RequestBody DashboardAudience audience) {
        actor.requireService("performance");
        int count=db.queryForObject("""
            SELECT COUNT(*) FROM appeals a JOIN publications p ON p.publication_id=a.publication_id
            WHERE a.active_key IS NOT NULL AND a.employee_id IN (:employees) AND p.period_id IN (:periods)
            """,audience.parameters(),Integer.class);
        return new DashboardAudience.Observation(count,clock.instant());
    }
}
