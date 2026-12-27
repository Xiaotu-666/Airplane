package com.cabin.performance.api;

import com.cabin.performance.application.CalculationService;
import com.cabin.performance.application.CalculationService.CorrectionRequest;
import com.cabin.performance.application.CalculationService.Task;
import com.cabin.performance.application.CalculationService.Version;
import com.cabin.performance.application.VersionLifecycle;
import jakarta.servlet.http.HttpServletRequest;
import org.springframework.http.HttpStatus;
import org.springframework.web.bind.annotation.*;

@RestController
@RequestMapping("/internal/v1")
public class InternalCalculationController {
    private final CalculationService service;
    private final VersionLifecycle versions;

    public InternalCalculationController(CalculationService service, VersionLifecycle versions) {
        this.service = service;
        this.versions = versions;
    }

    @GetMapping("/calculation-tasks/{taskId}/authorization")
    public CalculationService.Authorization authorization(@PathVariable String taskId) {
        return service.authorization(taskId);
    }

    @PostMapping("/correction-calculations")
    @ResponseStatus(HttpStatus.ACCEPTED)
    public Task correct(@RequestHeader("Idempotency-Key") String key, @RequestBody CorrectionRequest body,
                        HttpServletRequest request) {
        return service.correct(key, CalculationController.traceId(request), body);
    }

    @GetMapping("/calculation-tasks/{taskId}")
    public Task task(@PathVariable String taskId) {
        return service.correctionTask(taskId);
    }

    @GetMapping("/result-versions/by-business-version")
    public Version businessVersion(@RequestParam("period_id") String period, @RequestParam("scope_type") String type,
                                   @RequestParam("scope_id") String scope, @RequestParam("result_version") int number) {
        return versions.byNumber(period, type, scope, number);
    }

    @GetMapping("/result-versions/{versionId}/employees/{employeeId}")
    public VersionLifecycle.EmployeeResult employee(@PathVariable String versionId, @PathVariable String employeeId) {
        return versions.employee(versionId, employeeId, null);
    }

    @PostMapping("/result-versions/{versionId}/verify")
    public Version verify(@PathVariable String versionId, HttpServletRequest request) {
        return versions.verify(versionId, CalculationController.traceId(request));
    }
}
