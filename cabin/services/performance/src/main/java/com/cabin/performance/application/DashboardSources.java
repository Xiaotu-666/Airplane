package com.cabin.performance.application;

import java.net.URI;
import java.net.http.HttpClient;
import java.net.http.HttpRequest;
import java.net.http.HttpResponse;
import java.time.Duration;
import java.time.Instant;
import java.util.HashMap;
import java.util.List;
import java.util.Map;
import java.util.concurrent.CompletableFuture;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.boot.autoconfigure.condition.ConditionalOnProperty;
import org.springframework.stereotype.Component;
import tools.jackson.core.JacksonException;
import tools.jackson.databind.ObjectMapper;

@Component
@ConditionalOnProperty(name="performance.live-indicators.enabled",havingValue="true")
class DashboardSources {
    private record Observation(Integer count, Instant observed_at) {}

    private final ObjectMapper json;
    private final String token;
    private final Map<String,URI> sources;
    private final HttpClient http = HttpClient.newBuilder().connectTimeout(Duration.ofSeconds(2)).build();

    DashboardSources(ObjectMapper json, @Value("${performance.sources.token}") String token,
                     @Value("${PERSONNEL_URL:http://127.0.0.1:8082}") String personnel,
                     @Value("${EVENT_URL:http://127.0.0.1:8083}") String event,
                     @Value("${WORKFLOW_URL:http://127.0.0.1:8085}") String workflow) {
        if (token.isBlank()) throw new IllegalArgumentException("实时统计需要配置绩效服务凭据");
        this.json=json;
        this.token=token;
        sources=Map.of("personnel",endpoint(personnel),"event",endpoint(event),"workflow",endpoint(workflow));
    }

    private static URI endpoint(String base) {
        return URI.create(base.replaceFirst("/+$","")+"/internal/v1/dashboard-indicators");
    }

    DashboardIndicators.Counts read(List<String> employees, List<String> periods, String traceId) {
        if (employees.isEmpty()) return new DashboardIndicators.Counts(0,0,0,Map.of());
        String body=json.writeValueAsString(Map.of("employee_ids",employees,"period_ids",periods));
        Map<String,CompletableFuture<Observation>> pending=new HashMap<>();
        sources.forEach((provider,uri)->pending.put(provider,fetch(uri,body,traceId)));
        Map<String,Instant> times=new HashMap<>();
        Map<String,Integer> counts=new HashMap<>();
        pending.forEach((provider,future)->{
            Observation observation=future.join();
            if (observation!=null) {
                times.put(provider,observation.observed_at());
                counts.put(provider,observation.count());
            }
        });
        return new DashboardIndicators.Counts(counts.get("event"),counts.get("workflow"),counts.get("personnel"),times);
    }

    private CompletableFuture<Observation> fetch(URI uri, String body, String traceId) {
        HttpRequest request=HttpRequest.newBuilder(uri).timeout(Duration.ofSeconds(2))
                .header("Authorization","Bearer "+token).header("X-Service-Name","performance")
                .header("X-Trace-Id",traceId).header("Content-Type","application/json")
                .POST(HttpRequest.BodyPublishers.ofString(body)).build();
        return http.sendAsync(request,HttpResponse.BodyHandlers.ofString()).handle((response,error)->{
            if (error!=null || response.statusCode()!=200) return null;
            try {
                var data=json.readValue(response.body(),Observation.class);
                if (data==null || data.count()==null || data.count()<0 || data.observed_at()==null) return null;
                return data;
            } catch (JacksonException ex) {
                return null;
            }
        });
    }
}
