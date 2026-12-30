package com.airplane.workflow.application;

import static com.airplane.technical.Values.*;

import com.airplane.technical.Actor;
import com.airplane.technical.ApiError;
import com.airplane.technical.Remote;
import com.airplane.technical.SqlStore;
import java.time.Duration;
import java.util.ArrayList;
import java.util.List;
import java.util.Map;
import org.springframework.scheduling.annotation.Scheduled;
import org.springframework.stereotype.Service;

@Service
public class PublicationGuards {
    private static final String GUARDS = "/internal/v1/source-guards";
    private final SqlStore store;
    private final WorkflowPerformanceClient performance;
    private final Remote remote;

    PublicationGuards(SqlStore store, WorkflowPerformanceClient performance, Remote remote) {
        this.store = store;
        this.performance = performance;
        this.remote = remote;
    }

    public Map<String, Object> command(Actor actor, String id) {
        actor.requireService("event", "personnel");
        return store.one("SELECT command_id,status FROM publication_guard_command WHERE command_id=?", id);
    }

    List<String> prepare(String version, String trace) {
        var commands = new ArrayList<String>();
        try {
            var inputs = performance.publicationInputs(version, trace);
            for (var input : inputs) {
                String command = id("PG");
                store.db.update("INSERT INTO publication_guard_command(command_id,status,deadline_ms,trace_id) VALUES(?,'PREPARING',?,?)",
                        command, System.currentTimeMillis() + Duration.ofMinutes(1).toMillis(), trace);
                commands.add(command);
                String period = required(input, "period_id");
                String type = required(input, "scope_type");
                String scope = required(input, "scope_id");
                var request = map("command_id", command, "period_id", period, "scope_type", type, "scope_id", scope);
                var personnel = remote.post("personnel", GUARDS,
                        with(request, "expected_source_version", required(input, "personnel_version")), command, trace);
                hold(command, "personnel_guard", personnel);
                var event = remote.post("event", GUARDS,
                        with(request, "expected_watermarks", eventWatermarks(input, period, type, scope, trace)), command, trace);
                hold(command, "event_guard", event);
            }
            return commands;
        } catch (RuntimeException error) {
            finish(commands);
            if (error instanceof ApiError api && "DEPENDENCY_CONFLICT".equals(api.code)) {
                performance.verify(version, trace);
            }
            throw error;
        }
    }

    private Map<String, Object> eventWatermarks(Map<String, Object> input, String period, String type, String scope, String trace) {
        String saved = text(input, "event_watermarks_json");
        if (!saved.isBlank()) return object(saved);
        var current = remote.get("event", "/internal/v1/input-versions?period_id=" + Remote.encode(period)
                + "&scope_type=" + Remote.encode(type) + "&scope_id=" + Remote.encode(scope), trace);
        if (!text(input, "event_version").equals(text(current, "source_version"))) {
            throw ApiError.conflict("SOURCE_STALE", "事件来源已变化，请重新核算");
        }
        return nested(current, "watermarks");
    }

    private static Map<String, Object> with(Map<String, Object> source, String field, Object value) {
        var result = new java.util.LinkedHashMap<>(source);
        result.put(field, value);
        return result;
    }

    private void hold(String command, String column, Map<String, Object> guard) {
        // The service can return a previously released guard when an old command is replayed.
        if (!"HELD".equals(text(guard, "status"))) {
            throw ApiError.conflict("SOURCE_BUSY", "来源保护已终止，请重新提交发布");
        }
        store.db.update("UPDATE publication_guard_command SET " + column + "=? WHERE command_id=?",
                identifier(guard, "guard_id"), command);
    }

    void commit(List<String> commands) {
        for (String command : commands) {
            int changed = store.db.update("""
                    UPDATE publication_guard_command SET status='COMMITTED'
                    WHERE command_id=? AND status='PREPARING' AND deadline_ms>?
                    """, command, System.currentTimeMillis());
            if (changed != 1) throw ApiError.conflict("SOURCE_BUSY", "来源保护已超时，请重试发布");
        }
    }

    void finish(List<String> commands) {
        for (String command : commands) {
            store.db.update("UPDATE publication_guard_command SET status='ABORTED' WHERE command_id=? AND status='PREPARING'", command);
            release(store.one("SELECT * FROM publication_guard_command WHERE command_id=?", command));
        }
    }

    @Scheduled(fixedDelayString = "${cabin.outbox.poll-ms:2000}")
    void recover() {
        store.db.update("UPDATE publication_guard_command SET status='ABORTED' WHERE status='PREPARING' AND deadline_ms<=?",
                System.currentTimeMillis());
        for (var row : store.rows("""
                SELECT * FROM publication_guard_command
                WHERE status<>'PREPARING' AND (personnel_guard IS NOT NULL OR event_guard IS NOT NULL)
                """)) {
            release(row);
        }
    }

    private void release(Map<String, Object> row) {
        String command = text(row, "command_id");
        for (String service : List.of("event", "personnel")) {
            String column = service + "_guard";
            String guard = text(row, column);
            if (guard.isBlank()) continue;
            try {
                remote.post(service, GUARDS + "/" + Remote.encode(guard) + "/release",
                        service.equals("personnel") ? map("command_id", command) : Map.of(),
                        "release-" + command, text(row, "trace_id"));
                store.db.update("UPDATE publication_guard_command SET " + column + "=NULL WHERE command_id=?", command);
            } catch (ApiError retryLater) {
                // A source outage leaves the terminal command available to both recovery workers.
            }
        }
    }
}
