package com.airplane.workflow.application;

import static com.airplane.technical.Values.*;

import com.airplane.technical.ApiError;
import com.airplane.technical.SqlStore;
import java.time.Clock;
import java.time.OffsetDateTime;
import java.util.LinkedHashSet;
import java.util.List;
import java.util.Map;
import java.util.Set;
import org.springframework.stereotype.Component;

/** Workflow-owned pointers for the result currently effective in each period and base. */
@Component
class PublicationCoverage {
    private final SqlStore store;
    private final Clock clock;

    PublicationCoverage(SqlStore store, Clock clock) {
        this.store = store;
        this.clock = clock;
    }

    void schedule(String publication, String scopeType, String scopeId, String startAt,
                  Map<String, Object> candidate, String trace) {
        if (registered(publication)) return;
        var bases = new LinkedHashSet<String>();
        if ("BASE".equals(scopeType)) {
            bases.add(scopeId);
        } else if (candidate.get("base_ids") instanceof List<?> ids) {
            ids.forEach(id -> bases.add(String.valueOf(id)));
        }
        if (bases.isEmpty()) throw ApiError.conflict("NO_BASES", "公示结果没有可生效的基地");
        long sequence = store.db.queryForObject("SELECT COALESCE(MAX(sequence_no),0)+1 FROM publication_effect", Long.class);
        long start = OffsetDateTime.parse(startAt).toInstant().toEpochMilli();
        store.db.update("INSERT INTO publication_effect(publication_id,start_ms,sequence_no,trace_id) VALUES(?,?,?,?)",
                publication, start, sequence, trace);
        for (String base : bases) {
            store.db.update("INSERT INTO publication_base(publication_id,base_id) VALUES(?,?)", publication, base);
        }
    }

    boolean registered(String publication) {
        return store.optional("SELECT publication_id FROM publication_effect WHERE publication_id=?", publication) != null;
    }

    List<Map<String, Object>> due() {
        return store.rows("""
                SELECT p.*,e.start_ms,e.sequence_no,e.trace_id FROM publication_effect e
                JOIN publications p ON p.publication_id=e.publication_id
                WHERE e.activated=FALSE AND e.start_ms<=?
                ORDER BY e.start_ms,e.sequence_no
                """, clock.millis());
    }

    /** Called with the workflow write lock. Earlier, backdated releases cannot replace a later effective one. */
    Set<String> activate(Map<String, Object> publication) {
        String id = text(publication, "publication_id");
        String period = text(publication, "period_id");
        long start = ((Number) publication.get("start_ms")).longValue();
        long sequence = ((Number) publication.get("sequence_no")).longValue();
        var displaced = new LinkedHashSet<String>();
        for (String base : store.db.queryForList("SELECT base_id FROM publication_base WHERE publication_id=? ORDER BY base_id",
                String.class, id)) {
            var current = store.optional("""
                    SELECT o.publication_id,e.start_ms,e.sequence_no FROM official_publication o
                    JOIN publication_effect e ON e.publication_id=o.publication_id WHERE o.period_id=? AND o.base_id=?
                    """, period, base);
            if (current == null) {
                store.db.update("INSERT INTO official_publication(period_id,base_id,publication_id) VALUES(?,?,?)",
                        period, base, id);
            } else {
                long oldStart = ((Number) current.get("start_ms")).longValue();
                long oldSequence = ((Number) current.get("sequence_no")).longValue();
                if (start > oldStart || start == oldStart && sequence > oldSequence) {
                    store.db.update("UPDATE official_publication SET publication_id=? WHERE period_id=? AND base_id=?",
                            id, period, base);
                    displaced.add(text(current, "publication_id"));
                }
            }
        }
        store.db.update("UPDATE publication_effect SET activated=TRUE WHERE publication_id=?", id);
        return displaced;
    }

    boolean coversAny(String publication) {
        return store.optional("SELECT publication_id FROM official_publication WHERE publication_id=?", publication) != null;
    }

    Map<String, Object> current(String period, String base) {
        return store.optional("""
                SELECT p.* FROM official_publication o JOIN publications p ON p.publication_id=o.publication_id
                WHERE o.period_id=? AND o.base_id=?
                """, period, base);
    }

    boolean isCurrent(Map<String, Object> publication, String base) {
        String id = text(publication, "publication_id");
        var current = current(text(publication, "period_id"), base);
        return current == null ? !registered(id) : id.equals(text(current, "publication_id"));
    }
}
