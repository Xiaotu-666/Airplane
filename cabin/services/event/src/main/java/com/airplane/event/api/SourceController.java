package com.airplane.event.api;
import com.airplane.technical.Actor;
import com.airplane.event.application.*;
import org.springframework.web.bind.annotation.*;
import org.springframework.http.HttpStatus;
import java.util.Map;

@RestController
@RequestMapping("/internal/v1")
public class SourceController {
    private final SourceService sources;
    private final EventService events;
    public SourceController(SourceService sources,EventService events) { this.sources=sources;this.events=events; }
    @PostMapping("/event-snapshots") @ResponseStatus(HttpStatus.CREATED)
    public Map<String,Object> snapshot(@RequestAttribute Actor actor,@RequestHeader("Idempotency-Key") String key,@RequestBody Map<String,Object> body) {
        return sources.snapshot(actor,key,body);
    }
    @GetMapping("/event-snapshots/{id}") public Map<String,Object> page(@RequestAttribute Actor actor,@PathVariable String id,
        @RequestParam(defaultValue="1") int page,@RequestParam(name="page_size",defaultValue="20") int size) {
        return sources.pageSnapshot(actor,id,page,size);
    }
    @GetMapping("/input-versions") public Map<String,Object> versions(@RequestAttribute Actor actor,@RequestParam("period_id") String period,
        @RequestParam("scope_type") String scope,@RequestParam("scope_id") String id) { return sources.versions(actor,period,scope,id); }
    @PostMapping("/source-guards") @ResponseStatus(HttpStatus.CREATED)
    public Map<String,Object> guard(@RequestAttribute Actor actor,@RequestHeader("Idempotency-Key") String key,@RequestBody Map<String,Object> body) {
        return sources.guard(actor,key,body);
    }
    @GetMapping("/source-guards/{id}") public Map<String,Object> guardState(@RequestAttribute Actor actor,@PathVariable String id) {
        return sources.guardState(actor,id);
    }
    @PostMapping("/source-guards/{id}/release") public Map<String,Object> release(@RequestAttribute Actor actor,@PathVariable String id,
        @RequestHeader("Idempotency-Key") String key) { return sources.release(actor,key,id); }
    @GetMapping("/event-corrections") public Map<String,Object> approvedCorrection(@RequestAttribute Actor actor,@RequestParam("appeal_id") String appeal) {
        return events.approvedCorrection(actor,appeal);
    }
}
