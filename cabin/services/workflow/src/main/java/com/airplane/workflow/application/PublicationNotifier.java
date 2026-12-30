package com.airplane.workflow.application;

import static com.airplane.technical.Values.*;

import com.airplane.technical.ApiError;
import com.airplane.technical.SqlStore;
import java.util.List;
import java.util.Map;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.scheduling.annotation.Scheduled;
import org.springframework.stereotype.Component;

/**
 * Durable outbox for the performance service's read-only publication projection. A process failure
 * or dependency outage leaves rows pending; the next successful drain replays the same revision.
 */
@Component
public class PublicationNotifier {
    private static final Logger LOG = LoggerFactory.getLogger(PublicationNotifier.class);
    private final SqlStore store;
    private final WorkflowPerformanceClient perf;

    public PublicationNotifier(SqlStore store, WorkflowPerformanceClient perf) {
        this.store = store;
        this.perf = perf;
    }

    void enqueue(String publicationId, String versionId, String status, int revision, String trace, String now) {
        store.db.update("""
                INSERT INTO workflow_outbox(event_id,publication_id,version_id,status,revision,trace_id,created_at,
                    attempts) VALUES(?,?,?,?,?,?,?,0)
                """, id("OUT"), publicationId, versionId, status, revision, trace, now);
    }

    @Scheduled(fixedDelayString = "${cabin.outbox.poll-ms:2000}")
    public synchronized void drain() {
        List<Map<String, Object>> pending = store.rows("""
                SELECT o.*,COALESCE(e.start_ms,0) AS start_ms,COALESCE(e.sequence_no,0) AS sequence_no
                FROM workflow_outbox o LEFT JOIN publication_effect e ON e.publication_id=o.publication_id
                WHERE o.sent_at IS NULL ORDER BY o.created_at,o.event_id
                """);
        for (Map<String, Object> row : pending) {
            String eventId = text(row, "event_id");
            try {
                perf.recordPublication(text(row, "version_id"), text(row, "publication_id"), text(row, "status"),
                        integer(row, "revision"), ((Number) row.get("start_ms")).longValue(),
                        ((Number) row.get("sequence_no")).longValue(), text(row, "trace_id"));
                store.db.update("""
                        UPDATE workflow_outbox SET sent_at=?,attempts=attempts+1,last_error=NULL
                        WHERE event_id=? AND sent_at IS NULL
                        """, store.now(), eventId);
            } catch (ApiError error) {
                recordFailure(eventId, error.code + ": " + error.getMessage());
                LOG.warn("publication outbox {} pending: {} {}", eventId, error.code, error.getMessage());
            } catch (RuntimeException error) {
                recordFailure(eventId, error.getClass().getSimpleName());
                LOG.warn("publication outbox {} pending: {}", eventId, error.getClass().getSimpleName());
            }
        }
    }

    private void recordFailure(String eventId, String error) {
        String clipped = error.length() <= 500 ? error : error.substring(0, 500);
        store.db.update("""
                UPDATE workflow_outbox SET attempts=attempts+1,last_error=?
                WHERE event_id=? AND sent_at IS NULL
                """, clipped, eventId);
    }
}
