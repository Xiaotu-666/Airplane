package com.cabin.personnel.api.controller;

import com.cabin.personnel.api.dto.Snapshots.*;
import com.cabin.personnel.api.exception.Problem;
import com.cabin.personnel.application.snapshot.PersonnelSnapshots;
import com.cabin.personnel.domain.policy.AttendancePolicy;
import com.cabin.personnel.infrastructure.client.PerformanceAuthorization;
import jakarta.validation.Valid;
import java.util.Map;
import org.springframework.http.HttpStatus;
import org.springframework.web.bind.annotation.*;

@RestController
@RequestMapping("/internal/v1")
public class SnapshotController {
    private final PersonnelSnapshots snapshots;
    private final PerformanceAuthorization authorization;

    public SnapshotController(PersonnelSnapshots snapshots,PerformanceAuthorization authorization) {
        this.snapshots=snapshots;
        this.authorization=authorization;
    }

    @GetMapping("/employee-references")
    public Object references(@RequestParam(required=false) String period_id) {
        return Map.of("items",snapshots.references(period_id));
    }

    @PostMapping("/personnel-snapshots")
    @ResponseStatus(HttpStatus.CREATED)
    public Metadata create(@RequestHeader("Idempotency-Key") String key,@RequestAttribute String traceId,
                           @Valid @RequestBody Request request) {
        if (!key.matches("[!-~]{1,128}")) throw Problem.invalid("请提供有效的幂等键");
        AttendancePolicy.period(request.period_id());
        PersonnelSnapshots.base(request.scope_type(),request.scope_id());
        var allowed=authorization.allowed(request.task_id(),request.operator_id(),request.period_id(),traceId);
        return snapshots.create(request,key,allowed,traceId);
    }

    @GetMapping("/personnel-snapshots/{id}")
    public Object read(@PathVariable String id,@RequestAttribute String traceId,
                       @RequestParam(defaultValue="1") int page,@RequestParam(defaultValue="20") int page_size) {
        if (page<1 || page_size<1 || page_size>100) throw Problem.invalid("快照分页范围不正确");
        var owner=snapshots.owner(id);
        var allowed=authorization.allowed(owner.task_id(),owner.operator_id(),owner.period_id(),traceId);
        if (!allowed.equals(owner.bases())) throw Problem.forbidden();
        return snapshots.page(id,page,page_size);
    }

    @GetMapping("/input-versions")
    public Version versions(@RequestParam String period_id,@RequestParam String scope_type,@RequestParam String scope_id) {
        return snapshots.version(period_id,scope_type,scope_id);
    }
}
