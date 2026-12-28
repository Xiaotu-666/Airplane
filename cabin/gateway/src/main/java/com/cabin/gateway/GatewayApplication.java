package com.cabin.gateway;

import java.util.UUID;
import org.springframework.boot.SpringApplication;
import org.springframework.boot.autoconfigure.SpringBootApplication;
import org.springframework.context.annotation.Bean;
import org.springframework.core.annotation.Order;
import org.springframework.http.*;
import org.springframework.web.server.WebExceptionHandler;
import org.springframework.web.server.WebFilter;

@SpringBootApplication
public class GatewayApplication {
    public static void main(String[] args) {
        SpringApplication.run(GatewayApplication.class,args);
    }

    @Bean
    @Order(-2)
    WebExceptionHandler unavailable() {
        return (exchange,error)->{
            Throwable cause=error;
            while(cause!=null && !(cause instanceof java.net.ConnectException ||
                cause instanceof java.net.UnknownHostException ||
                cause instanceof java.util.concurrent.TimeoutException ||
                cause instanceof reactor.netty.http.client.PrematureCloseException)) {
                cause=cause.getCause();
            }
            if (exchange.getResponse().isCommitted() || cause==null)
                return reactor.core.publisher.Mono.error(error);
            var response=exchange.getResponse();
            response.setStatusCode(HttpStatus.SERVICE_UNAVAILABLE);
            response.getHeaders().setContentType(MediaType.APPLICATION_JSON);
            String body="{\"code\":\"DEPENDENCY_UNAVAILABLE\",\"message\":\"服务暂时不可用\",\"traceId\":\""
                +exchange.getAttribute("cabin.trace") + "\",\"details\":[]}";
            return response.writeWith(reactor.core.publisher.Mono.just(response.bufferFactory()
                .wrap(body.getBytes(java.nio.charset.StandardCharsets.UTF_8))));
        };
    }

    @Bean
    WebFilter trace() {
        return (exchange,chain)->{
            String supplied=exchange.getRequest().getHeaders().getFirst("X-Trace-Id");
            String id=supplied!=null && supplied.matches("[A-Za-z0-9._-]{1,128}")?supplied:UUID.randomUUID().toString();
            exchange.getAttributes().put("cabin.trace",id);
            var request=exchange.getRequest().mutate().headers(h->{
                for (String name:new String[]{"X-Service-Name","X-Subject-Id","X-Role","X-Employee-Id",
                    "X-Team-Id","X-User-Id","X-Scope","X-Internal-Token"}) h.remove(name);
                h.set("X-Trace-Id",id);
            }).build();
            exchange.getResponse().beforeCommit(()->{
                exchange.getResponse().getHeaders().set("X-Trace-Id",id);
                return reactor.core.publisher.Mono.empty();
            });
            return chain.filter(exchange.mutate().request(request).build());
        };
    }
}
