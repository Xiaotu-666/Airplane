package com.cabin.personnel.api.controller;

import com.cabin.personnel.api.dto.CorrectionDto.*;
import com.cabin.personnel.application.attendance.Corrections;
import com.cabin.personnel.infrastructure.security.Actor;
import jakarta.validation.Valid;
import org.springframework.http.HttpStatus;
import org.springframework.security.core.annotation.AuthenticationPrincipal;
import org.springframework.web.bind.annotation.*;

@RestController
@RequestMapping("/api/v1/attendance-corrections")
public class CorrectionController {
    private final Corrections service;
    public CorrectionController(Corrections service) {this.service=service;}
    @GetMapping
    public Listing list(@AuthenticationPrincipal Actor actor,@RequestParam String attendance_id) {
        return service.list(actor,attendance_id);
    }
    @GetMapping("/{id}")
    public Entry get(@AuthenticationPrincipal Actor actor,@PathVariable String id) {return service.get(actor,id);}
    @PostMapping
    @ResponseStatus(HttpStatus.CREATED)
    public Entry create(@AuthenticationPrincipal Actor actor,@Valid @RequestBody Draft input,
            @RequestHeader("Idempotency-Key") String key,@RequestAttribute String traceId) {
        return service.create(actor,input,key,traceId);
    }
    @PostMapping("/{id}/{action:submit|review}")
    public Entry change(@AuthenticationPrincipal Actor actor,@PathVariable String id,@PathVariable String action,
            @Valid @RequestBody Decision input,@RequestHeader("Idempotency-Key") String key,@RequestAttribute String traceId) {
        return service.change(actor,id,input,action.equals("review"),key,traceId);
    }
}
