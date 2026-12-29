package com.cabin.personnel.application.attendance;

import com.cabin.personnel.api.dto.CorrectionDto.*;
import com.cabin.personnel.api.exception.Problem;
import com.cabin.personnel.domain.policy.AttendancePolicy;
import com.cabin.personnel.infrastructure.client.WorkflowClient;
import com.cabin.personnel.infrastructure.security.Actor;
import java.security.*;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.*;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.stereotype.Service;
import org.springframework.transaction.*;
import org.springframework.transaction.support.TransactionTemplate;
import tools.jackson.databind.ObjectMapper;

@Service
public class Corrections {
    private final JdbcTemplate db;
    private final ObjectMapper json;
    private final WorkflowClient workflow;
    private final TransactionTemplate tx;
    public Corrections(JdbcTemplate db,ObjectMapper json,WorkflowClient workflow,PlatformTransactionManager manager) {
        this.db=db;
        this.json=json;
        this.workflow=workflow;
        tx=new TransactionTemplate(manager);
        tx.setIsolationLevel(TransactionDefinition.ISOLATION_READ_COMMITTED);
    }

    private record Source(String id,String employee,String period,String base,String team,long version,String active,Work work) {}
    private static Work work(ResultSet rs,int pos) throws SQLException {
        return new Work(rs.getInt(pos),rs.getInt(pos+1),rs.getInt(pos+2),rs.getInt(pos+3));
    }
    private static Problem missing() {return new Problem(404,"NOT_FOUND","未找到已生效考勤或对应更正");}
    private static Problem stale() {return new Problem(409,"VERSION_CONFLICT","考勤或修订已变化，请刷新后重试");}
    private static boolean assistant(Actor a) {return "TEAM_ASSISTANT".equals(a.role());}
    private static boolean reviewer(Actor a) {return "DEPT_REVIEWER".equals(a.role());}

    private Source source(Actor actor,String id,boolean lock) {
        if (!assistant(actor) && !reviewer(actor) && !"AUDITOR".equals(actor.role())) throw Problem.forbidden();
        if (lock) db.queryForList("""
            SELECT employee_id FROM employees WHERE employee_id=(SELECT employee_id FROM attendance WHERE attendance_id=?) FOR UPDATE
            """,id);
        Source s=db.query("""
            SELECT a.employee_id,a.period_id,e.base_id,e.team_id,a.version,a.active_revision_id,
                   r.duty_days,r.absence_days,r.flight_minutes,r.flight_count
            FROM attendance a JOIN employees e ON a.employee_id=e.employee_id
            JOIN attendance_revision r ON a.active_revision_id=r.revision_id
            WHERE a.attendance_id=? AND r.status='APPROVED'
            """+(lock?" FOR UPDATE":""),(rs,n)->new Source(id,rs.getString(1),rs.getString(2),
                rs.getString(3),rs.getString(4),rs.getLong(5),rs.getString(6),work(rs,7)),id)
            .stream().findFirst().orElseThrow(Corrections::missing);
        if (assistant(actor) && !s.team.equals(actor.team_id())) throw Problem.forbidden();
        return s;
    }

    private List<Entry> entries(Actor actor,Source s,String revision) {
        return db.query("""
            SELECT p.duty_days,p.absence_days,p.flight_minutes,p.flight_count,
                   r.duty_days,r.absence_days,r.flight_minutes,r.flight_count,r.*
            FROM attendance_revision r JOIN attendance_revision p ON p.revision_id=r.previous_revision_id
            WHERE r.attendance_id=? AND (? IS NULL OR r.revision_id=?) ORDER BY r.revision_no DESC
            """,(rs,n)->{
                String status=rs.getString("status"),creator=rs.getString("created_by"),previous=rs.getString("previous_revision_id");
                boolean own=actor.subject_id().equals(creator);
                var actions=new ArrayList<String>();
                if (assistant(actor) && own && "DRAFT".equals(status) && previous.equals(s.active)) actions.add("SUBMIT");
                if (reviewer(actor) && !own && "SUBMITTED".equals(status)) {
                    if (previous.equals(s.active)) actions.add("APPROVE");
                    actions.add("REJECT");
                }
                return new Entry(s.id,rs.getString("revision_id"),rs.getLong("revision_no"),previous,status,
                    rs.getLong("version"),work(rs,1),work(rs,5),rs.getString("reason"),rs.getString("appeal_id"),
                    creator,rs.getString("reviewed_by"),rs.getString("review_comment"),actions);
            },s.id,revision,revision);
    }
    private Entry find(Actor actor,Source s,String revision) {
        return entries(actor,s,revision).stream().findFirst().orElseThrow(Corrections::missing);
    }
    public Listing list(Actor actor,String id) {
        return new Listing(assistant(actor),entries(actor,source(actor,id,false),null));
    }
    public Entry get(Actor actor,String id) {
        var attendance=db.queryForList("SELECT attendance_id FROM attendance_revision WHERE revision_id=?",String.class,id)
            .stream().findFirst().orElseThrow(Corrections::missing);
        return find(actor,source(actor,attendance,false),id);
    }

    public List<Approved> approvedForAppeal(String appealId) {
        if (!appealId.matches(com.cabin.personnel.api.dto.Directory.ID)) throw Problem.invalid("无效的申诉编号");
        return db.query("""
            SELECT r.revision_id,a.employee_id,a.period_id,COALESCE(r.source_base_id,e.base_id) AS source_base
            FROM attendance_revision r JOIN attendance a ON a.attendance_id=r.attendance_id
            JOIN employees e ON e.employee_id=a.employee_id
            WHERE r.appeal_id=? AND r.status='APPROVED'
            ORDER BY r.reviewed_at DESC,r.revision_no DESC,r.revision_id LIMIT 1
            """,(rs,n)->new Approved(rs.getString(1),rs.getString(2),rs.getString(3),rs.getString(3),
                rs.getString(4),rs.getString(4),"APPROVED"),appealId);
    }

    public Entry create(Actor a,Draft d,String key,String trace) {
        if (!assistant(a)) throw Problem.forbidden();
        var initial=source(a,d.attendance_id(),false);
        return execute(a,initial,key,"CREATE",d,trace,d.appeal_id(),initial.active,s->{
            if (s.version!=d.expected_version() || !s.active.equals(initial.active)) throw stale();
            Work w=d.work();
            if (w.equals(s.work)) throw Problem.invalid("更正内容与当前考勤一致");
            if (w.duty_days()+w.absence_days()>AttendancePolicy.period(s.period).days())
                throw Problem.invalid("工作日和缺勤日之和超出考核周期");
            String revision=UUID.randomUUID().toString();
            long no=db.queryForObject("SELECT MAX(revision_no)+1 FROM attendance_revision WHERE attendance_id=?",Long.class,s.id);
            db.update("""
                INSERT INTO attendance_revision(revision_id,attendance_id,revision_no,previous_revision_id,
                    duty_days,absence_days,flight_minutes,flight_count,reason,appeal_id,created_by)
                VALUES(?,?,?,?,?,?,?,?,?,?,?)
                """,revision,s.id,no,s.active,w.duty_days(),w.absence_days(),w.flight_minutes(),w.flight_count(),
                d.reason().strip(),d.appeal_id(),a.subject_id());
            return find(a,s,revision);
        });
    }

    public Entry change(Actor a,String id,Decision d,boolean review,String key,String trace) {
        if (review?!reviewer(a):!assistant(a)) throw Problem.forbidden();
        if (review && (d.decision()==null || d.comment()==null || d.comment().isBlank()))
            throw Problem.invalid("审核须填写决定和意见");
        if (!review && (d.decision()!=null || d.comment()!=null)) throw Problem.invalid("提交时不能附带审核信息");
        Entry initial=get(a,id);
        if (review==a.subject_id().equals(initial.created_by())) throw Problem.forbidden();
        var src=source(a,initial.attendance_id(),false);
        String action=review?d.decision():"SUBMIT";
        return execute(a,src,key,review?"REVIEW":"SUBMIT",List.of(id,d),trace,
            action.equals("REJECT")?null:initial.appeal_id(),initial.previous_revision_id(),s->{
            var old=find(a,s,id);
            if (old.version()!=d.expected_version()) throw stale();
            if (!"REJECT".equals(action) && !s.active.equals(old.previous_revision_id()))
                throw new Problem(409,"SOURCE_STALE","原考勤已被其他修订替代");
            if (!old.actions().contains(action)) throw new Problem(409,"INVALID_STATE","当前状态不允许此操作");
            if ("APPROVE".equals(action)) {
                int changed=db.update("""
                    UPDATE scope_guard SET source_version=source_version+1
                    WHERE base_id=? AND period_id=? AND command_id IS NULL
                    """,s.base,s.period);
                if (changed!=1) throw new Problem(409,"SOURCE_BUSY","来源受保护或水位缺失，请稍后重试");
                if (db.update("""
                    UPDATE attendance SET active_revision_id=?,version=version+1
                    WHERE attendance_id=? AND active_revision_id=? AND version=?
                    """,id,s.id,s.active,s.version)!=1) throw stale();
            }
            if (review) db.update("""
                UPDATE attendance_revision SET status=?,reviewed_by=?,reviewed_at=UTC_TIMESTAMP(6),source_base_id=?,
                    review_comment=?,version=version+1 WHERE revision_id=?
                ""","APPROVE".equals(action)?"APPROVED":"REJECTED",a.subject_id(),s.base,d.comment().strip(),id);
            else db.update("UPDATE attendance_revision SET status='SUBMITTED',version=version+1 WHERE revision_id=?",id);
            return find(a,s,id);
        });
    }

    private Entry execute(Actor actor,Source initial,String key,String op,Object body,String trace,
                          String appeal,String previous,java.util.function.Function<Source,Entry> job) {
        if (!key.matches("[!-~]{1,128}")) throw Problem.invalid("无效的幂等键");
        String hash;
        try {
            hash=HexFormat.of().formatHex(MessageDigest.getInstance("SHA-256").digest(json.writeValueAsBytes(List.of(actor,body))));
        } catch (NoSuchAlgorithmException ex) {throw new IllegalStateException(ex);}
        String operation="CORRECTION_"+op;
        Object[] args={actor.subject_id(),operation,key};
        String where=" WHERE subject_id=? AND operation=? AND idempotency_key=?";
        // 流程回查在事务外，已成功请求可在流程状态推进后重放。
        if (appeal!=null && db.queryForList("SELECT 1 FROM idempotency_record"+where+" AND status='SUCCEEDED'",args).isEmpty())
            workflow.authorize(appeal,initial.id,initial.employee,initial.period,initial.base,previous,trace);
        return tx.execute(t->{
            Source s=source(actor,initial.id,true);
            db.update("""
                INSERT INTO idempotency_record(subject_id,operation,idempotency_key,request_hash,status)
                VALUES(?,?,?,?,'IN_PROGRESS') ON DUPLICATE KEY UPDATE status=status
                """,actor.subject_id(),operation,key,hash);
            var saved=db.queryForMap("SELECT request_hash,response_body FROM idempotency_record"+where+" FOR UPDATE",args);
            if (!hash.equals(saved.get("request_hash"))) throw new Problem(409,"IDEMPOTENCY_CONFLICT","幂等键与原操作不匹配");
            if (saved.get("response_body")!=null) return json.readValue(saved.get("response_body").toString(),Entry.class);
            if (appeal!=null && !initial.base.equals(s.base)) throw stale();
            Entry result=job.apply(s);
            String response=json.writeValueAsString(result);
            db.update("UPDATE idempotency_record SET status='SUCCEEDED',response_status=?,resource_id=?,response_body=?"+where,
                op.equals("CREATE")?201:200,result.revision_id(),response,actor.subject_id(),operation,key);
            db.update("""
                INSERT INTO audit_log(audit_id,actor_id,actor_kind,action,resource_type,resource_id,base_id,
                    team_id,before_data,after_data,trace_id) VALUES(?,?,'USER',?,'ATTENDANCE_REVISION',?,?,?,?,
                    JSON_SET(CAST(? AS JSON),'$.role',?),?)
                """,UUID.randomUUID().toString(),actor.subject_id(),"CORRECTION_"+result.status(),result.revision_id(),
                s.base,s.team,json.writeValueAsString(s),response,actor.role(),trace);
            return result;
        });
    }
}
