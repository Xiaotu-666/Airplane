package com.cabin.personnel.application.employee;

import com.cabin.personnel.api.dto.Directory.*;
import com.cabin.personnel.api.exception.Problem;
import com.cabin.personnel.domain.entity.*;
import com.cabin.personnel.infrastructure.repository.*;
import com.cabin.personnel.infrastructure.security.Actor;
import java.security.*;
import java.util.*;
import java.util.function.Supplier;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import tools.jackson.databind.ObjectMapper;

@Service
@Transactional
public class DirectoryCommands {
    private final Employees employees;
    private final Organizations organizations;
    private final JdbcTemplate db;
    private final ObjectMapper json;

    public DirectoryCommands(Employees employees,Organizations organizations,JdbcTemplate db,ObjectMapper json) {
        this.employees=employees;
        this.organizations=organizations;
        this.db=db;
        this.json=json;
    }

    private Organization requireOrg(String id,String type) {
        if (id==null) throw Problem.invalid("缺少上级组织");
        return organizations.findById(id).filter(o -> type.equals(o.orgType))
            .orElseThrow(() -> Problem.invalid("组织不存在或类型不匹配"));
    }

    public Org create(Actor actor,String key,String trace,Org input) {
        return execute(actor,key,"CREATE_ORG",input.org_id(),input,Org.class,201,() -> {
            if (organizations.existsById(input.org_id()))
                throw new Problem(409,"DUPLICATE_ORG","组织编号已存在");
            switch (input.org_type()) {
                case "COMPANY" -> {
                    if (input.parent_id()!=null) throw Problem.invalid("公司不能有上级组织");
                }
                case "BASE" -> requireOrg(input.parent_id(),"COMPANY");
                case "TEAM" -> requireOrg(input.parent_id(),"BASE");
                default -> throw Problem.invalid("未知组织类型");
            }
            var o=new Organization();
            o.orgId=input.org_id();
            o.parentId=input.parent_id();
            o.orgType=input.org_type();
            o.orgName=input.org_name().strip();
            var after=new Org(organizations.saveAndFlush(o));
            audit(actor,trace,"CREATE_ORG","ORGANIZATION",o.orgId,
                "BASE".equals(o.orgType)?o.orgId:o.parentId,"TEAM".equals(o.orgType)?o.orgId:null,null,after);
            return after;
        });
    }

    public Staff save(Actor actor,String key,String trace,String pathId,Edit input) {
        boolean create=pathId==null;
        if (!create && !pathId.equals(input.employee_id())) throw Problem.invalid("员工编号不可修改");
        if (create != (input.expected_version()==null)) throw Problem.invalid("仅修改时必须提供 expected_version");
        String action=create?"CREATE_EMPLOYEE":"UPDATE_EMPLOYEE";
        return execute(actor,key,action,input.employee_id(),input,Staff.class,create?201:200,() -> {
            var found=employees.findById(input.employee_id());
            if (create && found.isPresent()) throw new Problem(409,"DUPLICATE_EMPLOYEE","员工编号已使用");
            var e=create?new Employee():found.orElseThrow(() ->
                new Problem(404,"UNKNOWN_EMPLOYEE","找不到员工"));
            if (!create && !e.version.equals(input.expected_version())) throw Problem.stale();
            requireOrg(input.base_id(),"BASE");
            if (!input.base_id().equals(requireOrg(input.team_id(),"TEAM").parentId))
                throw Problem.invalid("乘务队不属于所选基地");
            Staff before=create?null:new Staff(e);
            var bases=new TreeSet<String>();
            if (!create) bases.add(e.baseId);
            bases.add(input.base_id());
            e.employeeId=input.employee_id();
            e.displayName=input.display_name().strip();
            e.baseId=input.base_id();
            e.teamId=input.team_id();
            e.qualification=input.qualification();
            e.hireDate=input.hire_date();
            e.status=input.status();
            if (!create && before.equals(new Staff(e))) return before;
            // 档案暂未按生效日期拆分，保守地保护新旧基地所有已登记月份。
            for (String base:bases) {
                // 新基地首次维护员工时补齐发放版的月份水位，避免该基地的来源变更丢失。
                var periods=db.queryForList("SELECT period_id FROM scope_guard WHERE base_id=?",String.class,base);
                for (String period:com.cabin.personnel.domain.policy.AttendancePolicy.MONTHS) {
                    if (!periods.contains(period)) db.update("""
                        INSERT INTO scope_guard(base_id,period_id) VALUES(?,?)
                        ON DUPLICATE KEY UPDATE source_version=scope_guard.source_version
                        """,base,period);
                }
                var locks=db.queryForList("""
                    SELECT command_id FROM scope_guard WHERE base_id=? ORDER BY period_id FOR UPDATE
                    """,String.class,base);
                if (locks.stream().anyMatch(Objects::nonNull))
                    throw new Problem(409,"PUBLICATION_LOCKED","相关基地正在公示处理，请稍后重试");
                db.update("UPDATE scope_guard SET source_version=source_version+1 WHERE base_id=?",base);
            }
            var after=new Staff(employees.saveAndFlush(e));
            audit(actor,trace,action,"EMPLOYEE",e.employeeId,e.baseId,e.teamId,before,after);
            return after;
        });
    }

    private void audit(Actor actor,String trace,String action,String type,String id,String base,String team,
                       Object before,Object after) {
        db.update("""
            INSERT INTO audit_log(audit_id,actor_id,actor_kind,action,resource_type,resource_id,
                                  base_id,team_id,before_data,after_data,trace_id)
            VALUES(?,?,'USER',?,?,?,?,?,?,?,?)
            """,UUID.randomUUID().toString(),actor.subject_id(),action,type,id,base,team,
            before==null?null:json.writeValueAsString(before),json.writeValueAsString(after),trace);
    }

    private static String digest(byte[] bytes) {
        try {
            return HexFormat.of().formatHex(MessageDigest.getInstance("SHA-256").digest(bytes));
        } catch (NoSuchAlgorithmException ex) { throw new IllegalStateException(ex); }
    }

    private <T> T execute(Actor actor,String key,String action,String id,Object request,Class<T> type,
                          int status,Supplier<T> operation) {
        if (!actor.writable()) throw Problem.forbidden();
        if (key==null || !key.matches("[!-~]{1,128}")) throw Problem.invalid("需要有效的 Idempotency-Key");
        String hash=digest(json.writeValueAsBytes(request));
        String user=actor.subject_id();
        db.update("""
            INSERT INTO idempotency_record(subject_id,operation,idempotency_key,request_hash,status)
            VALUES(?,?,?,?,'IN_PROGRESS') ON DUPLICATE KEY UPDATE status=status
            """,user,action,key,hash);
        String where=" WHERE subject_id=? AND operation=? AND idempotency_key=?";
        var row=db.queryForMap("SELECT request_hash,response_body FROM idempotency_record"+where+
            " FOR UPDATE",user,action,key);
        if (!hash.equals(row.get("request_hash")))
            throw new Problem(409,"IDEMPOTENCY_CONFLICT","本次请求内容与原请求不同，请更换幂等键");
        if (row.get("response_body")!=null) return json.readValue(row.get("response_body").toString(),type);
        var result=operation.get();
        db.update("""
            UPDATE idempotency_record SET status='SUCCEEDED',response_status=?,resource_id=?,response_body=?
            """+where,status,id,json.writeValueAsString(result),user,action,key);
        return result;
    }
}
