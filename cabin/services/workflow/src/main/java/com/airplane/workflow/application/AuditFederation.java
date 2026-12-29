package com.airplane.workflow.application;

import com.airplane.technical.Actor;
import com.airplane.technical.ApiError;
import com.airplane.technical.Remote;
import com.airplane.technical.SqlStore;
import java.time.Instant;
import java.time.OffsetDateTime;
import java.time.format.DateTimeParseException;
import java.util.ArrayList;
import java.util.Comparator;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;
import java.util.function.IntFunction;
import org.springframework.stereotype.Service;

import static com.airplane.technical.Values.items;
import static com.airplane.technical.Values.page;
import static com.airplane.technical.Values.text;

@Service
public class AuditFederation {
    private static final int BATCH=100;
    private static final Map<String,String> SOURCES=Map.of(
        "identity","/internal/v1/audits","event","/internal/v1/audits",
        "personnel","/internal/v1/personnel-audits","performance","/internal/v1/audits"
    );
    private final SqlStore store;
    private final Remote remote;

    public AuditFederation(SqlStore store,Remote remote) {
        this.store=store;
        this.remote=remote;
    }

    public Map<String,Object> trace(Actor actor,String kind,String id,String trace,int number,int size) {
        actor.require("AUDITOR");
        if (!"ALL".equals(actor.scopeType())) throw ApiError.denied();
        if (!trace.matches("[A-Za-z0-9._:-]{1,100}")) throw ApiError.invalid("INVALID_TRACE","追踪 ID 格式无效");
        if (number<1 || size<1 || size>100) throw ApiError.invalid("INVALID_PAGE","分页参数无效");
        var rows=new ArrayList<>(read("workflow", n->store.audits(actor,kind,id,trace,n,BATCH)));
        var unavailable=new ArrayList<String>();
        for (var source : SOURCES.entrySet()) {
            String service=source.getKey();
            String params="?traceId="+Remote.encode(trace)+(kind.isBlank()?"":"&object_type="+Remote.encode(kind))
                +(id.isBlank()?"":"&object_id="+Remote.encode(id))+"&page_size="+BATCH+"&page=";
            try {
                rows.addAll(read(service,n->remote.get(service,source.getValue()+params+n,actor.traceId())));
            } catch (ApiError error) {
                unavailable.add(service);
            }
        }
        rows.sort(Comparator.comparing(AuditFederation::time).reversed()
            .thenComparing(row->text(row,"service")).thenComparing(row->text(row,"audit_id")));
        unavailable.sort(String::compareTo);
        var result=new LinkedHashMap<>(page(rows,number,size));
        result.put("unavailable_services",unavailable);
        return result;
    }

    private static List<Map<String,Object>> read(String service,IntFunction<Map<String,Object>> request) {
        var result=new ArrayList<Map<String,Object>>();
        for (int n=1; ; n++) {
            var response=request.apply(n);
            var batch=items(response);
            for (var record : batch) result.add(project(service,record));
            if (batch.size()<BATCH || response.get("total") instanceof Number total && result.size()>=total.longValue()) {
                return result;
            }
        }
    }

    private static Map<String,Object> project(String service,Map<String,Object> row) {
        Map<String,Object> safe=new LinkedHashMap<>();
        safe.put("service",service);
        for (String key : List.of("audit_id","actor_id","object_type","object_id","traceId","outcome","before_version","after_version")) {
            safe.put(key,row.get(key));
        }
        safe.put("actor_role",row.getOrDefault("actor_role",row.get("role")));
        safe.put("action",row.getOrDefault("action",row.get("action_name")));
        safe.put("occurred_at",row.getOrDefault("occurred_at",row.get("operated_at")));
        return safe;
    }

    private static Instant time(Map<String,Object> row) {
        try {
            return OffsetDateTime.parse(text(row,"occurred_at")).toInstant();
        } catch (DateTimeParseException ex) {
            return Instant.EPOCH;
        }
    }
}
