package com.airplane.workflow.application;

import com.airplane.technical.*;
import org.springframework.stereotype.Service;
import java.time.*;
import java.util.*;
import static com.airplane.technical.Values.*;

@Service
public class AppealService {
    private final SqlStore store;
    private final Remote remote;
    private final Clock clock;
    private final PublicationCoverage coverage;
    public AppealService(SqlStore store,Remote remote,Clock clock,PublicationCoverage coverage) {
        this.store=store;this.remote=remote;this.clock=clock;this.coverage=coverage;
    }

    Map<String,Object> publication(String id) { return store.one("SELECT * FROM publications WHERE publication_id=?",id); }
    Map<String,Object> stored(String id) { return store.one("SELECT * FROM appeals WHERE appeal_id=?",id); }

    public Map<String,Object> read(String id) {
        Map<String,Object> item=stored(id);
        item.remove("active_key");
        item.put("resource_id",id);
        item.put("commands",store.rows("SELECT * FROM appeal_commands WHERE appeal_id=? ORDER BY period_id,scope_id",id));
        return item;
    }

    private static void readable(Actor a) { a.require("EMPLOYEE","TEAM_LEADER","DEPT_REVIEWER","AUDITOR"); }
    private Map<String,Object> authorized(Actor a,String id) {
        readable(a);Map<String,Object> item=stored(id);a.check(item);return item;
    }

    public Map<String,Object> get(Actor a,String id) { authorized(a,id);return read(id); }
    public Map<String,Object> list(Actor a,String publication,String status,int page,int size) {
        readable(a);
        List<Object> params=new ArrayList<>();
        StringBuilder where=new StringBuilder(" WHERE 1=1 ");
        if(a.scopeType().equals("SELF")) { where.append(" AND employee_id=?");params.add(a.employeeId()); }
        if(a.scopeType().equals("TEAM")) { where.append(" AND team_id=?");params.add(a.scopeId()); }
        if(!publication.isBlank()) { where.append(" AND publication_id=?");params.add(publication); }
        if(!status.isBlank()) { where.append(" AND status=?");params.add(status); }
        List<Map<String,Object>> rows=store.rows("SELECT * FROM appeals"+where+" ORDER BY submitted_at DESC,appeal_id",params.toArray());
        rows.forEach(r->r.remove("active_key"));
        return page(rows,page,size);
    }

    public static boolean open(Map<String,Object> publication,Instant now) {
        return "PUBLICIZED".equals(text(publication,"status"))&&
            !now.isBefore(OffsetDateTime.parse(text(publication,"start_at")).toInstant())&&
            now.isBefore(OffsetDateTime.parse(text(publication,"end_at")).toInstant());
    }

    public Map<String,Object> submit(Actor a,String key,Map<String,Object> body) {
        a.require("EMPLOYEE");
        if(body.containsKey("employee_id")) throw ApiError.denied();
        Map<String,Object> replay=store.replay(a,"appeal-create",key,body);if(replay!=null)return replay;
        String publicationId=identifier(body,"publication_id"),reason=required(body,"reason");
        Map<String,Object> pub=publication(publicationId);
        if(!open(pub,clock.instant())) throw ApiError.conflict("PUBLICATION_CLOSED","不在公示申诉窗口");
        Map<String,Object> result=remote.get("performance","/internal/v1/result-versions/"+Remote.encode(text(pub,"version_id"))+
            "/employees/"+Remote.encode(a.employeeId()),a.traceId());
        if(!a.employeeId().equals(text(result,"employee_id"))||!text(pub,"version_id").equals(text(result,"version_id"))
            ||!text(pub,"period_id").equals(text(result,"period_id"))||!(text(pub,"scope_type").equals("ALL")||text(pub,"scope_id").equals(text(result,"base_id"))))
            throw ApiError.denied();
        return store.write(a,"appeal-create",key,body,()->{
            Map<String,Object> locked=store.one("SELECT * FROM publications WHERE publication_id=? FOR UPDATE",publicationId);
            if(!open(locked,clock.instant())) throw ApiError.conflict("PUBLICATION_CLOSED","不在公示申诉窗口");
            if(!coverage.isCurrent(locked,required(result,"base_id"))) {
                throw ApiError.conflict("PUBLICATION_CLOSED","本人所在基地已有新版公示");
            }
            version(body,integer(locked,"version"));
            if(!text(locked,"version_id").equals(text(result,"version_id"))) throw ApiError.conflict("VERSION_CONFLICT","对应公示已变化");
            String active=hash(List.of(publicationId,a.employeeId()));
            Map<String,Object> previous=store.optional("SELECT appeal_id FROM appeals WHERE active_key=?",active);
            if(previous!=null) return read(text(previous,"appeal_id"));
            String id=id("AP");
            store.db.update("""
                INSERT INTO appeals(appeal_id,publication_id,target_version_id,employee_id,base_id,team_id,submitted_at,
                 reason,status,version,active_key,trace_id) VALUES(?,?,?,?,?,?,?,?,?,?,?,?)
                """,id,publicationId,text(locked,"version_id"),a.employeeId(),required(result,"base_id"),required(result,"team_id"),
                store.now(),reason,"SUBMITTED",1,active,a.traceId());
            store.audit(a,"APPEAL",id,"SUBMIT",null,1,result);
            return read(id);
        });
    }

    public Map<String,Object> investigate(Actor a,String key,String id,Map<String,Object> body) {
        a.require("TEAM_LEADER");
        return store.write(a,"appeal-investigate:"+id,key,body,()->{
            Map<String,Object> item=authorized(a,id);int before=integer(item,"version");version(body,before);
            if(!Set.of("SUBMITTED","INVESTIGATING").contains(text(item,"status"))) throw ApiError.conflict("INVALID_STATE","申诉不可调查");
            store.db.update("UPDATE appeals SET status='INVESTIGATING',version=version+1,investigator_id=?,investigation=?,investigated_at=? WHERE appeal_id=?",
                a.id(),required(body,"comment"),store.now(),id);
            store.audit(a,"APPEAL",id,"INVESTIGATE",before,before+1,item);
            return read(id);
        });
    }

    public Map<String,Object> decide(Actor a,String key,String id,Map<String,Object> body) {
        a.require("DEPT_REVIEWER");
        return store.write(a,"appeal-decision:"+id,key,body,()->{
            Map<String,Object> item=authorized(a,id);int before=integer(item,"version");version(body,before);
            if(!"INVESTIGATING".equals(text(item,"status"))||text(item,"investigation").isBlank()) throw ApiError.conflict("INVALID_STATE","须先完成调查");
            if(a.id().equals(text(item,"investigator_id"))) throw ApiError.denied();
            String decision=choice(body,"decision","ACCEPT","REJECT");
            boolean accepted=decision.equals("ACCEPT");
            String status=accepted?"CORRECTION_PENDING":"REJECTED";
            String kind=accepted?(text(body,"correction_kind").isBlank()?"EVENT":choice(body,"correction_kind","EVENT","ATTENDANCE")):null;
            store.db.update("UPDATE appeals SET status=?,version=version+1,reviewer_id=?,resolution=?,decided_at=?,active_key=?,trace_id=?,correction_kind=? WHERE appeal_id=?",
                status,a.id(),required(body,"reason"),store.now(),accepted?item.get("active_key"):null,a.traceId(),kind,id);
            store.audit(a,"APPEAL",id,accepted?"ACCEPT":"REJECT",before,before+1,item);
            return read(id);
        });
    }

    public Map<String,Object> context(Actor a,String id) {
        a.requireService("event","personnel");
        Map<String,Object> item=stored(id);
        if(!"CORRECTION_PENDING".equals(text(item,"status")))
            throw ApiError.conflict("INVALID_STATE","申诉不处于来源更正待办");
        if(!a.service().equals("ATTENDANCE".equals(text(item,"correction_kind"))?"personnel":"event")) throw ApiError.denied();
        Map<String,Object> pub=publication(text(item,"publication_id"));
        return map("appeal_id",id,"employee_id",text(item,"employee_id"),"base_id",text(item,"base_id"),
            "period_id",text(pub,"period_id"),"publication_id",text(pub,"publication_id"),"target_version_id",text(item,"target_version_id"),
            "scope_type",text(pub,"scope_type"),"scope_id",text(pub,"scope_id"));
    }

    public Map<String,Object> attendanceContext(Actor a,String id) {
        a.requireService("personnel");
        Map<String,Object> context=context(a,id);
        Map<String,Object> source=remote.get("performance","/internal/v1/result-versions/"+
            Remote.encode(text(context,"target_version_id"))+"/employees/"+
            Remote.encode(text(context,"employee_id"))+"/attendance-source",a.traceId());
        return map("appeal_id",id,"status","CORRECTION_PENDING","employee_id",text(context,"employee_id"),
            "period_id",text(context,"period_id"),"base_id",text(context,"base_id"),
            "previous_revision_id",identifier(source,"previous_revision_id"));
    }

    public Map<String,Object> blockers(Actor a,String publicationId) {
        a.requireService("workflow");
        return store.atomic(()->{
            store.one("SELECT * FROM publications WHERE publication_id=? FOR UPDATE",publicationId);
            List<Map<String,Object>> records=store.rows("SELECT appeal_id,status FROM appeals WHERE publication_id=? AND active_key IS NOT NULL",publicationId);
            return map("publication_id",publicationId,"count",records.size(),"items",records);
        });
    }
}
