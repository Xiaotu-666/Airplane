package com.cabin.personnel.api.controller;

import com.cabin.personnel.api.dto.AssignmentDto.*;
import com.cabin.personnel.application.assignment.*;
import com.cabin.personnel.infrastructure.security.Actor;
import jakarta.validation.Valid;
import jakarta.validation.constraints.Pattern;
import org.springframework.http.HttpStatus;
import org.springframework.security.core.annotation.AuthenticationPrincipal;
import org.springframework.web.bind.annotation.*;
import java.time.LocalDate;
import java.util.*;
import static com.cabin.personnel.api.dto.Directory.ID;
import static com.cabin.personnel.api.dto.AssignmentDto.STATES;

@RestController
@RequestMapping("/api/v1/assignments")
public class AssignmentController {
    private final AssignmentQuery query;
    private final AssignmentCommands commands;
    public AssignmentController(AssignmentQuery query,AssignmentCommands commands) {
        this.query=query;this.commands=commands;
    }
    @GetMapping
    public Listing list(@AuthenticationPrincipal Actor actor,
        @RequestParam(required=false) @Pattern(regexp=ID) String employee_id,
        @RequestParam(required=false) @Pattern(regexp=ID) String destination_base_id,
        @RequestParam(required=false) @Pattern(regexp=STATES) String status,
        @RequestParam(required=false) LocalDate start_on,@RequestParam(required=false) LocalDate end_on,
        @RequestParam(defaultValue="1") int page,@RequestParam(defaultValue="20") int page_size) {
        return query.list(actor,employee_id,destination_base_id,status,start_on,end_on,page,page_size,false);
    }

    @GetMapping("/timeline")
    public Listing timeline(@AuthenticationPrincipal Actor actor,@RequestParam @Pattern(regexp=ID) String employee_id,
        @RequestParam(defaultValue="1") int page,@RequestParam(defaultValue="20") int page_size) {
        return query.list(actor,employee_id,null,null,null,null,page,page_size,true);
    }

    @GetMapping("/conflicts")
    public Object conflicts(@AuthenticationPrincipal Actor actor,@RequestParam @Pattern(regexp=ID) String employee_id,
                            @RequestParam String start_at,@RequestParam String end_at) {
        return Map.of("items",query.conflicts(actor,employee_id,start_at,end_at));
    }

    @GetMapping("/{id}/reviews")
    public Object reviews(@AuthenticationPrincipal Actor actor,@PathVariable @Pattern(regexp=ID) String id) {
        return Map.of("items",query.history(actor,id));
    }

    @PostMapping
    @ResponseStatus(HttpStatus.CREATED)
    public Entry create(@AuthenticationPrincipal Actor actor,@RequestHeader("Idempotency-Key") String key,
                        @RequestAttribute String traceId,@Valid @RequestBody Create input) {
        return commands.create(actor,key,traceId,input);
    }

    @PostMapping("/{id}/{operation:submit|cancel}")
    public Entry change(@AuthenticationPrincipal Actor actor,@RequestHeader("Idempotency-Key") String key,
                        @RequestAttribute String traceId,@PathVariable @Pattern(regexp=ID) String id,
                        @PathVariable String operation,@Valid @RequestBody Command input) {
        return commands.transition(actor,key,traceId,id,operation.toUpperCase(Locale.ROOT),input);
    }

    @PostMapping("/{id}/review")
    public ResourceState review(@AuthenticationPrincipal Actor actor,@RequestHeader("Idempotency-Key") String key,
                        @RequestAttribute String traceId,@PathVariable @Pattern(regexp=ID) String id,
                        @Valid @RequestBody Decision input) {
        var e=commands.transition(actor,key,traceId,id,input.decision(),
            new Command(input.expected_version(),input.comment()));
        return new ResourceState(id,e.status(),e.version());
    }
}
