package com.airplane.workflow.application;

import static com.airplane.technical.Values.*;

import com.airplane.technical.ApiError;
import com.airplane.technical.Remote;
import java.net.URI;
import java.net.http.HttpClient;
import java.net.http.HttpRequest;
import java.net.http.HttpResponse;
import java.time.Duration;
import java.util.List;
import java.util.Map;
import java.util.Optional;
import org.springframework.core.env.Environment;
import org.springframework.stereotype.Component;

/**
 * Workflow's typed client for the performance service. Unlike the event-facing generic Remote it
 * preserves upstream domain error codes such as SOURCE_STALE for review and publication callers.
 */
@Component
public class WorkflowPerformanceClient {
    private final Environment env;
    private final HttpClient client = HttpClient.newBuilder().version(HttpClient.Version.HTTP_1_1)
            .connectTimeout(Duration.ofSeconds(2)).build();

    public WorkflowPerformanceClient(Environment env) {
        this.env = env;
    }

    public List<Map<String, Object>> candidates(String trace) {
        return items(get("/internal/v1/review-candidates", trace));
    }

    public Map<String, Object> candidate(String versionId, String trace) {
        return get("/internal/v1/review-candidates/" + Remote.encode(versionId), trace);
    }

    public Map<String, Object> verify(String versionId, String trace) {
        return call("POST", "/internal/v1/result-versions/" + Remote.encode(versionId) + "/verify", null, trace);
    }

    public List<Map<String, Object>> publicationInputs(String versionId, String trace) {
        return items(get("/internal/v1/result-versions/" + Remote.encode(versionId) + "/publication-inputs", trace));
    }

    public void recordPublication(String versionId, String publicationId, String status, int revision,
                                  long startMs, long sequenceNo, String trace) {
        call("PUT", "/internal/v1/result-versions/" + Remote.encode(versionId) + "/publication",
                map("publication_id", publicationId, "status", status, "version", revision,
                        "start_ms", startMs, "sequence_no", sequenceNo), trace);
    }

    public Optional<Map<String, Object>> employeeResult(String versionId, String employeeId, String trace) {
        try {
            return Optional.of(get("/internal/v1/result-versions/" + Remote.encode(versionId)
                    + "/employees/" + Remote.encode(employeeId), trace));
        } catch (ApiError error) {
            if (error.status == 404) return Optional.empty();
            throw error;
        }
    }

    private Map<String, Object> get(String path, String trace) {
        return call("GET", path, null, trace);
    }

    private Map<String, Object> call(String method, String path, Map<String, Object> body, String trace) {
        String base = env.getProperty("cabin.peers.performance", "");
        String token = env.getProperty("cabin.tokens.workflow", "");
        if (base.isBlank() || token.isBlank()) {
            throw new ApiError(503, "DEPENDENCY_UNAVAILABLE", "绩效服务协作配置缺失");
        }
        try {
            HttpRequest.Builder request = HttpRequest.newBuilder(URI.create(base + path))
                    .timeout(Duration.ofSeconds(8)).header("Authorization", "Bearer " + token)
                    .header("X-Service-Name", "workflow").header("X-Trace-Id", trace)
                    .header("Accept", "application/json");
            if ("GET".equals(method)) {
                request.GET();
            } else if (body == null) {
                request.POST(HttpRequest.BodyPublishers.noBody());
            } else {
                request.header("Content-Type", "application/json")
                        .method(method, HttpRequest.BodyPublishers.ofString(json(body)));
            }
            HttpResponse<String> reply = client.send(request.build(), HttpResponse.BodyHandlers.ofString());
            if (reply.statusCode() >= 400) throw remoteError(reply.statusCode(), reply.body());
            if (reply.body() == null || reply.body().isBlank()) return Map.of();
            return object(reply.body());
        } catch (ApiError error) {
            throw error;
        } catch (InterruptedException error) {
            Thread.currentThread().interrupt();
            throw new ApiError(503, "DEPENDENCY_UNAVAILABLE", "绩效服务调用中断");
        } catch (Exception error) {
            throw new ApiError(503, "DEPENDENCY_UNAVAILABLE", "绩效服务暂时不可用");
        }
    }

    private static ApiError remoteError(int status, String body) {
        String code = "";
        String message = "";
        try {
            if (body != null && body.stripLeading().startsWith("{")) {
                Map<String, Object> parsed = object(body);
                code = text(parsed, "code");
                message = text(parsed, "message");
            }
        } catch (RuntimeException ignored) {
            // A proxy error page must not mask the dependency failure below.
        }
        if (status == 404) {
            return new ApiError(404, code.isBlank() ? "VERSION_NOT_FOUND" : code,
                    message.isBlank() ? "绩效结果版本不存在" : message);
        }
        if (status == 409) {
            return new ApiError(409, code.isBlank() ? "DEPENDENCY_CONFLICT" : code,
                    message.isBlank() ? "绩效版本状态或来源已变化" : message);
        }
        if (status == 422) {
            return new ApiError(422, code.isBlank() ? "DEPENDENCY_VALIDATION" : code,
                    message.isBlank() ? "绩效服务拒绝业务校验" : message);
        }
        if (status == 401 || status == 403) {
            return new ApiError(503, "DEPENDENCY_UNAVAILABLE", "绩效服务未接受流程服务凭据");
        }
        return new ApiError(503, "DEPENDENCY_UNAVAILABLE", "绩效服务暂时不可用");
    }
}
