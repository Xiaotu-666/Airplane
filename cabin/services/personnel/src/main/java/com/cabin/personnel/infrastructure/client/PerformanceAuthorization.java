package com.cabin.personnel.infrastructure.client;

import com.cabin.personnel.api.dto.Snapshots.Grant;
import com.cabin.personnel.api.exception.Problem;
import java.net.http.HttpClient;
import java.time.Duration;
import java.util.*;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.http.client.JdkClientHttpRequestFactory;
import org.springframework.stereotype.Component;
import org.springframework.web.client.*;

@Component
public class PerformanceAuthorization {
    private final RestClient client;
    private final String token;

    public PerformanceAuthorization(@Value("${PERFORMANCE_URL:http://127.0.0.1:8084}") String url,
                                    @Value("${CABIN_TOKEN_PERSONNEL:}") String token) {
        var factory=new JdkClientHttpRequestFactory(HttpClient.newBuilder()
            .connectTimeout(Duration.ofSeconds(1)).build());
        factory.setReadTimeout(Duration.ofSeconds(2));
        client=RestClient.builder().baseUrl(url).requestFactory(factory).build();
        this.token=token;
    }

    public Set<String> allowed(String task,String operator,String period,String trace) {
        var offline=new Problem(503,"DEPENDENCY_UNAVAILABLE","无法确认绩效任务授权");
        if (token.isBlank()) throw offline;
        try {
            Grant grant=client.get().uri("/internal/v1/calculation-tasks/{id}/authorization",task)
                .header("X-Trace-Id",trace).header("X-Service-Name","personnel")
                .headers(h -> h.setBearerAuth(token)).retrieve().body(Grant.class);
            if (grant==null) throw offline;
            if (!grant.authorized() || !operator.equals(grant.operator_id()) || !period.equals(grant.period_id())
                    || grant.base_ids()==null || grant.base_ids().isEmpty()
                    || grant.base_ids().stream().anyMatch(Objects::isNull)) throw Problem.forbidden();
            return Set.copyOf(grant.base_ids());
        } catch (HttpClientErrorException ex) {
            if (ex.getStatusCode().value()==403 || ex.getStatusCode().value()==401) throw Problem.forbidden();
            throw offline;
        } catch (RestClientException | IllegalArgumentException ex) { throw offline; }
    }
}
