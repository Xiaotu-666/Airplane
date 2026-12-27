package com.cabin.personnel.api.controller;

import com.cabin.personnel.application.attendance.PublicationGuards;
import com.cabin.personnel.application.attendance.PublicationGuards.*;
import jakarta.validation.Valid;
import jakarta.validation.constraints.NotBlank;
import org.springframework.web.bind.annotation.*;

@RestController
@RequestMapping("/internal/v1/source-guards")
public class GuardController {
    private final PublicationGuards guards;
    public GuardController(PublicationGuards guards) {this.guards=guards;}
    @PostMapping
    public Guard acquire(@Valid @RequestBody Request request,@RequestAttribute String traceId) {
        return guards.acquire(request,traceId);
    }
    @GetMapping("/{id}")
    public Guard status(@PathVariable String id) {return guards.get(id);}
    public record Release(@NotBlank String command_id) {}
    @PostMapping("/{id}/release")
    public Guard release(@PathVariable String id,@Valid @RequestBody Release request,@RequestAttribute String traceId) {
        return guards.release(id,request.command_id(),traceId);
    }
}
