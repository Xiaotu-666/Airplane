package com.cabin.performance.api;

import com.cabin.performance.application.SnapshotStore;
import com.cabin.performance.application.SnapshotStore.InputSnapshot;
import org.springframework.boot.autoconfigure.condition.ConditionalOnProperty;
import org.springframework.context.annotation.Profile;
import org.springframework.http.HttpStatus;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.ResponseStatus;
import org.springframework.web.bind.annotation.RestController;

/** Only for isolated development before the personnel and event snapshot clients are connected. */
@Profile("local")
@ConditionalOnProperty(name = "performance.sources.enabled", havingValue = "false")
@RestController
class LocalSnapshotController {
    private final SnapshotStore snapshots;

    LocalSnapshotController(SnapshotStore snapshots) {
        this.snapshots = snapshots;
    }

    @PostMapping("/internal/v1/input-snapshots")
    @ResponseStatus(HttpStatus.CREATED)
    void register(@RequestBody InputSnapshot snapshot) {
        snapshots.register(snapshot);
    }
}
