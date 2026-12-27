package com.cabin.personnel.api.controller;

import com.cabin.personnel.api.exception.Problem;
import com.cabin.personnel.application.exports.PersonnelExports;
import com.cabin.personnel.application.exports.PersonnelExports.Task;
import com.cabin.personnel.infrastructure.security.Actor;
import java.util.*;
import java.util.concurrent.Semaphore;
import org.springframework.http.*;
import org.springframework.security.core.annotation.AuthenticationPrincipal;
import org.springframework.web.bind.annotation.*;

@RestController
@RequestMapping("/api/v1")
public class ExportController {
    private final PersonnelExports exports;
    private final Semaphore slots=new Semaphore(2);
    public ExportController(PersonnelExports exports) {this.exports=exports;}

    @PostMapping("/exports/{type:employees|assignments}")
    @ResponseStatus(HttpStatus.ACCEPTED)
    public Task create(@AuthenticationPrincipal Actor actor,@PathVariable String type,
                       @RequestHeader("Idempotency-Key") String key,@RequestAttribute String traceId,
                       @RequestBody Map<String,Object> body) {
        if (body.size()!=2 || !"CSV".equals(body.get("format")) || !(body.get("filters") instanceof Map<?,?> raw))
            throw Problem.invalid("请提供 CSV 格式和筛选条件");
        var filters=new TreeMap<String,String>();
        raw.forEach((name,value)->{
            if (!(value instanceof String text)) throw Problem.invalid("筛选条件必须为字符串");
            filters.put(name.toString(),text);
        });
        if (!slots.tryAcquire()) throw new Problem(503,"EXPORT_BUSY","导出繁忙，请稍后重试");
        try {return exports.create(actor,type,filters,key,traceId);}
        finally {slots.release();}
    }

    @GetMapping("/export-tasks/{id}")
    public Task status(@AuthenticationPrincipal Actor actor,@PathVariable String id) {
        return exports.status(actor,id);
    }

    @GetMapping("/export-tasks/{id}/download")
    public ResponseEntity<byte[]> download(@AuthenticationPrincipal Actor actor,@PathVariable String id,
                                           @RequestAttribute String traceId) {
        var file=exports.download(actor,id,traceId);
        return ResponseEntity.ok().cacheControl(CacheControl.noStore())
            .contentType(MediaType.parseMediaType("text/csv;charset=UTF-8"))
            .header(HttpHeaders.CONTENT_DISPOSITION,ContentDisposition.attachment().filename(file.filename()).build().toString())
            .body(file.bytes());
    }
}
