package com.cabin.performance.api;

import com.cabin.performance.application.CalculationService;
import com.cabin.performance.application.CalculationService.AggregateRequest;
import com.cabin.performance.application.CalculationService.MonthlyRequest;
import com.cabin.performance.application.CalculationService.Task;
import com.cabin.performance.application.CalculationService.Version;
import com.cabin.performance.application.ResultAccess;
import com.cabin.performance.application.VersionLifecycle;
import jakarta.servlet.http.HttpServletRequest;
import org.springframework.http.HttpStatus;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestHeader;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.ResponseStatus;
import org.springframework.web.bind.annotation.RestController;

import java.security.Principal;
import static com.cabin.performance.application.GatewayScope.operator;
import java.util.List;
import java.util.UUID;

@RestController
@RequestMapping("/api/v1")
public class CalculationController {
    private final CalculationService service;
    private final VersionLifecycle versions;

    public CalculationController(CalculationService service, VersionLifecycle versions) {
        this.service = service;
        this.versions = versions;
    }

    @PostMapping("/calculations/monthly")
    @ResponseStatus(HttpStatus.ACCEPTED)
    public Task monthly(Principal principal, @RequestHeader("Idempotency-Key") String key,
                        @RequestBody MonthlyRequest body, HttpServletRequest request) {
        return service.submitMonthly(operator(principal), key, traceId(request), body);
    }

    @GetMapping("/calculations/aggregate-inputs")
    public List<ResultAccess.Version> aggregateInputs(Principal principal, @RequestParam("cycle_id") String cycle,
                                                      @RequestParam("scope_type") String type,
                                                      @RequestParam("scope_id") String scope) {
        return service.aggregateInputs(operator(principal), cycle, type, scope);
    }

    @PostMapping("/calculations/aggregate")
    @ResponseStatus(HttpStatus.ACCEPTED)
    public Task aggregate(Principal principal, @RequestHeader("Idempotency-Key") String key,
                          @RequestBody AggregateRequest body, HttpServletRequest request) {
        return service.submitAggregate(operator(principal), key, traceId(request), body);
    }

    @GetMapping("/calculations/{taskId}")
    public Task task(Principal principal, @PathVariable String taskId) {
        return service.task(operator(principal), taskId);
    }

    @GetMapping("/result-versions/{versionId}")
    public Version version(Principal principal, @PathVariable String versionId) {
        return service.version(operator(principal), versionId);
    }

    @GetMapping("/result-versions/{versionId}/employees/{employeeId}")
    public VersionLifecycle.EmployeeResult employee(Principal principal, @PathVariable String versionId,
                                                   @PathVariable String employeeId) {
        return versions.employee(versionId, employeeId, operator(principal));
    }

    static String traceId(HttpServletRequest request) {
        String trace = request.getHeader("X-Trace-Id");
        if (trace == null || !trace.matches("[A-Za-z0-9._:-]{1,100}")) {
            trace = (String) request.getAttribute("traceId");
            if (trace == null) {
                trace = UUID.randomUUID().toString();
                request.setAttribute("traceId", trace);
            }
        }
        return trace;
    }
}
