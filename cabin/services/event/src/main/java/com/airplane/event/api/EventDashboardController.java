package com.airplane.event.api;

import com.airplane.technical.Actor;
import com.airplane.technical.DashboardAudience;
import java.time.Clock;
import org.springframework.jdbc.core.namedparam.NamedParameterJdbcTemplate;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestAttribute;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RestController;

@RestController
class EventDashboardController {
    private final NamedParameterJdbcTemplate db;
    private final Clock clock;

    EventDashboardController(NamedParameterJdbcTemplate db,Clock clock) {
        this.db=db;
        this.clock=clock;
    }

    @PostMapping("/internal/v1/dashboard-indicators")
    DashboardAudience.Observation pending(@RequestAttribute Actor actor,@RequestBody DashboardAudience audience) {
        actor.requireService("performance");
        int count=db.queryForObject("""
            SELECT COUNT(DISTINCT event_id) FROM event_revisions
            WHERE status='SUBMITTED' AND employee_id IN (:employees) AND period_id IN (:periods)
            """,audience.parameters(),Integer.class);
        return new DashboardAudience.Observation(count,clock.instant());
    }
}
