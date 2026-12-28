package com.cabin.personnel.api.controller;

import com.cabin.personnel.api.dto.Directory.*;
import com.cabin.personnel.application.employee.*;
import com.cabin.personnel.infrastructure.security.Actor;
import com.cabin.personnel.api.exception.Problem;
import jakarta.validation.Valid;
import jakarta.validation.constraints.*;
import org.springframework.data.domain.*;
import org.springframework.http.HttpStatus;
import org.springframework.security.core.annotation.AuthenticationPrincipal;
import org.springframework.web.bind.annotation.*;
import static com.cabin.personnel.api.dto.Directory.*;

@RestController
@RequestMapping("/api/v1")
public class DirectoryController {
    private final DirectoryQuery query;
    private final DirectoryCommands commands;

    public DirectoryController(DirectoryQuery query,DirectoryCommands commands) {
        this.query=query;
        this.commands=commands;
    }

    private PageRequest pagination(int page,int size) {
        if (page<1 || size<1 || size>100 || (page-1L)*size>Integer.MAX_VALUE)
            throw Problem.invalid("页码或每页数量不符合要求");
        return PageRequest.of(page-1,size);
    }

    @GetMapping("/organizations")
    public Results<Org> organizations(@AuthenticationPrincipal Actor actor,
            @RequestParam(defaultValue="1") int page,@RequestParam(defaultValue="20") int page_size) {
        return query.organizations(actor,pagination(page,page_size).withSort(Sort.by("orgId")));
    }

    @GetMapping("/employees")
    public Results<Staff> employees(@AuthenticationPrincipal Actor actor,
            @RequestParam(required=false) @Pattern(regexp=ID) String base_id,
            @RequestParam(required=false) @Pattern(regexp=ID) String team_id,
            @RequestParam(required=false) @Pattern(regexp=QUALIFICATION) String qualification,
            @RequestParam(required=false) @Pattern(regexp=STATUS) String status,
            @RequestParam(required=false) @Pattern(regexp=ID) String employee_id,
            @RequestParam(defaultValue="1") int page,@RequestParam(defaultValue="20") int page_size) {
        return query.employees(actor,base_id,team_id,qualification,status,employee_id,pagination(page,page_size));
    }

    @PostMapping("/organizations")
    @ResponseStatus(HttpStatus.CREATED)
    public Org createOrg(@AuthenticationPrincipal Actor actor,@RequestHeader("Idempotency-Key") String key,
                         @RequestAttribute String traceId,@Valid @RequestBody Org org) {
        return commands.create(actor,key,traceId,org);
    }

    @PostMapping("/employees")
    @ResponseStatus(HttpStatus.CREATED)
    public Staff create(@AuthenticationPrincipal Actor actor,@RequestHeader("Idempotency-Key") String key,
                        @RequestAttribute String traceId,@Valid @RequestBody Edit edit) {
        return commands.save(actor,key,traceId,null,edit);
    }

    @PutMapping("/employees/{id}")
    public Staff update(@AuthenticationPrincipal Actor actor,@RequestHeader("Idempotency-Key") String key,
                        @RequestAttribute String traceId,@PathVariable String id,@Valid @RequestBody Edit edit) {
        return commands.save(actor,key,traceId,id,edit);
    }
}
