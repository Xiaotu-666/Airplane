package com.cabin.personnel.infrastructure.client;

import com.cabin.personnel.api.exception.Problem;
import java.net.http.HttpClient;
import java.time.Duration;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.http.client.JdkClientHttpRequestFactory;
import org.springframework.stereotype.Component;
import org.springframework.web.client.*;

@Component
public class WorkflowClient {
    private final RestClient client;
    private final String token;
    public WorkflowClient(@Value("${WORKFLOW_URL:http://127.0.0.1:8085}") String url,
            @Value("${CABIN_TOKEN_PERSONNEL:}") String token,
            @Value("${WORKFLOW_TIMEOUT_MS:2000}") int timeout) {
        this.token=token;
        var duration=Duration.ofMillis(timeout);
        var factory=new JdkClientHttpRequestFactory(HttpClient.newBuilder().connectTimeout(duration).build());
        factory.setReadTimeout(duration);
        client=RestClient.builder().baseUrl(url).requestFactory(factory)
            .defaultHeader("X-Service-Name","personnel").defaultHeader("Authorization","Bearer "+token).build();
    }

    private <T> T read(String path,String id,String trace,Class<T> type) {
        var offline=new Problem(503,"DEPENDENCY_UNAVAILABLE","无法核实流程状态，请稍后重试");
        if (token.isBlank()) throw offline;
        try {
            var result=client.get().uri("/internal/v1/"+path+"/{id}",id)
                .header("X-Trace-Id",trace).retrieve().body(type);
            if (result==null) throw offline;
            return result;
        } catch (HttpClientErrorException.Conflict | HttpClientErrorException.NotFound ex) {
            if ("appeals".equals(path)) throw mismatch();
            throw offline;
        } catch (RestClientException ex) {throw offline;}
    }

    private record Command(String command_id,String status) {}
    public String terminal(String id,String trace) {
        var cmd=read("publication-commands",id,trace,Command.class);
        if (!id.equals(cmd.command_id())) throw new Problem(503,"DEPENDENCY_UNAVAILABLE","公示命令不匹配");
        if ("ABORTED".equals(cmd.status()) || "COMMITTED".equals(cmd.status())) return cmd.status();
        throw new Problem(409,"COMMAND_PENDING","公示命令尚未确认终态");
    }

    private record Appeal(String appeal_id,String status,String employee_id,String period_id,String base_id,
                          String previous_revision_id,String attendance_id) {}
    private static Problem mismatch() {
        return new Problem(409,"APPEAL_MISMATCH","申诉未进入待更正状态或考勤来源不匹配");
    }
    public void authorize(String appeal,String attendance,String employee,String period,String base,String previous,String trace) {
        var a=read("appeals",appeal,trace,Appeal.class);
        boolean rowMatches=a.attendance_id()!=null?attendance.equals(a.attendance_id()):
            employee.equals(a.employee_id()) && period.equals(a.period_id()) && base.equals(a.base_id());
        if (!appeal.equals(a.appeal_id()) || !"CORRECTION_PENDING".equals(a.status())
                || !rowMatches || !previous.equals(a.previous_revision_id())) throw mismatch();
    }
}
