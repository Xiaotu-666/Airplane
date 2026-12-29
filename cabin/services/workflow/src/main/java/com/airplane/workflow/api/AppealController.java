package com.airplane.workflow.api;
import com.airplane.technical.Actor;
import com.airplane.technical.SqlStore;
import com.airplane.workflow.application.AppealService;
import org.springframework.web.bind.annotation.*;
import org.springframework.http.HttpStatus;
import java.util.Map;

@RestController
public class AppealController {
    private final AppealService service;
    private final SqlStore store;
    public AppealController(AppealService service,SqlStore store) { this.service=service;this.store=store; }
    @PostMapping("/api/v1/appeals") @ResponseStatus(HttpStatus.CREATED)
    public Map<String,Object> submit(@RequestAttribute Actor actor,@RequestHeader("Idempotency-Key") String key,@RequestBody Map<String,Object> body) {
        return service.submit(actor,key,body);
    }
    @GetMapping("/api/v1/appeals") public Map<String,Object> list(@RequestAttribute Actor actor,@RequestParam(name="publication_id",defaultValue="") String pub,
        @RequestParam(defaultValue="") String status,@RequestParam(defaultValue="1") int page,@RequestParam(name="page_size",defaultValue="20") int size) {
        return service.list(actor,pub,status,page,size);
    }
    @GetMapping("/api/v1/appeals/{id}") public Map<String,Object> appeal(@RequestAttribute Actor actor,@PathVariable String id) {
        return service.get(actor,id);
    }
    @PostMapping("/api/v1/appeals/{id}/investigate") public Map<String,Object> investigate(@RequestAttribute Actor actor,@PathVariable String id,
        @RequestHeader("Idempotency-Key") String key,@RequestBody Map<String,Object> body) { return service.investigate(actor,key,id,body); }
    @PostMapping("/api/v1/appeals/{id}/decision") public Map<String,Object> decide(@RequestAttribute Actor actor,@PathVariable String id,
        @RequestHeader("Idempotency-Key") String key,@RequestBody Map<String,Object> body) { return service.decide(actor,key,id,body); }
    @GetMapping("/internal/v1/appeals/{id}/correction-context") public Map<String,Object> context(@RequestAttribute Actor actor,@PathVariable String id) {
        return service.context(actor,id);
    }
    @GetMapping("/internal/v1/appeals/{id}") public Map<String,Object> attendanceContext(@RequestAttribute Actor actor,@PathVariable String id) {
        return service.attendanceContext(actor,id);
    }
    @GetMapping("/internal/v1/publications/{id}/appeal-blockers") public Map<String,Object> blockers(@RequestAttribute Actor actor,@PathVariable String id) {
        return service.blockers(actor,id);
    }
    @GetMapping("/api/v1/appeal-audits") public Map<String,Object> audits(@RequestAttribute Actor actor,@RequestParam(name="object_id",defaultValue="") String id,
        @RequestParam(name="traceId",defaultValue="") String trace,@RequestParam(defaultValue="1") int page,@RequestParam(name="page_size",defaultValue="20") int size) {
        return store.audits(actor,"APPEAL",id,trace,page,size);
    }
}
