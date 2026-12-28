package com.cabin.performance.api;

import com.cabin.performance.application.SnapshotStore;
import com.cabin.performance.application.CalculationException;
import org.springframework.beans.factory.annotation.Value;
import com.cabin.performance.application.SnapshotStore.InputSnapshot;
import com.cabin.performance.infrastructure.RemoteSourcesEnabled;
import org.springframework.context.annotation.Conditional;
import org.springframework.context.annotation.Profile;
import org.springframework.http.HttpStatus;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.ResponseStatus;
import org.springframework.web.bind.annotation.RestController;

/** Only for isolated development before the personnel and event snapshot clients are connected. */
@Profile("local")
@Conditional(RemoteSourcesEnabled.Disabled.class)
@RestController
class LocalSnapshotController {
    private final SnapshotStore snapshots;
    private final String scope;

    LocalSnapshotController(SnapshotStore snapshots, @Value("${performance.operator-scope}") String scope) {
        this.snapshots = snapshots;
        this.scope = scope;
    }

    @PostMapping("/internal/v1/input-snapshots")
    @ResponseStatus(HttpStatus.CREATED)
    void register(@RequestBody InputSnapshot snapshot) {
        if (!"ALL:CO-SIM".equals(scope) && !("BASE".equals(snapshot.scopeType())
                && ("BASE:" + snapshot.scopeId()).equals(scope))) {
            throw new CalculationException(403, "SCOPE_FORBIDDEN", "无权登记该范围的本地快照");
        }
        snapshots.register(snapshot);
    }
}
