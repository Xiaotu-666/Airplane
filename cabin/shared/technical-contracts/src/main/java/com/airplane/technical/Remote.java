package com.airplane.technical;

import org.springframework.core.env.Environment;
import org.springframework.stereotype.Component;
import org.slf4j.LoggerFactory;

import java.net.URI;
import java.net.URLEncoder;
import java.net.http.*;
import java.nio.charset.StandardCharsets;
import java.time.Duration;
import java.util.*;
import static com.airplane.technical.Values.*;

@Component
public class Remote {
    private final Environment env;
    private final HttpClient client = HttpClient.newBuilder().version(HttpClient.Version.HTTP_1_1)
        .connectTimeout(Duration.ofSeconds(2)).build();
    private final String self;
    private static final ThreadLocal<Long> DEADLINE = new ThreadLocal<>();

    static void beginRequest() { DEADLINE.set(System.nanoTime()+Duration.ofSeconds(10).toNanos()); }
    static void endRequest() { DEADLINE.remove(); }
    private Duration timeout() {
        Long deadline=DEADLINE.get();
        long nanos=deadline==null?Duration.ofSeconds(5).toNanos():Math.min(Duration.ofSeconds(5).toNanos(),deadline-System.nanoTime());
        if(nanos<=0) throw new ApiError(503,"DEPENDENCY_UNAVAILABLE","跨服务调用预算已耗尽");
        return Duration.ofNanos(nanos);
    }

    public Remote(Environment env) {
        this.env=env;
        self=env.getRequiredProperty("cabin.service-name");
    }

    public static String encode(String s) {
        return URLEncoder.encode(s,StandardCharsets.UTF_8).replace("+","%20");
    }

    public Map<String,Object> get(String peer,String path,String trace) {
        return request(peer,"GET",path,null,null,trace);
    }

    public Map<String,Object> post(String peer,String path,Map<String,Object> body,String key,String trace) {
        return request(peer,"POST",path,body,key,trace);
    }

    private Map<String,Object> request(String peer,String method,String path,Object payload,String key,String trace) {
        String token=env.getProperty("cabin.tokens."+self,"");
        String base=env.getProperty("cabin.peers."+peer,"");
        if(token.isBlank()||base.isBlank()) throw new ApiError(503,"DEPENDENCY_UNAVAILABLE",peer+"协作配置缺失");
        try {
            HttpRequest.Builder request=HttpRequest.newBuilder(URI.create(base+path))
                .timeout(timeout()).header("Authorization","Bearer "+token)
                .header("X-Service-Name",self).header("X-Trace-Id",trace)
                .header("Accept","application/json");
            if(key!=null) request.header("Idempotency-Key",key);
            if(payload==null) request.GET();
            else request.header("Content-Type","application/json").method(method,HttpRequest.BodyPublishers.ofString(json(payload)));
            HttpResponse<String> reply=client.send(request.build(),HttpResponse.BodyHandlers.ofString());
            if(reply.statusCode()>=400) {
                if(reply.statusCode()==404) throw ApiError.missing(peer+"资源");
                if(reply.statusCode()==409) throw ApiError.conflict("DEPENDENCY_CONFLICT",peer+"状态或版本冲突");
                if(reply.statusCode()==401 && peer.equals("identity"))
                    throw new ApiError(401,"UNAUTHENTICATED","会话已失效");
                if(reply.statusCode()==401||reply.statusCode()==403) throw ApiError.denied();
                if(reply.statusCode()==422) throw ApiError.invalid("DEPENDENCY_VALIDATION",peer+"拒绝业务校验");
                throw new ApiError(503,"DEPENDENCY_UNAVAILABLE",peer+"响应失败");
            }
            return object(reply.body());
        } catch(ApiError e) { throw e; }
        catch(InterruptedException e) {
            Thread.currentThread().interrupt();
            throw new ApiError(503,"DEPENDENCY_UNAVAILABLE",peer+"调用中断");
        } catch(Exception e) {
            LoggerFactory.getLogger(Remote.class).warn("Call to {} failed: {}",peer,e.getClass().getSimpleName());
            throw new ApiError(503,"DEPENDENCY_UNAVAILABLE",peer+"不可用");
        }
    }

    public List<Map<String,Object>> employees(String trace) {
        return employees(trace,"");
    }

    public List<Map<String,Object>> employees(String trace,String period) {
        String query=period.isEmpty()?"":"?period_id="+encode(period);
        List<Map<String,Object>> roster=items(get("personnel","/internal/v1/employee-references"+query,trace));
        // The personnel reference endpoint returns active staff when status is omitted.
        roster.forEach(person->person.putIfAbsent("status","ACTIVE"));
        return roster;
    }

    public Map<String,Object> employee(String id,String trace) {
        return employees(trace).stream().filter(e -> id.equals(text(e,"employee_id")))
            .findFirst().orElseThrow(() -> new ApiError(422,"UNKNOWN_EMPLOYEE","未知员工",map("field","employee_id")));
    }
}
