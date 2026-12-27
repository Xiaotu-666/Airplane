package com.cabin.personnel.api.controller;

import com.cabin.personnel.application.dataimport.ImportService;
import com.cabin.personnel.infrastructure.security.Actor;
import com.cabin.personnel.api.exception.Problem;
import java.io.IOException;
import java.util.*;
import org.springframework.http.*;
import org.springframework.web.multipart.MultipartFile;
import org.springframework.security.core.annotation.AuthenticationPrincipal;
import org.springframework.web.bind.annotation.*;

@RestController
public class ImportController {
    private final ImportService importer;
    public ImportController(ImportService importer) { this.importer=importer; }

    @PostMapping(path="/api/v1/imports/{resource:attendance|employees|assignments}",consumes=MediaType.MULTIPART_FORM_DATA_VALUE)
    public ResponseEntity<?> upload(@PathVariable String resource,@AuthenticationPrincipal Actor actor,@RequestAttribute String traceId,
            @RequestHeader("Idempotency-Key") String key,@RequestParam String mode,@RequestParam MultipartFile file) {
        if (!actor.canImport()) throw Problem.forbidden();
        String name=file.getOriginalFilename();
        if (name==null || name.length()>300 || name.contains("/") || name.contains("\\") ||
                !name.toLowerCase(Locale.ROOT).endsWith(".csv") || name.chars().anyMatch(Character::isISOControl))
            throw Problem.invalid("请选择 CSV 文件");
        if (!Set.of("PREVIEW","COMMIT").contains(mode) || !key.matches("[!-~]{1,128}"))
            throw Problem.invalid("请检查 mode 与 Idempotency-Key");
        byte[] bytes;
        try { bytes=file.getBytes(); }
        catch (IOException ex) { throw Problem.invalid("文件读取失败"); }
        var result=importer.run(resource,actor,traceId,key,mode,name,bytes);
        if ("REJECTED".equals(result.status())) {
            return ResponseEntity.unprocessableEntity().body(Map.of("batch_id",result.batch_id(),
                "status",result.status(),"total_rows",result.total_rows(),"code","IMPORT_REJECTED",
                "message","整批拒绝，未写入业务数据","traceId",traceId,"details",result.errors(),"errors",result.errors()));
        }
        return ResponseEntity.status(201).body(result);
    }
}
