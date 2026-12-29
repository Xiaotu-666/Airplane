package com.airplane.workflow.api;

import com.airplane.technical.Actor;
import com.airplane.technical.SqlStore;
import com.airplane.workflow.application.AuditFederation;
import java.util.Map;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RequestAttribute;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.RestController;

/** Read-only workflow audit projection: review, publication and appeal actions in this database. */
@RestController
@RequestMapping("/api/v1")
public class WorkflowAuditController {
    private final SqlStore store;
    private final AuditFederation federation;

    public WorkflowAuditController(SqlStore store,AuditFederation federation) {
        this.store = store;
        this.federation = federation;
    }

    @GetMapping("/audits")
    public Map<String, Object> audits(@RequestAttribute Actor actor,
                                      @RequestParam(name = "object_type", defaultValue = "") String kind,
                                      @RequestParam(name = "object_id", defaultValue = "") String object,
                                      @RequestParam(name = "traceId", defaultValue = "") String trace,
                                      @RequestParam(defaultValue = "1") int page,
                                      @RequestParam(name = "page_size", defaultValue = "20") int size) {
        if ("AUDITOR".equals(actor.role()) && "ALL".equals(actor.scopeType()) && !trace.isBlank()) {
            return federation.trace(actor,kind,object,trace,page,size);
        }
        return store.audits(actor, kind, object, trace, page, size);
    }
}
