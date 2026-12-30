package com.airplane.event.application;

import com.airplane.technical.*;
import org.springframework.stereotype.Service;
import java.time.LocalDate;
import java.util.*;
import java.util.function.BiFunction;
import static com.airplane.technical.Values.*;

@Service
public class EventService {
    public static final String[] CATEGORIES={"SAFETY","SERVICE","FLIGHT_OPERATION","FLIGHT_PERFORMANCE","ATTENDANCE","COST","CONDUCT","TRAINING","CONTRIBUTION"};
    private static final String INSERT_REVISION = """
            INSERT INTO event_revisions(revision_id,event_id,employee_id,base_id,team_id,period_id,rule_id,rule_version,
             points_snapshot,record_json,status,version,created_by,appeal_id,reason,replaces_revision,created_at)
             VALUES(?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?)
            """;
    private static final String INSERT_EVENT = "INSERT INTO events VALUES(?,?,?,?,?)";
    final SqlStore store;
    final Remote remote;

    public EventService(SqlStore store,Remote remote) { this.store=store;this.remote=remote; }

    public Map<String,Object> rule(Map<String,Object> input) {
        String id=identifier(input,"rule_id"), version=identifier(input,"rule_version");
        String category=choice(input,"category",CATEGORIES), name=required(input,"rule_name");
        String from=date(input,"effective_from").toString(), to=date(input,"effective_to").toString();
        if(from.compareTo(to)>0) throw ApiError.invalid("INVALID_DATE","规则结束日期早于开始日期");
        return map("rule_id",id,"rule_version",version,"category",category,"rule_name",name,"points",decimal(input,"points"),
            "effective_from",from,"effective_to",to);
    }

    public void insertRule(Map<String,Object> rule) {
        FullAttendanceReward.reject(rule, "rule_name");
        if(store.optional("SELECT rule_id FROM rules WHERE rule_id=? AND effective_from<=? AND effective_to>=?",
            text(rule,"rule_id"),text(rule,"effective_to"),text(rule,"effective_from"))!=null)
            throw ApiError.conflict("RULE_OVERLAP","相同规则的有效区间交叉或版本已存在");
        store.db.update("INSERT INTO rules VALUES(?,?,?,?,?,?,?)",text(rule,"rule_id"),text(rule,"rule_version"),
            text(rule,"category"),text(rule,"rule_name"),text(rule,"points"),text(rule,"effective_from"),text(rule,"effective_to"));
    }

    public Map<String,Object> createRule(Actor a,String key,Map<String,Object> input) {
        a.require("DEPT_REVIEWER");
        return store.write(a,"rule-create",key,input,()->{
            Map<String,Object> row=rule(input);
            insertRule(row);
            store.audit(a,"RULE",text(row,"rule_id")+":"+text(row,"rule_version"),"CREATE",null,1,Map.of());
            return row;
        });
    }

    public Map<String,Object> rules(Actor a,int page,int size) {
        a.require("TEAM_ASSISTANT","TEAM_LEADER","DEPT_REVIEWER","AUDITOR");
        List<Map<String,Object>> list=store.rows("SELECT * FROM rules ORDER BY rule_id,rule_version");
        list.forEach(r->r.put("points",r.get("points").toString()));
        return page(list,page,size);
    }

    public Map<String,Map<String,Object>> people(Actor a) {
        Map<String,Map<String,Object>> result=new HashMap<>();
        remote.employees(a.traceId()).forEach(p->result.put(text(p,"employee_id"),p));
        return result;
    }

    static Map<String,Object> person(Map<String,Map<String,Object>> people,String employee) {
        Map<String,Object> p=people.get(employee);
        if(p==null) throw new ApiError(422,"UNKNOWN_EMPLOYEE","未知员工",map("field","employee_id"));
        return p;
    }

    public Map<String,Object> validateEvent(Map<String,Object> input,Map<String,Object> p) {
        return validateEvent(input, p, this::findRule);
    }

    Map<String,Object> findRule(String ruleId, String ruleVersion) {
        return store.optional("SELECT * FROM rules WHERE rule_id=? AND rule_version=?", ruleId, ruleVersion);
    }

    Map<String,Object> validateEvent(Map<String,Object> input, Map<String,Object> p,
                                     BiFunction<String,String,Map<String,Object>> ruleLookup) {
        String employee=identifier(input,"employee_id"), ruleId=identifier(input,"rule_id"), ruleVersion=identifier(input,"rule_version");
        String source=choice(input,"source_type","DOCUMENT","NOTICE");
        LocalDate occurred=date(input,"occurred_on"), received=date(input,"received_on");
        if(source.equals("DOCUMENT")&&text(input,"issued_on").isBlank())
            throw new ApiError(422,"MISSING_ISSUED_DATE","公文须有发文日期",map("field","issued_on"));
        LocalDate issued=text(input,"issued_on").isBlank()?null:date(input,"issued_on");
        LocalDate scoring=source.equals("DOCUMENT")?issued:received;
        Map<String,Object> rule=ruleLookup.apply(ruleId,ruleVersion);
        if(rule==null) throw new ApiError(422,"UNKNOWN_RULE","未知规则版本",map("field","rule_id"));
        FullAttendanceReward.reject(rule, "rule_id");
        if(scoring.toString().compareTo(text(rule,"effective_from"))<0||scoring.toString().compareTo(text(rule,"effective_to"))>0)
            throw new ApiError(422,"RULE_NOT_EFFECTIVE","规则在计分日无效",map("field","rule_version"));
        String period=accountingPeriod(scoring);
        String points=decimal(rule,"points");
        if(input.containsKey("points_snapshot")&&!text(input,"points_snapshot").isBlank()
            &&!points.equals(decimal(input,"points_snapshot")))
            throw new ApiError(422,"POINTS_MISMATCH","分值与规则不一致",map("field","points_snapshot"));
        return map("employee_id",employee,"base_id",required(p,"base_id"),"team_id",required(p,"team_id"),
            "rule_id",ruleId,"rule_version",ruleVersion,"category",text(rule,"category"),"source_type",source,
            "occurred_on",occurred.toString(),"issued_on",issued==null?null:issued.toString(),"received_on",received.toString(),
            "source_no",identifier(input,"source_no"),"flight_no",text(input,"flight_no"),"description",required(input,"description"),
            "points_snapshot",points,"period_id",period);
    }

    static void draftOnly(Map<String,Object> input) {
        if(input.containsKey("points_snapshot")||input.containsKey("status")||input.containsKey("created_by")||input.containsKey("reviewed_by"))
            throw ApiError.invalid("INVALID_FIELD","在线提交只接受事件事实，分值和审核状态由服务确定");
    }

    public Map<String,Object> root(String event) { return store.one("SELECT * FROM events WHERE event_id=?",event); }
    Map<String,Object> revision(String revision) { return store.one("SELECT * FROM event_revisions WHERE revision_id=?",revision); }

    Map<String,Object> view(Map<String,Object> r,Map<String,Object> root,boolean correction) {
        Map<String,Object> v=object(text(r,"record_json"));
        v.putAll(map("event_id",text(r,"event_id"),"revision_id",text(r,"revision_id"),"resource_id",correction?text(r,"revision_id"):text(r,"event_id"),
            "status",text(r,"status"),"version",integer(correction?r:root,"version"),"created_by",text(r,"created_by"),
            "submitted_by",text(r,"submitted_by"),"reviewed_by",text(r,"reviewer_id"),"review_comment",text(r,"review_comment"),
            "appeal_id",r.get("appeal_id"),"reason",r.get("reason"),"replaces_revision",r.get("replaces_revision")));
        return v;
    }

    String insertRevision(String event,Map<String,Object> data,String actor,String status,String appeal,String reason,String replaces) {
        String revision=id("REV");
        store.db.update(INSERT_REVISION,revisionValues(revision,event,data,actor,status,appeal,reason,replaces));
        return revision;
    }

    private Object[] revisionValues(String revision, String event, Map<String,Object> data, String actor,
                                    String status, String appeal, String reason, String replaces) {
        return new Object[]{revision,event,text(data,"employee_id"),text(data,"base_id"),text(data,"team_id"),
            text(data,"period_id"),text(data,"rule_id"),text(data,"rule_version"),text(data,"points_snapshot"),
            json(data),status,1,actor,appeal,reason,replaces,store.now()};
    }

    String insertRoot(Map<String,Object> data,String actor,String event,String status) {
        if(store.optional("SELECT event_id FROM events WHERE source_no=?",
            text(data,"source_no"))!=null) throw new ApiError(409,"DUPLICATE_SOURCE","来源号已存在",map("field","source_no"));
        String rev=insertRevision(event,data,actor,status,null,null,null);
        store.db.update(INSERT_EVENT,event,text(data,"source_no"),rev,status.equals("APPROVED")?rev:null,1);
        return event;
    }

    // The caller validates the full file while holding the same write lock as other event mutations.
    void insertImportedDrafts(Actor actor, List<Map<String,Object>> records) {
        List<Object[]> revisions = new ArrayList<>(records.size());
        List<Object[]> roots = new ArrayList<>(records.size());
        Map<String,Map<String,Object>> auditEvents = new LinkedHashMap<>();
        for (Map<String,Object> data : records) {
            String event = id("EV");
            String revision = id("REV");
            revisions.add(revisionValues(revision,event,data,actor.id(),"DRAFT",null,null,null));
            roots.add(new Object[]{event,text(data,"source_no"),revision,null,1});
            auditEvents.put(event,data);
        }
        store.db.batchUpdate(INSERT_REVISION,revisions);
        store.db.batchUpdate(INSERT_EVENT,roots);
        store.auditBatch(actor,"EVENT","IMPORT",null,1,auditEvents);
    }

    public Map<String,Object> create(Actor a,String key,Map<String,Object> input) {
        a.require("TEAM_ASSISTANT");
        draftOnly(input);
        Map<String,Object> replay=store.replay(a,"event-create",key,input);
        if(replay!=null) return replay;
        Map<String,Object> p=remote.employee(identifier(input,"employee_id"),a.traceId());
        a.check(p); active(p);
        return store.write(a,"event-create",key,input,()->{
            Map<String,Object> data=validateEvent(input,p);
            String event=insertRoot(data,a.id(),id("EV"),"DRAFT");
            store.audit(a,"EVENT",event,"CREATE",null,1,p);
            return current(event);
        });
    }

    private static void active(Map<String,Object> p) {
        if(!"ACTIVE".equals(text(p,"status"))) throw ApiError.invalid("INACTIVE_EMPLOYEE","停用人员不可新建业务");
    }

    Map<String,Object> current(String event) {
        Map<String,Object> root=root(event);
        return view(revision(text(root,"current_revision")),root,false);
    }

    Map<String,Object> scoped(Actor a,String event,Map<String,Map<String,Object>> people) {
        Map<String,Object> v=current(event);
        a.check(person(people,text(v,"employee_id")));
        return v;
    }

    public Map<String,Object> get(Actor a,String event) {
        a.require("TEAM_ASSISTANT","TEAM_LEADER","DEPT_REVIEWER","AUDITOR");
        return scoped(a,event,people(a));
    }

    private record Query(String where,List<Object> args) {}

    private Query query(Actor a,Map<String,String> filters,Map<String,Map<String,Object>> people) {
        a.require("TEAM_ASSISTANT","TEAM_LEADER","DEPT_REVIEWER","AUDITOR");
        if(filters.containsKey("employee_id")&&!filters.get("employee_id").isBlank()) a.check(person(people,filters.get("employee_id")));
        if(a.scopeType().equals("TEAM")&&filters.containsKey("team_id")&&!filters.get("team_id").isBlank()&&!a.scopeId().equals(filters.get("team_id"))) throw ApiError.denied();
        if(a.scopeType().equals("TEAM")&&filters.containsKey("base_id")&&!filters.get("base_id").isBlank()
            &&people.values().stream().noneMatch(p->a.sees(p)&&filters.get("base_id").equals(text(p,"base_id")))) throw ApiError.denied();
        List<String> allowed=people.values().stream().filter(a::sees).map(p->text(p,"employee_id")).sorted().toList();
        if(allowed.isEmpty()) return new Query(" WHERE 1=0",List.of());
        List<Object> args=new ArrayList<>(allowed);
        StringBuilder sql=new StringBuilder(" WHERE r.employee_id IN (");
        sql.append(String.join(",",Collections.nCopies(allowed.size(),"?"))).append(")");
        for(String field:List.of("employee_id","status","period_id","base_id","team_id","category")) {
            String value=filters.getOrDefault(field,"");
            if(!value.isBlank()) { sql.append(field.equals("category")?" AND rule.category=?":" AND r."+field+"=?");args.add(value); }
        }
        return new Query(sql.toString(),args);
    }

    private static final String EVENT_JOIN=" FROM events e JOIN event_revisions r ON e.current_revision=r.revision_id JOIN rules rule ON r.rule_id=rule.rule_id AND r.rule_version=rule.rule_version ";
    private List<Map<String,Object>> views(List<Map<String,Object>> rows) {
        return rows.stream().map(r->view(r,map("version",r.get("event_version")),false)).toList();
    }
    public List<Map<String,Object>> filtered(Actor a,Map<String,String> filters,Map<String,Map<String,Object>> people) {
        Query q=query(a,filters,people);
        return views(store.rows("SELECT e.version AS event_version,r.*"+EVENT_JOIN+q.where()+" ORDER BY r.event_id",q.args().toArray()));
    }

    public Map<String,Object> list(Actor a,Map<String,String> filters,int page,int size) {
        a.require("TEAM_ASSISTANT","TEAM_LEADER","DEPT_REVIEWER","AUDITOR");
        checkPage(page,size);
        Query q=query(a,filters,people(a));
        long total=store.db.queryForObject("SELECT COUNT(*)"+EVENT_JOIN+q.where(),Long.class,q.args().toArray());
        List<Object> args=new ArrayList<>(q.args());args.add(size);args.add((long)(page-1)*size);
        List<Map<String,Object>> items=views(store.rows("SELECT e.version AS event_version,r.*"+EVENT_JOIN+q.where()+" ORDER BY r.event_id LIMIT ? OFFSET ?",args.toArray()));
        return map("items",items,"page",page,"page_size",size,"total",total);
    }

    public Map<String,Object> edit(Actor a,String key,String event,Map<String,Object> input) {
        a.require("TEAM_ASSISTANT");draftOnly(input);
        String op="event-edit:"+event;
        Map<String,Object> replay=store.replay(a,op,key,input);if(replay!=null)return replay;
        Map<String,Map<String,Object>> people=people(a);
        return store.write(a,op,key,input,()->{
            Map<String,Object> old=scoped(a,event,people),root=root(event);
            version(input,integer(root,"version"));
            if(!Set.of("DRAFT","REJECTED").contains(text(old,"status"))) throw ApiError.conflict("INVALID_STATE","仅草稿或驳回事件可修改");
            if(!text(root,"source_no").equals(identifier(input,"source_no"))) throw ApiError.invalid("SOURCE_IMMUTABLE","来源号不能修改");
            Map<String,Object> p=person(people,identifier(input,"employee_id"));a.check(p);active(p);
            String revised=insertRevision(event,validateEvent(input,p),a.id(),"DRAFT",null,null,text(root,"current_revision"));
            store.db.update("UPDATE events SET current_revision=?,version=version+1 WHERE event_id=?",revised,event);
            store.audit(a,"EVENT",event,"EDIT",integer(root,"version"),integer(root,"version")+1,p);
            return current(event);
        });
    }

    private void saveReview(Actor a,Map<String,Object> revision,String decision,String comment) {
        store.db.update("INSERT INTO event_reviews VALUES(?,?,?,?,?,?,?,?)",id("REVW"),text(revision,"event_id"),
            text(revision,"revision_id"),text(revision,"submitted_by"),a.id(),decision,comment,store.now());
    }

    public Map<String,Object> transition(Actor a,String key,String event,Map<String,Object> input,boolean review) {
        a.require(review?"TEAM_LEADER":"TEAM_ASSISTANT");
        String op=(review?"event-review:":"event-submit:")+event;
        Map<String,Object> replay=store.replay(a,op,key,input);if(replay!=null)return replay;
        Map<String,Map<String,Object>> people=people(a);
        return store.write(a,op,key,input,()->{
            Map<String,Object> v=scoped(a,event,people),root=root(event),rev=revision(text(root,"current_revision"));
            Map<String,Object> p=person(people,text(v,"employee_id"));
            version(input,integer(root,"version"));
            if(review) {
                if(!"SUBMITTED".equals(text(rev,"status"))) throw ApiError.conflict("INVALID_STATE","仅已提交事项可审核");
                if(a.id().equals(text(rev,"submitted_by"))) throw ApiError.denied();
                String decision=choice(input,"decision","APPROVE","REJECT"), comment=required(input,"comment");
                String status=decision.equals("APPROVE")?"APPROVED":"REJECTED";
                if(status.equals("APPROVED")) {
                    validateEvent(object(text(rev,"record_json")),p);
                    affect(rev,p);
                    store.db.update("UPDATE events SET active_revision=? WHERE event_id=?",text(rev,"revision_id"),event);
                }
                store.db.update("UPDATE event_revisions SET status=?,reviewer_id=?,review_comment=?,reviewed_at=?,version=version+1 WHERE revision_id=?",
                    status,a.id(),comment,store.now(),text(rev,"revision_id"));
                saveReview(a,rev,decision,comment);
            } else {
                if(!"DRAFT".equals(text(rev,"status"))) throw ApiError.conflict("INVALID_STATE","仅草稿可提交");
                validateEvent(object(text(rev,"record_json")),p);
                store.db.update("UPDATE event_revisions SET status='SUBMITTED',submitted_by=?,version=version+1 WHERE revision_id=?",a.id(),text(rev,"revision_id"));
            }
            int before=integer(root,"version");
            store.db.update("UPDATE events SET version=version+1 WHERE event_id=?",event);
            store.audit(a,"EVENT",event,review?"REVIEW":"SUBMIT",before,before+1,p);
            return current(event);
        });
    }

    public Map<String,Object> startCorrection(Actor a,String key,String event,Map<String,Object> input) {
        a.require("TEAM_ASSISTANT","DEPT_REVIEWER");
        String op="correction-create:"+event;
        Map<String,Object> replay=store.replay(a,op,key,input);if(replay!=null)return replay;
        Map<String,Object> replacement=nested(input,"replacement");draftOnly(replacement);
        String appeal=text(input,"appeal_id");
        Map<String,Object> context=appeal.isBlank()?Map.of():remote.get("workflow","/internal/v1/appeals/"+Remote.encode(appeal)+"/correction-context",a.traceId());
        Map<String,Map<String,Object>> people=people(a);
        return store.write(a,op,key,input,()->{
            Map<String,Object> root=root(event);
            version(input,integer(root,"version"));
            if(text(root,"active_revision").isBlank()) throw ApiError.conflict("INVALID_STATE","更正须针对已生效事件");
            Map<String,Object> old=revision(text(root,"active_revision"));
            a.check(person(people,text(old,"employee_id")));
            if(!text(root,"source_no").equals(identifier(replacement,"source_no"))) throw ApiError.invalid("SOURCE_IMMUTABLE","修订须保留原来源号");
            if(!appeal.isBlank()&&(!text(context,"employee_id").equals(text(old,"employee_id"))||!text(context,"period_id").equals(text(old,"period_id"))
                ||("BASE".equals(text(context,"scope_type"))&&!text(context,"scope_id").equals(text(old,"base_id")))))
                throw ApiError.denied();
            if(store.optional("SELECT revision_id FROM event_revisions WHERE event_id=? AND reason IS NOT NULL AND status IN ('DRAFT','SUBMITTED')",event)!=null)
                throw ApiError.conflict("CORRECTION_PENDING","该来源已有待处理更正");
            if(!appeal.isBlank()&&store.optional("SELECT revision_id FROM event_revisions WHERE appeal_id=? AND status <> 'REJECTED'",appeal)!=null)
                throw ApiError.conflict("CORRECTION_PENDING","申诉已有更正记录");
            Map<String,Object> p=person(people,identifier(replacement,"employee_id"));a.check(p);active(p);
            if(!appeal.isBlank()&&!text(p,"employee_id").equals(text(old,"employee_id"))) throw ApiError.invalid("INVALID_EMPLOYEE","申诉更正须针对原员工");
            String revision=insertRevision(event,validateEvent(replacement,p),a.id(),"DRAFT",appeal.isBlank()?null:appeal,required(input,"reason"),text(old,"revision_id"));
            store.audit(a,"EVENT_CORRECTION",revision,"CREATE",null,1,p);
            return view(revision(revision),root,true);
        });
    }

    public Map<String,Object> correction(Actor a,String event,String rev) {
        a.require("TEAM_ASSISTANT","TEAM_LEADER","DEPT_REVIEWER","AUDITOR");
        Map<String,Object> r=revision(rev);
        if(!event.equals(text(r,"event_id"))||text(r,"reason").isBlank()) throw ApiError.missing("更正");
        Map<String,Map<String,Object>> people=people(a);
        a.check(person(people,text(r,"employee_id")));a.check(person(people,text(revision(text(r,"replaces_revision")),"employee_id")));
        return view(r,root(event),true);
    }

    public Map<String,Object> corrections(Actor a,String event) {
        a.require("TEAM_ASSISTANT","TEAM_LEADER","DEPT_REVIEWER","AUDITOR");
        Map<String,Map<String,Object>> people=people(a);
        scoped(a,event,people);
        List<Map<String,Object>> result=new ArrayList<>();
        for(Map<String,Object> r:store.rows("SELECT * FROM event_revisions WHERE event_id=? AND reason IS NOT NULL ORDER BY created_at",event)) {
            if(a.sees(person(people,text(r,"employee_id")))&&a.sees(person(people,text(revision(text(r,"replaces_revision")),"employee_id"))))
                result.add(view(r,root(event),true));
        }
        return map("items",result);
    }

    public Map<String,Object> correctionStep(Actor a,String key,String event,String rev,Map<String,Object> input,boolean review) {
        if(review) a.require("DEPT_REVIEWER"); else a.require("TEAM_ASSISTANT","DEPT_REVIEWER");
        String op=(review?"correction-review:":"correction-submit:")+rev;
        Map<String,Object> replay=store.replay(a,op,key,input);if(replay!=null)return replay;
        Map<String,Map<String,Object>> people=people(a);
        Map<String,Object> initial=revision(rev);
        if(!text(initial,"appeal_id").isBlank()) remote.get("workflow","/internal/v1/appeals/"+Remote.encode(text(initial,"appeal_id"))+"/correction-context",a.traceId());
        return store.write(a,op,key,input,()->{
            Map<String,Object> r=revision(rev),root=root(event);
            if(!event.equals(text(r,"event_id"))||text(r,"reason").isBlank()||!text(root,"active_revision").equals(text(r,"replaces_revision")))
                throw ApiError.conflict("VERSION_CONFLICT","原生效修订已经变化");
            Map<String,Object> old=revision(text(r,"replaces_revision"));
            Map<String,Object> p=person(people,text(r,"employee_id")),operson=person(people,text(old,"employee_id"));
            a.check(p);a.check(operson);version(input,integer(r,"version"));
            if(review) {
                if(!"SUBMITTED".equals(text(r,"status"))) throw ApiError.conflict("INVALID_STATE","仅已提交更正可审核");
                if(a.id().equals(text(r,"submitted_by"))) throw ApiError.denied();
                String decision=choice(input,"decision","APPROVE","REJECT"),comment=required(input,"comment");
                if(decision.equals("APPROVE")) {
                    validateEvent(object(text(r,"record_json")),p);
                    // Recorded and current bases can differ after a permanent employee transfer.
                    Set<List<String>> domains=new LinkedHashSet<>();
                    for(var source:List.of(old,r)) {
                        String month=text(source,"period_id");
                        domains.add(List.of(month,text(source,"base_id")));
                        domains.add(List.of(month,text(person(people,text(source,"employee_id")),"base_id")));
                    }
                    for(var domain:domains) advanceWatermark(domain.get(0),domain.get(1));
                    store.db.update("UPDATE events SET active_revision=?,current_revision=?,version=version+1 WHERE event_id=?",rev,rev,event);
                }
                store.db.update("UPDATE event_revisions SET status=?,reviewer_id=?,review_comment=?,reviewed_at=?,version=version+1 WHERE revision_id=?",
                    decision.equals("APPROVE")?"APPROVED":"REJECTED",a.id(),comment,store.now(),rev);
                saveReview(a,r,decision,comment);
            } else {
                if(!"DRAFT".equals(text(r,"status"))) throw ApiError.conflict("INVALID_STATE","仅更正草稿可提交");
                store.db.update("UPDATE event_revisions SET status='SUBMITTED',submitted_by=?,version=version+1 WHERE revision_id=?",a.id(),rev);
            }
            int before=integer(r,"version");
            store.audit(a,"EVENT_CORRECTION",rev,review?"REVIEW":"SUBMIT",before,before+1,p);
            return view(revision(rev),root(event),true);
        });
    }

    public Map<String,Object> reviewHistory(Actor a,String event) {
        get(a,event);
        Map<String,Map<String,Object>> people=people(a);
        List<Map<String,Object>> result=store.rows("SELECT * FROM event_reviews WHERE event_id=? ORDER BY reviewed_at",event)
            .stream().filter(r->a.sees(person(people,text(revision(text(r,"revision_id")),"employee_id")))).toList();
        return map("items",result);
    }

    public Map<String,Object> approvedCorrection(Actor a,String appeal) {
        a.requireService("workflow");
        Map<String,Object> r=store.optional("SELECT * FROM event_revisions WHERE appeal_id=? AND status='APPROVED'",appeal);
        if(r==null) return map("items",List.of());
        Map<String,Object> old=revision(text(r,"replaces_revision"));
        return map("items",List.of(map("revision_id",text(r,"revision_id"),"event_id",text(r,"event_id"),
            "status","APPROVED","employee_id",text(r,"employee_id"),
            "old_period_id",text(old,"period_id"),"new_period_id",text(r,"period_id"),
            "old_base_id",text(old,"base_id"),"new_base_id",text(r,"base_id"))));
    }

    void affect(Map<String,Object> rev,Map<String,Object> p) {
        advanceWatermark(text(rev,"period_id"),text(p,"base_id"));
    }

    void advanceWatermark(String period,String base) {
        for(Map<String,Object> guard:store.rows("SELECT waters_json FROM source_guards WHERE period_id=? AND state='HELD'",period))
            if(object(text(guard,"waters_json")).containsKey(base)) throw ApiError.conflict("SOURCE_BUSY","该期间基地正在发布，请稍后重试");
        store.db.update("INSERT INTO source_watermarks VALUES(?,?,1) ON DUPLICATE KEY UPDATE watermark=watermark+1",period,base);
    }
}
