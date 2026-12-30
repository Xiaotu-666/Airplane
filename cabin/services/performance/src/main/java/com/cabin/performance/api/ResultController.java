package com.cabin.performance.api;

import com.cabin.performance.application.*;
import jakarta.servlet.http.HttpServletRequest;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

import java.security.Principal;
import static com.cabin.performance.application.GatewayScope.operator;
import java.util.List;
import java.util.Map;

@RestController
@RequestMapping("/api/v1")
public class ResultController {
    private final ResultAccess access;
    private final ResultQueries query;
    private final ScoreExplanation explanation;
    private final Dashboard dashboard;
    private final ResultExports exports;

    public ResultController(ResultAccess access, ResultQueries query, ScoreExplanation explanation,
                            Dashboard dashboard, ResultExports exports) {
        this.access = access;
        this.query = query;
        this.explanation = explanation;
        this.dashboard = dashboard;
        this.exports = exports;
    }

    @GetMapping("/performance/context")
    public ResultQueries.Context context(Principal actor) {
        return query.context(operator(actor));
    }

    @GetMapping("/calculations")
    public ResultQueries.Page<ResultQueries.Job> jobs(Principal actor, @RequestParam Map<String,String> params) {
        return query.jobs(operator(actor), params);
    }

    @GetMapping("/result-versions")
    public List<ResultAccess.Version> versions(Principal actor, @RequestParam Map<String, String> params) {
        return access.versions(operator(actor), params);
    }

    @GetMapping("/results")
    public ResultQueries.Page<ResultQueries.Result> monthly(Principal actor, @RequestParam Map<String, String> params) {
        return query.results(operator(actor), params, true);
    }

    @GetMapping("/results/aggregate")
    public ResultQueries.Page<ResultQueries.Result> aggregate(Principal actor, @RequestParam Map<String, String> params) {
        return query.results(operator(actor), params, false);
    }

    @GetMapping("/results/{id}/sources")
    public ScoreExplanation.Evidence sources(Principal actor, @PathVariable String id,
                                             @RequestParam Map<String, String> params) {
        return explanation.sources(operator(actor), id, params);
    }

    @GetMapping("/dashboard")
    public Dashboard.Statistics dashboard(Principal actor, @RequestParam Map<String, String> params, HttpServletRequest request) {
        return dashboard.read(operator(actor), params, CalculationController.traceId(request));
    }

    @PostMapping("/exports/results")
    @ResponseStatus(HttpStatus.ACCEPTED)
    public ResultExports.Export export(Principal actor, @RequestHeader("Idempotency-Key") String key,
                                       @RequestBody ResultExports.Request request, HttpServletRequest http) {
        return exports.create(operator(actor), key, CalculationController.traceId(http), request);
    }

    @GetMapping("/export-tasks/{id}")
    public ResultExports.Export status(Principal actor, @PathVariable String id) {
        return exports.task(operator(actor), id);
    }

    @GetMapping("/export-tasks/{id}/download")
    public ResponseEntity<byte[]> download(Principal actor, @PathVariable String id, HttpServletRequest request) {
        byte[] file = exports.download(operator(actor), id, CalculationController.traceId(request));
        return ResponseEntity.ok().header("Content-Type", "text/csv; charset=UTF-8")
                .header("Content-Disposition", "attachment; filename=\"performance-" + id + ".csv\"")
                .header("Cache-Control", "no-store").body(file);
    }
}
