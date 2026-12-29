package com.airplane.event.api;

import com.airplane.technical.Actor;
import com.airplane.technical.SqlStore;
import java.util.Map;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RequestAttribute;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.RestController;

@RestController
class EventAuditController {
    private final SqlStore store;

    EventAuditController(SqlStore store) {
        this.store=store;
    }

    @GetMapping("/internal/v1/audits")
    Map<String,Object> trace(@RequestAttribute Actor actor,@RequestParam String traceId,
                             @RequestParam(name="object_type",defaultValue="") String kind,
                             @RequestParam(name="object_id",defaultValue="") String id,
                             @RequestParam(defaultValue="1") int page,
                             @RequestParam(name="page_size",defaultValue="20") int size) {
        return store.serviceAudits(actor,kind,id,traceId,page,size);
    }
}
