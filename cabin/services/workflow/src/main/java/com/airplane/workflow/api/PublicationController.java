package com.airplane.workflow.api;

import com.airplane.technical.Actor;
import com.airplane.workflow.application.PublicationService;
import com.airplane.workflow.application.PublicationGuards;
import java.util.Map;
import org.springframework.http.HttpStatus;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestAttribute;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestHeader;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.ResponseStatus;
import org.springframework.web.bind.annotation.RestController;

@RestController
public class PublicationController {
    private final PublicationService service;
    private final PublicationGuards guards;

    public PublicationController(PublicationService service, PublicationGuards guards) {
        this.service = service;
        this.guards = guards;
    }

    @GetMapping("/internal/v1/publication-commands/{commandId}")
    public Map<String, Object> command(@RequestAttribute Actor actor, @PathVariable String commandId) {
        return guards.command(actor, commandId);
    }

    @PostMapping("/api/v1/publications")
    @ResponseStatus(HttpStatus.CREATED)
    public Map<String, Object> publish(@RequestAttribute Actor actor,
                                       @RequestHeader("Idempotency-Key") String key,
                                       @RequestBody Map<String, Object> body) {
        return service.publish(actor, key, body);
    }

    @GetMapping("/api/v1/publications")
    public Map<String, Object> list(@RequestAttribute Actor actor, @RequestParam Map<String, String> params) {
        return service.list(actor, params);
    }

    @GetMapping("/api/v1/publications/{publicationId}")
    public Map<String, Object> get(@RequestAttribute Actor actor, @PathVariable String publicationId) {
        return service.get(actor, publicationId);
    }

    @PostMapping("/api/v1/publications/{publicationId}/finalize")
    public Map<String, Object> finalizePublication(@RequestAttribute Actor actor,
                                                   @PathVariable String publicationId,
                                                   @RequestHeader("Idempotency-Key") String key,
                                                   @RequestBody Map<String, Object> body) {
        return service.finalizePublication(actor, key, publicationId, body);
    }
}
