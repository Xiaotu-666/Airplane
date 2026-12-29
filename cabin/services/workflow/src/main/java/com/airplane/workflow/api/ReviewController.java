package com.airplane.workflow.api;

import com.airplane.technical.Actor;
import com.airplane.workflow.application.ReviewService;
import java.util.Map;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestAttribute;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestHeader;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.RestController;

@RestController
@RequestMapping("/api/v1/reviews")
public class ReviewController {
    private final ReviewService service;

    public ReviewController(ReviewService service) {
        this.service = service;
    }

    @GetMapping
    public Map<String, Object> list(@RequestAttribute Actor actor, @RequestParam Map<String, String> params) {
        return service.list(actor, params);
    }

    @GetMapping("/{versionId}")
    public Map<String, Object> detail(@RequestAttribute Actor actor, @PathVariable String versionId) {
        return service.detail(actor, versionId);
    }

    @PostMapping("/{versionId}/pre-review")
    public Map<String, Object> preReview(@RequestAttribute Actor actor, @PathVariable String versionId,
                                         @RequestHeader("Idempotency-Key") String key,
                                         @RequestBody Map<String, Object> body) {
        return service.preReview(actor, key, versionId, body);
    }

    @PostMapping("/{versionId}/final-review")
    public Map<String, Object> finalReview(@RequestAttribute Actor actor, @PathVariable String versionId,
                                           @RequestHeader("Idempotency-Key") String key,
                                           @RequestBody Map<String, Object> body) {
        return service.finalReview(actor, key, versionId, body);
    }
}
