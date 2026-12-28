package com.cabin.personnel.application.assignment;

import com.cabin.personnel.api.dto.AssignmentDto.*;
import com.cabin.personnel.api.exception.Problem;
import com.cabin.personnel.infrastructure.security.Actor;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.*;
import tools.jackson.databind.ObjectMapper;
import java.security.*;
import java.time.*;
import java.util.*;
import java.util.function.Supplier;
import static com.cabin.personnel.domain.policy.AssignmentPolicy.*;

@Service
@Transactional(isolation=Isolation.READ_COMMITTED)
public class AssignmentCommands {
    private final AssignmentQuery query;
    private final JdbcTemplate db;
    private final ObjectMapper json;
    public AssignmentCommands(AssignmentQuery query,JdbcTemplate db,ObjectMapper json) {
        this.query=query;this.db=db;this.json=json;
    }

    private record Person(String base,String team,String status,LocalDate hire) {}

    private Person lock(Actor actor,String employee) {
        // 同一员工的派驻变更按员工行串行，READ_COMMITTED 使等待后复查可见刚批准的记录。
        var p=db.query("SELECT base_id,team_id,status,hire_date FROM employees WHERE employee_id=? FOR UPDATE",
            (r,n)->new Person(r.getString(1),r.getString(2),r.getString(3),r.getObject(4,LocalDate.class)),employee)
            .stream().findFirst().orElseThrow(Problem::forbidden);
        if (!actor.assignmentWriter() || !p.team.equals(actor.team_id())) throw Problem.forbidden();
        return p;
    }

    private void check(Person p,String employee,String home,String dest,LocalDateTime start,LocalDateTime end) {
        interval(start,end);
        if (!"ACTIVE".equals(p.status)) throw new Problem(422,"INACTIVE_EMPLOYEE","停用员工不能办理派驻");
        if (!p.base.equals(home) || home.equals(dest)) throw Problem.invalid("原属基地须与档案相同，目的基地须与原属基地不同");
        if (db.queryForObject("SELECT COUNT(*) FROM organizations WHERE org_id=? AND org_type='BASE'",Integer.class,dest)!=1)
            throw Problem.invalid("目的基地不存在");
        if (start.plusHours(8).toLocalDate().isBefore(p.hire)) throw Problem.invalid("开始时间早于入职日期");
        var conflicts=query.overlaps(employee,start,end);
        if (!conflicts.isEmpty()) throw new Problem(409,"OVERLAP","与已生效派驻时间重叠",conflicts);
    }

    public Entry create(Actor actor,String key,String trace,Create input) {
        if (!"TEAM_ASSISTANT".equals(actor.role())) throw Problem.forbidden();
        if (input.expected_version()!=null && input.expected_version()!=0) throw Problem.invalid("新增派驻版本应为 0");
        var p=lock(actor,input.employee_id());
        return once(actor,key,"CREATE",input,()->{
            var start=utc(input.start_at());var end=utc(input.end_at());
            check(p,input.employee_id(),input.home_base_id(),input.destination_base_id(),start,end);
            String id=input.assignment_id()==null?UUID.randomUUID().toString():input.assignment_id();
            db.update("""
                INSERT INTO assignments(assignment_id,employee_id,home_base_id,destination_base_id,position_code,
                                        start_at,end_at,status,submitter_id)
                VALUES(?,?,?,?,?,?,?,'DRAFT',?)
                """,id,input.employee_id(),p.base,input.destination_base_id(),input.position_code(),start,end,actor.subject_id());
            var result=query.find(actor,id);
            audit(actor,trace,"CREATE",p.team,null,result);
            return result;
        });
    }

    public Entry transition(Actor actor,String key,String trace,String id,String action,Command input) {
        var first=query.find(actor,id);
        var p=lock(actor,first.employee_id());
        boolean review=action.equals("APPROVE")||action.equals("REJECT");
        if (review && (!"TEAM_LEADER".equals(actor.role()) || actor.subject_id().equals(first.submitter_id())))
            throw Problem.forbidden();
        if (action.equals("SUBMIT") && !"TEAM_ASSISTANT".equals(actor.role())) throw Problem.forbidden();
        return once(actor,key,review?"REVIEW":action,List.of(id,action,input),()->{
            var old=query.find(actor,id);
            if (old.version()!=input.expected_version()) throw new Problem(409,"VERSION_CONFLICT","派驻已变更，请刷新");
            String next=switch(action) {
                case "SUBMIT" -> "SUBMITTED";
                case "APPROVE" -> "APPROVED";
                case "REJECT" -> "REJECTED";
                case "CANCEL" -> "CANCELLED";
                default -> throw Problem.invalid("未知操作");
            };
            if (!actions(actor,old).contains(action)) {
                if (Set.of("CANCELLED","REJECTED").contains(old.status()) ||
                    (review && !"SUBMITTED".equals(old.status())) ||
                    (action.equals("SUBMIT") && !"DRAFT".equals(old.status())))
                    throw new Problem(409,"INVALID_STATE","当前状态不允许此操作");
                throw Problem.forbidden();
            }
            if (action.equals("SUBMIT")||action.equals("APPROVE"))
                check(p,old.employee_id(),old.home_base_id(),old.destination_base_id(),utc(old.start_at()),utc(old.end_at()));
            int changed=db.update("""
                UPDATE assignments SET status=?,version=version+1
                WHERE assignment_id=? AND status=? AND version=?
                """,next,id,old.status(),old.version());
            if (changed!=1) throw new Problem(409,"VERSION_CONFLICT","派驻已变更，请刷新");
            db.update("""
                INSERT INTO assignment_reviews(review_id,assignment_id,actor_id,action,from_status,to_status,
                    comment,expected_version,reviewed_at,trace_id) VALUES(?,?,?,?,?,?,?,?,UTC_TIMESTAMP(6),?)
                """,UUID.randomUUID().toString(),id,actor.subject_id(),action,old.status(),next,
                input.comment(),old.version(),trace);
            var result=query.find(actor,id);
            audit(actor,trace,action,p.team,old,result);
            return result;
        });
    }

    private void audit(Actor actor,String trace,String action,String team,Entry before,Entry after) {
        db.update("""
            INSERT INTO audit_log(audit_id,actor_id,actor_kind,action,resource_type,resource_id,base_id,
                team_id,before_data,after_data,trace_id) VALUES(?,?,'USER',?,'ASSIGNMENT',?,?,?,?,?,?)
            """,UUID.randomUUID().toString(),actor.subject_id(),"ASSIGNMENT_"+action,after.assignment_id(),
            after.home_base_id(),team,before==null?null:json.writeValueAsString(before),
            json.writeValueAsString(Map.of("role",actor.role(),"assignment",after)),trace);
    }

    private Entry once(Actor actor,String key,String operation,Object request,Supplier<Entry> job) {
        if (!key.matches("[!-~]{1,128}")) throw Problem.invalid("无效的幂等键");
        String hash;
        try {
            hash=HexFormat.of().formatHex(MessageDigest.getInstance("SHA-256").digest(
                json.writeValueAsBytes(List.of(actor.role(),actor.team_id(),request))));
        } catch (NoSuchAlgorithmException ex) {throw new IllegalStateException(ex);}
        String op="ASSIGNMENT_"+operation;
        db.update("""
            INSERT INTO idempotency_record(subject_id,operation,idempotency_key,request_hash,status)
            VALUES(?,?,?,?,'IN_PROGRESS') ON DUPLICATE KEY UPDATE status=status
            """,actor.subject_id(),op,key,hash);
        String where=" WHERE subject_id=? AND operation=? AND idempotency_key=?";
        var saved=db.queryForMap("SELECT request_hash,response_body FROM idempotency_record"+where+" FOR UPDATE",
            actor.subject_id(),op,key);
        if (!hash.equals(saved.get("request_hash"))) throw new Problem(409,"IDEMPOTENCY_CONFLICT","幂等键与原操作不匹配");
        if (saved.get("response_body")!=null) return json.readValue(saved.get("response_body").toString(),Entry.class);
        Entry result=job.get();
        db.update("UPDATE idempotency_record SET status='SUCCEEDED',response_status=?,resource_id=?,response_body=?"+where,
            operation.equals("CREATE")?201:200,result.assignment_id(),json.writeValueAsString(result),actor.subject_id(),op,key);
        return result;
    }
}
