package com.cabin.personnel.api.controller;

import com.cabin.personnel.api.dto.CorrectionDto.*;
import com.cabin.personnel.application.attendance.Corrections;
import com.cabin.personnel.infrastructure.security.Actor;
import jakarta.validation.Valid;
import java.util.List;
import java.util.Map;
import org.springframework.http.HttpStatus;
import org.springframework.security.core.annotation.AuthenticationPrincipal;
import org.springframework.web.bind.annotation.*;

@RestController
public class CorrectionController {
    private static final String PUBLIC="/api/v1/attendance-corrections";
    private final Corrections service;
    public CorrectionController(Corrections service) {this.service=service;}
    @GetMapping(PUBLIC)
    public Listing list(@AuthenticationPrincipal Actor actor,@RequestParam String attendance_id) {
        return service.list(actor,attendance_id);
    }
    @GetMapping(PUBLIC+"/{id}")
    public Entry get(@AuthenticationPrincipal Actor actor,@PathVariable String id) {return service.get(actor,id);}
    @PostMapping(PUBLIC)
    @ResponseStatus(HttpStatus.CREATED)
    public Entry create(@AuthenticationPrincipal Actor actor,@Valid @RequestBody Draft input,
            @RequestHeader("Idempotency-Key") String key,@RequestAttribute String traceId) {
        return service.create(actor,input,key,traceId);
    }
    @PostMapping(PUBLIC+"/{id}/{action:submit|review}")
    public Entry change(@AuthenticationPrincipal Actor actor,@PathVariable String id,@PathVariable String action,
            @Valid @RequestBody Decision input,@RequestHeader("Idempotency-Key") String key,@RequestAttribute String traceId) {
        return service.change(actor,id,input,action.equals("review"),key,traceId);
    }

    @GetMapping("/internal/v1/attendance-corrections")
    public Map<String,List<Approved>> approved(@RequestParam String appeal_id) {
        return Map.of("items",service.approvedForAppeal(appeal_id));
    }
}
