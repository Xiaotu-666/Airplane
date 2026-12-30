package com.airplane.technical;

import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.stereotype.Component;
import org.springframework.transaction.support.TransactionTemplate;
import java.time.Clock;
import java.time.OffsetDateTime;
import java.util.*;
import java.util.function.Supplier;
import static com.airplane.technical.Values.*;

@Component
public class SqlStore {
    private static final String INSERT_AUDIT = """
            INSERT INTO business_audit(audit_id,actor_id,actor_role,scope_type,scope_id,object_type,object_id,
             action_name,before_version,after_version,operated_at,trace_id,outcome,team_id,employee_id)
             VALUES(?,?,?,?,?,?,?,?,?,?,?,?,?,?,?)
            """;
    public final JdbcTemplate db;
    private final TransactionTemplate tx;
    private final Clock clock;

    public SqlStore(JdbcTemplate db,TransactionTemplate tx,Clock clock) {
        this.db=db; this.tx=tx; this.clock=clock;
    }

    public List<Map<String,Object>> rows(String sql,Object... params) {
        return db.queryForList(sql,params).stream().map(row -> {
            Map<String,Object> value=new LinkedHashMap<>();
            row.forEach((k,v)->value.put(k.toLowerCase(Locale.ROOT),readValue(v)));
            return value;
        }).toList();
    }

    private Object readValue(Object value) {
        if(value instanceof java.sql.Clob clob) {
            try { return clob.getSubString(1,Math.toIntExact(clob.length())); }
            catch(java.sql.SQLException e) { throw new IllegalStateException(e); }
        }
        return value;
    }

    public Map<String,Object> optional(String sql,Object... params) {
        List<Map<String,Object>> found=rows(sql,params);
        return found.isEmpty()?null:found.getFirst();
    }

    public Map<String,Object> one(String sql,Object... params) {
        Map<String,Object> value=optional(sql,params);
        if(value==null) throw ApiError.missing("业务记录");
        return value;
    }

    public <T> T atomic(Supplier<T> operation) {
        return tx.execute(status->{
            db.queryForObject("SELECT lock_id FROM operation_lock WHERE lock_id=1 FOR UPDATE",Integer.class);
            return operation.get();
        });
    }

    private String key(Actor actor,String operation,String key) {
        if(key==null || key.isBlank() || key.length()>200)
            throw ApiError.invalid("IDEMPOTENCY_KEY_REQUIRED","需要合法Idempotency-Key");
        return hash(List.of(actor.id(),operation,key));
    }

    private String payloadHash(Actor actor,Object payload) {
        return hash(map("role",actor.role(),"scope_type",actor.scopeType(),"scope_id",actor.scopeId(),
            "employee_id",actor.employeeId(),"request",payload));
    }

    public Map<String,Object> replay(Actor actor,String operation,String key,Object payload) {
        Map<String,Object> record=optional("SELECT payload_hash,response_json FROM command_dedup WHERE command_key=?",key(actor,operation,key));
        if(record==null) return null;
        if(!payloadHash(actor,payload).equals(text(record,"payload_hash")))
            throw ApiError.conflict("IDEMPOTENCY_CONFLICT","同一键的请求内容或授权范围已变化");
        return object(text(record,"response_json"));
    }

    public Map<String,Object> write(Actor actor,String operation,String key,Object payload,Supplier<Map<String,Object>> action) {
        return atomic(()->{
            Map<String,Object> previous=replay(actor,operation,key,payload);
            if(previous!=null) return previous;
            Map<String,Object> result=action.get();
            db.update("INSERT INTO command_dedup(command_key,payload_hash,response_json) VALUES(?,?,?)",
                key(actor,operation,key),payloadHash(actor,payload),json(result));
            return result;
        });
    }

    public String now() { return OffsetDateTime.now(clock).toString(); }

    public void audit(Actor actor,String kind,String object,String operation,Integer before,Integer after,Map<String,Object> person) {
        db.update(INSERT_AUDIT,auditValues(actor,kind,object,operation,before,after,person));
    }

    public void auditBatch(Actor actor, String kind, String operation, Integer before, Integer after,
                           Map<String,Map<String,Object>> objects) {
        db.batchUpdate(INSERT_AUDIT,objects.entrySet().stream().map(entry ->
                auditValues(actor,kind,entry.getKey(),operation,before,after,entry.getValue())).toList());
    }

    private Object[] auditValues(Actor actor, String kind, String object, String operation, Integer before,
                                 Integer after, Map<String,Object> person) {
        return new Object[]{id("AUD"),actor.id(),actor.role(),actor.scopeType(),actor.scopeId(),kind,object,
            operation,before,after,now(),actor.traceId(),"SUCCESS",text(person,"team_id"),text(person,"employee_id")};
    }

    public Map<String,Object> audits(Actor actor,String kind,String object,String trace,int page,int size) {
        actor.require("AUDITOR","DEPT_REVIEWER","TEAM_LEADER","TEAM_ASSISTANT");
        return audits(actor.scopeType().equals("TEAM")?actor.scopeId():null,kind,object,trace,page,size);
    }

    public Map<String,Object> serviceAudits(Actor actor,String kind,String object,String trace,int page,int size) {
        actor.requireService("workflow");
        if (trace.isBlank()) throw ApiError.invalid("TRACE_REQUIRED","跨服务审计须指定追踪 ID");
        return audits((String)null,kind,object,trace,page,size);
    }

    private Map<String,Object> audits(String team,String kind,String object,String trace,int page,int size) {
        List<Object> params=new ArrayList<>();
        StringBuilder where=new StringBuilder(" WHERE 1=1 ");
        if(team!=null) { where.append(" AND team_id=?");params.add(team); }
        if(!kind.isBlank()) { where.append(" AND object_type=?");params.add(kind); }
        if(!object.isBlank()) { where.append(" AND object_id=?");params.add(object); }
        if(!trace.isBlank()) { where.append(" AND trace_id=?");params.add(trace); }
        List<Map<String,Object>> all=rows("SELECT * FROM business_audit"+where+" ORDER BY operated_at,audit_id",params.toArray());
        all.forEach(r->r.put("traceId",r.remove("trace_id")));
        return page(all,page,size);
    }
}
