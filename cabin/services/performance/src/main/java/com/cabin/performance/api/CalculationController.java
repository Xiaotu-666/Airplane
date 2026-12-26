package com.cabin.performance.api;

import com.cabin.performance.application.CalculationService;
import com.cabin.performance.application.CalculationService.AggregateRequest;
import com.cabin.performance.application.CalculationService.MonthlyRequest;
import com.cabin.performance.application.CalculationService.Task;
import com.cabin.performance.application.CalculationService.Version;
import jakarta.servlet.http.HttpServletRequest;
import org.springframework.http.HttpStatus;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestHeader;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.ResponseStatus;
import org.springframework.web.bind.annotation.RestController;

import java.security.Principal;
import java.util.UUID;

@RestController
@RequestMapping("/api/v1")
public class CalculationController {
    private final CalculationService service;

    public CalculationController(CalculationService service) {
        this.service = service;
    }

    @PostMapping("/calculations/monthly")
    @ResponseStatus(HttpStatus.ACCEPTED)
    public Task monthly(Principal principal, @RequestHeader("Idempotency-Key") String key,
                        @RequestBody MonthlyRequest body, HttpServletRequest request) {
        return service.submitMonthly(principal.getName(), key, traceId(request), body);
    }

    @PostMapping("/calculations/aggregate")
    @ResponseStatus(HttpStatus.ACCEPTED)
    public Task aggregate(Principal principal, @RequestHeader("Idempotency-Key") String key,
                          @RequestBody AggregateRequest body, HttpServletRequest request) {
        return service.submitAggregate(principal.getName(), key, traceId(request), body);
    }

    @GetMapping("/calculations/{taskId}")
    public Task task(Principal principal, @PathVariable String taskId) {
        return service.task(principal.getName(), taskId);
    }

    @GetMapping("/result-versions/{versionId}")
    public Version version(Principal principal, @PathVariable String versionId) {
        return service.version(principal.getName(), versionId);
    }

    static String traceId(HttpServletRequest request) {
        String trace = request.getHeader("X-Trace-Id");
        if (trace == null || trace.isBlank()) {
            trace = (String) request.getAttribute("traceId");
            if (trace == null) {
                trace = UUID.randomUUID().toString();
                request.setAttribute("traceId", trace);
            }
        }
        return trace;
    }
}
