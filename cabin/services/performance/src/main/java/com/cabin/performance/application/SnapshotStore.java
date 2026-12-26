package com.cabin.performance.application;

import com.cabin.performance.application.CalculationService.MonthlyRequest;
import com.cabin.performance.domain.PerformanceCalculator.Attendance;
import com.cabin.performance.domain.PerformanceCalculator.Employee;
import com.cabin.performance.domain.PerformanceCalculator.Event;
import org.springframework.dao.DuplicateKeyException;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.stereotype.Service;
import tools.jackson.databind.ObjectMapper;

import java.util.List;

import static com.cabin.performance.application.CalculationService.*;

/** Local snapshot adapter for isolated calculations. Only trusted importers may register inputs. */
@Service
public class SnapshotStore {
    public record InputSnapshot(String snapshotId, String periodId, String scopeType, String scopeId,
                                String personnelVersion, String eventVersion, List<Employee> employees,
                                List<Attendance> attendance, List<Event> events) {}

    private final JdbcTemplate jdbc;
    private final ObjectMapper json;

    public SnapshotStore(JdbcTemplate jdbc, ObjectMapper json) {
        this.jdbc = jdbc;
        this.json = json;
    }

    public void register(InputSnapshot input) {
        validateScope(input.scopeType(), input.scopeId());
        required(input.snapshotId(), 64);
        required(input.periodId(), 7);
        required(input.personnelVersion(), 128);
        required(input.eventVersion(), 128);
        if (input.employees() == null || input.employees().isEmpty() || input.attendance() == null
                || input.events() == null || input.employees().stream().anyMatch(employee -> employee == null
                || ("BASE".equals(input.scopeType()) && !input.scopeId().equals(employee.baseId())))) {
            throw invalid("INVALID_SNAPSHOT", "快照为空或人员归属与核算范围不符");
        }
        try {
            jdbc.update("""
                    INSERT INTO input_snapshot(snapshot_id,period_id,scope_type,scope_id,payload)
                    VALUES (?,?,?,?,?)
                    """, input.snapshotId(), input.periodId(), input.scopeType(), input.scopeId(),
                    json.writeValueAsString(input));
        } catch (DuplicateKeyException ex) {
            throw new CalculationException(409, "SNAPSHOT_EXISTS", "快照已存在，不能覆盖");
        }
    }

    String resolve(MonthlyRequest request) {
        String expected = request.expectedInputVersion();
        List<String> matches = jdbc.queryForList("""
                SELECT snapshot_id FROM input_snapshot
                WHERE period_id=? AND scope_type=? AND scope_id=? AND (? IS NULL OR snapshot_id=?)
                ORDER BY created_at DESC, snapshot_id DESC LIMIT 1
                """, String.class, request.periodId(), request.scopeType(), request.scopeId(), expected, expected);
        return matches.isEmpty() ? null : matches.getFirst();
    }

    InputSnapshot load(String id) {
        if (id == null) {
            throw new CalculationException(503, "DEPENDENCY_UNAVAILABLE", "未找到匹配考核月和范围的输入快照");
        }
        String payload = jdbc.queryForObject("SELECT payload FROM input_snapshot WHERE snapshot_id=?", String.class, id);
        return json.readValue(payload, InputSnapshot.class);
    }
}
