package com.cabin.performance.api;

import com.cabin.performance.application.CalculationService;
import com.cabin.performance.application.CalculationService.CorrectionRequest;
import com.cabin.performance.application.CalculationService.Task;
import com.cabin.performance.application.CalculationService.Version;
import com.cabin.performance.application.VersionLifecycle;
import com.cabin.performance.application.ResultAccess;
import com.cabin.performance.application.DashboardIndicators;
import java.security.Principal;
import java.util.Map;
import jakarta.servlet.http.HttpServletRequest;
import org.springframework.http.HttpStatus;
import org.springframework.web.bind.annotation.*;

@RestController
@RequestMapping("/internal/v1")
public class InternalCalculationController {
    private final CalculationService service;
    private final VersionLifecycle versions;

    private final ResultAccess access;
    private final DashboardIndicators indicators;

    public InternalCalculationController(CalculationService service, VersionLifecycle versions, ResultAccess access,
                                         DashboardIndicators indicators) {
        this.service = service;
        this.versions = versions;
        this.access = access;
        this.indicators = indicators;
    }

    @PutMapping("/result-versions/{versionId}/indicators")
    @ResponseStatus(HttpStatus.NO_CONTENT)
    public void indicators(Principal service, @PathVariable String versionId,
                           @RequestBody DashboardIndicators.Reading reading) {
        indicators.record(service.getName(), versionId, reading);
    }

    @PutMapping("/result-versions/{versionId}/publication")
    @ResponseStatus(HttpStatus.NO_CONTENT)
    public void publication(@PathVariable String versionId, @RequestBody ResultAccess.Publication notice) {
        access.recordPublication(versionId, notice);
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

    @GetMapping("/result-versions/{versionId}/employees/{employeeId}/attendance-source")
    public Map<String,String> attendanceSource(@PathVariable String versionId, @PathVariable String employeeId) {
        return Map.of("previous_revision_id",versions.attendanceRevision(versionId,employeeId));
    }

    @PostMapping("/result-versions/{versionId}/verify")
    public Version verify(@PathVariable String versionId, HttpServletRequest request) {
        return versions.verify(versionId, CalculationController.traceId(request));
    }

    @GetMapping("/result-versions/{versionId}/publication-inputs")
    public Map<String, Object> publicationInputs(@PathVariable String versionId) {
        return Map.of("items", versions.publicationInputs(versionId));
    }
}
