package com.airplane.event.api;

import com.airplane.technical.*;
import com.airplane.event.application.*;
import org.springframework.http.*;
import org.springframework.web.bind.annotation.*;
import org.springframework.web.multipart.MultipartFile;
import java.io.IOException;
import java.util.Map;

@RestController
@RequestMapping("/api/v1")
public class EventController {
    private final EventService service;
    private final EventFiles files;
    private final SqlStore store;
    public EventController(EventService service,EventFiles files,SqlStore store) { this.service=service;this.files=files;this.store=store; }

    @GetMapping("/rules") public Map<String,Object> rules(@RequestAttribute Actor actor,@RequestParam(defaultValue="1") int page,@RequestParam(name="page_size",defaultValue="20") int size) {
        return service.rules(actor,page,size);
    }
    @PostMapping("/rules") @ResponseStatus(HttpStatus.CREATED)
    public Map<String,Object> rule(@RequestAttribute Actor actor,@RequestHeader("Idempotency-Key") String key,@RequestBody Map<String,Object> body) {
        return service.createRule(actor,key,body);
    }
    @GetMapping("/events") public Map<String,Object> events(@RequestAttribute Actor actor,@RequestParam Map<String,String> filters,
        @RequestParam(defaultValue="1") int page,@RequestParam(name="page_size",defaultValue="20") int size) {
        return service.list(actor,filters,page,size);
    }
    @GetMapping("/events/{event}") public Map<String,Object> event(@RequestAttribute Actor actor,@PathVariable String event) {
        return service.get(actor,event);
    }
    @PostMapping("/events") @ResponseStatus(HttpStatus.CREATED)
    public Map<String,Object> create(@RequestAttribute Actor actor,@RequestHeader("Idempotency-Key") String key,@RequestBody Map<String,Object> body) {
        return service.create(actor,key,body);
    }
    @PutMapping("/events/{event}") public Map<String,Object> edit(@RequestAttribute Actor actor,@PathVariable String event,
        @RequestHeader("Idempotency-Key") String key,@RequestBody Map<String,Object> body) {
        return service.edit(actor,key,event,body);
    }
    @PostMapping("/events/{event}/submit") public Map<String,Object> submit(@RequestAttribute Actor actor,@PathVariable String event,
        @RequestHeader("Idempotency-Key") String key,@RequestBody Map<String,Object> body) {
        return service.transition(actor,key,event,body,false);
    }
    @PostMapping("/events/{event}/review") public Map<String,Object> review(@RequestAttribute Actor actor,@PathVariable String event,
        @RequestHeader("Idempotency-Key") String key,@RequestBody Map<String,Object> body) {
        return service.transition(actor,key,event,body,true);
    }
    @GetMapping("/events/{event}/reviews") public Map<String,Object> reviews(@RequestAttribute Actor actor,@PathVariable String event) {
        return service.reviewHistory(actor,event);
    }
    @PostMapping("/events/{event}/corrections") @ResponseStatus(HttpStatus.CREATED)
    public Map<String,Object> createCorrection(@RequestAttribute Actor actor,@PathVariable String event,
        @RequestHeader("Idempotency-Key") String key,@RequestBody Map<String,Object> body) {
        return service.startCorrection(actor,key,event,body);
    }
    @GetMapping("/events/{event}/corrections") public Map<String,Object> corrections(@RequestAttribute Actor actor,@PathVariable String event) {
        return service.corrections(actor,event);
    }
    @GetMapping("/events/{event}/corrections/{revision}") public Map<String,Object> correction(@RequestAttribute Actor actor,
        @PathVariable String event,@PathVariable String revision) { return service.correction(actor,event,revision); }
    @PostMapping("/events/{event}/corrections/{revision}/submit") public Map<String,Object> submitCorrection(@RequestAttribute Actor actor,
        @PathVariable String event,@PathVariable String revision,@RequestHeader("Idempotency-Key") String key,@RequestBody Map<String,Object> body) {
        return service.correctionStep(actor,key,event,revision,body,false);
    }
    @PostMapping("/events/{event}/corrections/{revision}/review") public Map<String,Object> reviewCorrection(@RequestAttribute Actor actor,
        @PathVariable String event,@PathVariable String revision,@RequestHeader("Idempotency-Key") String key,@RequestBody Map<String,Object> body) {
        return service.correctionStep(actor,key,event,revision,body,true);
    }
    @PostMapping(path="/imports/events",consumes=MediaType.MULTIPART_FORM_DATA_VALUE)
    public ResponseEntity<Map<String,Object>> imports(@RequestAttribute Actor actor,@RequestHeader("Idempotency-Key") String key,
        @RequestParam MultipartFile file,@RequestParam String mode) throws IOException {
        var result=files.importCsv(actor,key,mode,file.getBytes());
        if("REJECTED".equals(result.get("status"))) {
            var failure=new java.util.LinkedHashMap<>(result);
            failure.put("code","IMPORT_REJECTED");
            failure.put("message","整批拒绝，请核对错误行");
            failure.put("traceId",actor.traceId());
            failure.put("details",result.get("errors"));
            return ResponseEntity.unprocessableEntity().body(failure);
        }
        return ResponseEntity.status(HttpStatus.CREATED).body(result);
    }
    @PostMapping("/exports/events") @ResponseStatus(HttpStatus.ACCEPTED)
    public Map<String,Object> export(@RequestAttribute Actor actor,@RequestHeader("Idempotency-Key") String key,@RequestBody Map<String,Object> body) {
        return files.export(actor,key,body);
    }
    @GetMapping("/export-tasks/{id}") public Map<String,Object> exportState(@RequestAttribute Actor actor,@PathVariable String id) {
        return files.exportState(actor,id);
    }
    @GetMapping("/export-tasks/{id}/download")
    public ResponseEntity<String> download(@RequestAttribute Actor actor,@PathVariable String id) {
        return ResponseEntity.ok().contentType(MediaType.parseMediaType("text/csv;charset=UTF-8"))
            .header(HttpHeaders.CONTENT_DISPOSITION,"attachment; filename=events.csv").body(files.download(actor,id));
    }
    @GetMapping("/audits") public Map<String,Object> audits(@RequestAttribute Actor actor,@RequestParam(name="object_type",defaultValue="") String kind,
        @RequestParam(name="object_id",defaultValue="") String object,@RequestParam(name="traceId",defaultValue="") String trace,
        @RequestParam(defaultValue="1") int page,@RequestParam(name="page_size",defaultValue="20") int size) {
        return store.audits(actor,kind,object,trace,page,size);
    }
}
