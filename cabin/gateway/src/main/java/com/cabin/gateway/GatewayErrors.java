package com.cabin.gateway;

import java.io.IOException;
import java.nio.charset.StandardCharsets;
import java.util.List;
import java.util.Map;
import java.util.UUID;
import java.util.concurrent.TimeoutException;
import org.springframework.core.annotation.Order;
import org.springframework.http.HttpMethod;
import org.springframework.http.HttpStatus;
import org.springframework.http.MediaType;
import org.springframework.stereotype.Component;
import org.springframework.util.StringUtils;
import org.springframework.web.server.ResponseStatusException;
import org.springframework.web.server.ServerWebExchange;
import org.springframework.web.server.WebExceptionHandler;
import org.springframework.core.io.buffer.DataBuffer;
import reactor.core.publisher.Mono;
import tools.jackson.databind.ObjectMapper;

/** Downstream failures become the shared 503 error envelope instead of an HTML/500 response. */
@Component
@Order(-2)
public class GatewayErrors implements WebExceptionHandler {
    private final ObjectMapper json;

    public GatewayErrors(ObjectMapper json) {
        this.json = json;
    }

    @Override
    public Mono<Void> handle(ServerWebExchange exchange, Throwable error) {
        if (exchange.getResponse().isCommitted()) return Mono.error(error);
        Object attribute = exchange.getAttribute("cabin.trace");
        String trace = attribute == null ? UUID.randomUUID().toString() : attribute.toString();
        int status = 503;
        String code = "DEPENDENCY_UNAVAILABLE";
        String message = "下游服务暂时不可用";
        Throwable current = error;
        boolean unavailable = false;
        boolean timedOut = false;
        while (current != null) {
            if (current instanceof ResponseStatusException statusError) {
                status = statusError.getStatusCode().value();
                if (status == 404) {
                    code = "NOT_FOUND";
                    message = "接口不存在";
                } else if (status >= 400 && status < 500) {
                    code = "REQUEST_FAILED";
                    message = "请求无法处理";
                }
            }
            String errorType = current.getClass().getSimpleName();
            boolean timeout = current instanceof TimeoutException || errorType.contains("Timeout");
            timedOut |= timeout;
            unavailable |= timeout || current instanceof IOException || errorType.contains("PrematureClose")
                    || errorType.contains("ConnectException");
            current = current.getCause();
        }
        if (unavailable || status == 503) {
            status = 503;
            code = "DEPENDENCY_UNAVAILABLE";
            message = dependencyMessage(exchange, timedOut);
        } else if (status >= 500 || status < 400) {
            status = 500;
            code = "INTERNAL_ERROR";
            message = "网关处理请求失败";
        }
        exchange.getResponse().setStatusCode(HttpStatus.valueOf(status));
        exchange.getResponse().getHeaders().setContentType(MediaType.APPLICATION_JSON);
        exchange.getResponse().getHeaders().set("X-Trace-Id", trace);
        try {
            byte[] bytes = json.writeValueAsBytes(Map.of("code", code, "message", message, "traceId", trace,
                    "details", List.of()));
            DataBuffer buffer = exchange.getResponse().bufferFactory().wrap(bytes);
            return exchange.getResponse().writeWith(Mono.just(buffer));
        } catch (RuntimeException serialization) {
            byte[] fallback = ("{\"code\":\"DEPENDENCY_UNAVAILABLE\",\"message\":\"下游服务暂时不可用\",\"traceId\":\""
                    + trace + "\",\"details\":[]}").getBytes(StandardCharsets.UTF_8);
            return exchange.getResponse().writeWith(Mono.just(exchange.getResponse().bufferFactory().wrap(fallback)));
        }
    }

    private String dependencyMessage(ServerWebExchange exchange, boolean timedOut) {
        String cause = timedOut ? "下游服务响应超时" : "下游服务暂时不可用";
        HttpMethod method = exchange.getRequest().getMethod();
        if (HttpMethod.GET.equals(method) || HttpMethod.HEAD.equals(method)) {
            return cause + "，请稍后重试";
        }
        if (StringUtils.hasText(exchange.getRequest().getHeaders().getFirst("Idempotency-Key"))) {
            return cause + "，请先查询操作结果，再使用原幂等键重试";
        }
        return cause + "，请先确认操作结果";
    }
}
