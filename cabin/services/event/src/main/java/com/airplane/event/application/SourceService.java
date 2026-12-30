package com.airplane.event.application;

import com.airplane.technical.*;
import org.springframework.stereotype.Service;
import org.springframework.scheduling.annotation.Scheduled;
import java.util.*;
import static com.airplane.technical.Values.*;

@Service
public class SourceService {
    private final SqlStore store;
    private final Remote remote;
    private final EventService events;
    public SourceService(SqlStore store,Remote remote,EventService events) { this.store=store;this.remote=remote;this.events=events; }

    private Map<String,Map<String,Object>> roster(String period,Actor actor) {
        Map<String,Map<String,Object>> result=new TreeMap<>();
        var end=period(period).atDay(25);
        for(var person:remote.employees(actor.traceId(),period)) {
            if(!"ACTIVE".equals(text(person,"status"))) continue;
            if(!text(person,"hire_date").isBlank() && date(person,"hire_date").isAfter(end)) continue;
            result.put(identifier(person,"employee_id"),person);
        }
        return result;
    }

    private Map<String,Object> taskAuthorization(String task,Set<String> bases,Actor actor) {
        var auth=remote.get("performance","/internal/v1/calculation-tasks/"+Remote.encode(task)+"/authorization",actor.traceId());
        if(!Boolean.TRUE.equals(auth.get("authorized")) || !(auth.get("base_ids") instanceof List<?> ids)
                || !new HashSet<>(ids).equals(bases)) throw ApiError.denied();
        return auth;
    }

    Map<String,Object> waters(String period,Set<String> bases) {
        Map<String,Object> result=new TreeMap<>();
        for(String base:bases) {
            Map<String,Object> found=store.optional("SELECT watermark FROM source_watermarks WHERE period_id=? AND base_id=?",period,base);
            result.put(base,found==null?0L:Long.parseLong(text(found,"watermark")));
        }
        return result;
    }

    // Invalidate old inputs once per affected base without changing approved revisions or saved snapshots.
    private Set<String> excludeFullAttendanceRewards(String period, Set<String> bases,
                                                       Map<String, Map<String, Object>> people) {
        Set<String> excluded = new HashSet<>();
        for (var rule : store.rows("SELECT rule_id,rule_version,rule_name,points FROM rules WHERE points>0")) {
            if (!FullAttendanceReward.matches(rule)) continue;
            for (var revision : store.rows("""
                SELECT r.revision_id,r.employee_id,r.base_id
                FROM events e JOIN event_revisions r ON e.active_revision=r.revision_id
                WHERE r.period_id=? AND r.rule_id=? AND r.rule_version=? AND r.status='APPROVED' AND r.points_snapshot>0
                """, period, text(rule, "rule_id"), text(rule, "rule_version"))) {
                String revisionId = text(revision, "revision_id");
                excluded.add(revisionId);
                Set<String> affected = new TreeSet<>();
                affected.add(text(revision, "base_id"));
                affected.add(text(people.getOrDefault(text(revision, "employee_id"), Map.of()), "base_id"));
                affected.retainAll(bases);
                for (String base : affected) {
                    if (store.optional("SELECT revision_id FROM full_attendance_exclusions WHERE revision_id=? AND base_id=?",
                            revisionId, base) != null) continue;
                    events.advanceWatermark(period, base);
                    store.db.update("INSERT INTO full_attendance_exclusions(revision_id,base_id) VALUES(?,?)",
                            revisionId, base);
                }
            }
        }
        return excluded;
    }

    private Set<String> bases(Map<String,Object> request,Map<String,Map<String,Object>> employees) {
        Set<String> known=new TreeSet<>();
        employees.values().forEach(p->known.add(text(p,"base_id")));
        String type=choice(request,"scope_type","ALL","BASE"),scope=identifier(request,"scope_id");
        if(type.equals("ALL")) {
            if(!"CO-SIM".equals(scope)) throw ApiError.denied();
            return known;
        }
        if(!known.contains(scope)) throw ApiError.denied();
        return Set.of(scope);
    }

    public Map<String,Object> snapshot(Actor a,String key,Map<String,Object> request) {
        a.requireService("performance");
        String period=period(required(request,"period_id")).toString(), task=identifier(request,"task_id"),operator=identifier(request,"operator_id");
        if(!"CABIN-1.1".equals(required(request,"rule_set_version"))) throw ApiError.invalid("UNKNOWN_RULE_SET","规则集必须为CABIN-1.1");
        Map<String,Map<String,Object>> people=roster(period,a);
        Set<String> bases=bases(request,people);
        Map<String,Object> auth=taskAuthorization(task,bases,a);
        if(!operator.equals(text(auth,"operator_id"))||!period.equals(text(auth,"period_id")))
            throw ApiError.denied();
        return store.write(a,"snapshot-create",key,request,()->{
            Map<String,Object> existing=store.optional("SELECT * FROM event_snapshots WHERE task_id=?",task);
            if(existing!=null) {
                if(!hash(request).equals(text(existing,"request_hash"))) throw ApiError.conflict("IDEMPOTENCY_CONFLICT","任务已有其他范围快照");
                return meta(existing);
            }
            Set<String> excluded = excludeFullAttendanceRewards(period, bases, people);
            Map<String,List<Map<String,Object>>> effective=new HashMap<>();
            for(Map<String,Object> rev:store.rows("""
                SELECT r.*,e.version AS event_version FROM events e JOIN event_revisions r ON e.active_revision=r.revision_id
                 WHERE r.period_id=? AND r.status='APPROVED' ORDER BY r.event_id
                """,period)) {
                if (excluded.contains(text(rev, "revision_id"))) continue;
                Map<String,Object> p=people.get(text(rev,"employee_id"));
                if(p!=null && bases.contains(text(p,"base_id"))) {
                    Map<String,Object> event=events.view(rev,map("version",rev.get("event_version")),false);
                    effective.computeIfAbsent(text(rev,"employee_id"),x->new ArrayList<>()).add(event);
                }
            }
            List<Map<String,Object>> items=people.values().stream().filter(p->bases.contains(text(p,"base_id")))
                .sorted(Comparator.comparing(p->text(p,"employee_id")))
                .map(p->map("employee_id",text(p,"employee_id"),"base_id",text(p,"base_id"),"team_id",text(p,"team_id"),
                    "qualification",text(p,"qualification"),"events",effective.getOrDefault(text(p,"employee_id"),List.of())))
                .toList();
            Map<String,Object> watermarks=waters(period,bases);
            String snap=id("ES");
            store.db.update("INSERT INTO event_snapshots VALUES(?,?,?,?,?,?,?,?,?)",snap,task,hash(request),hash(watermarks),json(watermarks),hash(items),items.size(),json(items),store.now());
            store.audit(a,"EVENT_SNAPSHOT",snap,"CREATE_SNAPSHOT",null,1,Map.of());
            return meta(store.one("SELECT * FROM event_snapshots WHERE snapshot_id=?",snap));
        });
    }

    private Map<String,Object> meta(Map<String,Object> row) {
        return map("snapshot_id",text(row,"snapshot_id"),"source_version",text(row,"source_version"),
            "count",integer(row,"item_count"),"hash",text(row,"content_hash"),"watermarks",object(text(row,"watermarks_json")));
    }

    public Map<String,Object> pageSnapshot(Actor a,String snapshot,int page,int size) {
        a.requireService("performance");
        checkPage(page,size);
        var owner=store.one("SELECT task_id,watermarks_json FROM event_snapshots WHERE snapshot_id=?",snapshot);
        taskAuthorization(text(owner,"task_id"),object(text(owner,"watermarks_json")).keySet(),a);
        var row=store.one("SELECT items_json FROM event_snapshots WHERE snapshot_id=?",snapshot);
        return page(objects(text(row,"items_json")),page,size);
    }

    public Map<String,Object> versions(Actor a,String period,String scope,String scopeId) {
        a.requireService("performance","workflow");
        period(period);
        var people = roster(period, a);
        Set<String> b=bases(map("scope_type",scope,"scope_id",scopeId),people);
        Map<String,Object> waters=store.atomic(()->{
            excludeFullAttendanceRewards(period, b, people);
            return waters(period, b);
        });
        return map("period_id",period,"watermarks",waters,"source_version",hash(waters));
    }

    private Map<String,Object> guardResult(Map<String,Object> row) {
        return map("guard_id",text(row,"guard_id"),"command_id",text(row,"command_id"),"period_id",text(row,"period_id"),
            "watermarks",object(text(row,"waters_json")),"status",text(row,"state"));
    }

    public Map<String,Object> guard(Actor a,String key,Map<String,Object> request) {
        a.requireService("workflow");
        Map<String,Object> replay=store.replay(a,"guard-create",key,request);if(replay!=null)return replay;
        String command=identifier(request,"command_id"),period=period(required(request,"period_id")).toString();
        var people = roster(period, a);
        Set<String> bases=bases(request,people);
        Map<String,Object> expected=nested(request,"expected_watermarks");
        Map<String,Object> commandState=remote.get("workflow","/internal/v1/publication-commands/"+Remote.encode(command),a.traceId());
        if(!"PREPARING".equals(text(commandState,"status"))) throw ApiError.conflict("INVALID_STATE","发布命令尚未准备");
        return store.write(a,"guard-create",key,request,()->{
            Map<String,Object> existing=store.optional("SELECT * FROM source_guards WHERE command_id=?",command);
            excludeFullAttendanceRewards(period, bases, people);
            Map<String,Object> actual=waters(period,bases);
            if(existing!=null) {
                if(!period.equals(text(existing,"period_id"))||!expected.keySet().equals(bases)
                    ||!hash(expected).equals(hash(object(text(existing,"waters_json")))))
                    throw ApiError.conflict("IDEMPOTENCY_CONFLICT","发布命令的保护范围已确定");
                return guardResult(existing);
            }
            if(!hash(actual).equals(hash(expected))) throw ApiError.conflict("SOURCE_STALE","事件来源版本已改变");
            for(Map<String,Object> guard:store.rows("SELECT waters_json FROM source_guards WHERE period_id=? AND state='HELD'",period))
                if(object(text(guard,"waters_json")).keySet().stream().anyMatch(bases::contains))
                    throw ApiError.conflict("SOURCE_BUSY","存在未释放的发布保护");
            String id=id("GUARD");
            store.db.update("INSERT INTO source_guards VALUES(?,?,?,?,?,?)",id,command,period,json(actual),"HELD",store.now());
            return guardResult(store.one("SELECT * FROM source_guards WHERE guard_id=?",id));
        });
    }

    public Map<String,Object> guardState(Actor a,String id) {
        a.requireService("workflow","performance");
        return guardResult(store.one("SELECT * FROM source_guards WHERE guard_id=?",id));
    }

    public Map<String,Object> release(Actor a,String key,String id) {
        a.requireService("workflow");
        String op="guard-release:"+id;
        Map<String,Object> replay=store.replay(a,op,key,Map.of());if(replay!=null)return replay;
        Map<String,Object> g=guardState(a,id);
        Map<String,Object> state=remote.get("workflow","/internal/v1/publication-commands/"+Remote.encode(text(g,"command_id")),a.traceId());
        if(!Set.of("COMMITTED","ABORTED").contains(text(state,"status"))) throw ApiError.conflict("SOURCE_BUSY","发布命令尚未终结");
        return store.write(a,op,key,Map.of(),()->{
            store.db.update("UPDATE source_guards SET state='RELEASED' WHERE guard_id=?",id);
            return guardState(a,id);
        });
    }

    @Scheduled(fixedDelayString = "${cabin.guards.recovery-ms:60000}")
    void recoverPublications() {
        for(var guard:store.rows("SELECT guard_id,command_id FROM source_guards WHERE state='HELD'")) {
            String command=text(guard,"command_id");
            try {
                release(Actor.internal("workflow", "recover-" + command), "release-" + command, text(guard,"guard_id"));
            } catch (ApiError pending) {
                // An unconfirmed command keeps its source guard.
            }
        }
    }
}
