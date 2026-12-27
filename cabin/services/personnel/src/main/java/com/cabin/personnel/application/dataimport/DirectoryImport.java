package com.cabin.personnel.application.dataimport;

import com.cabin.personnel.api.dto.Directory;
import com.cabin.personnel.api.exception.Problem;
import com.cabin.personnel.application.dataimport.DirectoryCsv.Row;
import com.cabin.personnel.application.employee.EmployeeWatermarks;
import com.cabin.personnel.infrastructure.security.Actor;
import java.time.*;
import java.util.*;
import java.util.regex.Pattern;
import org.springframework.jdbc.core.*;
import org.springframework.stereotype.Component;
import static com.cabin.personnel.domain.policy.AssignmentPolicy.*;

@Component
public class DirectoryImport {
    private final JdbcTemplate db;
    private final EmployeeWatermarks marks;
    private static final Pattern ID=Pattern.compile(Directory.ID);
    private static final Pattern QUALIFICATION=Pattern.compile(Directory.QUALIFICATION);
    private record Org(String type,String parent) {}
    private record Person(String team,String base,String status,LocalDate hire) {}
    private record Slot(LocalDateTime start,LocalDateTime end) {}

    public DirectoryImport(JdbcTemplate db,EmployeeWatermarks marks) {this.db=db;this.marks=marks;}

    private static String params(Collection<String> ids) {
        return String.join(",",Collections.nCopies(ids.size(),"?"));
    }
    private static List<String> ids(DirectoryCsv csv,String field) {
        return csv.rows.stream().map(r->r.get(field)).filter(v->ID.matcher(v).matches()).distinct().sorted().toList();
    }

    public ImportPlan prepare(String resource,Actor actor,byte[] bytes,boolean commit) {
        boolean staff=resource.equals("employees");
        var csv=new DirectoryCsv(bytes,staff);
        var employeeIds=ids(csv,"employee_id");
        var teams=staff?ids(csv,"team_id"):List.<String>of();
        if (staff && !actor.writable() && teams.stream().anyMatch(t->!t.equals(actor.team_id())))
            throw Problem.forbidden();
        // 按队号锁定本批员工的所属队，串行化同一文件换键并发提交。
        if (staff && commit && !teams.isEmpty()) db.queryForList(
            "SELECT org_id FROM organizations WHERE org_id IN ("+params(teams)+") ORDER BY org_id FOR UPDATE",
            String.class,teams.toArray());

        var people=new HashMap<String,Person>();
        if (!employeeIds.isEmpty()) db.query("""
            SELECT employee_id,team_id,base_id,status,hire_date FROM employees WHERE employee_id IN (
            """+params(employeeIds)+") ORDER BY employee_id"+(!staff&&commit?" FOR UPDATE":""),
            (RowCallbackHandler)r->people.put(r.getString(1),new Person(r.getString(2),r.getString(3),
                r.getString(4),r.getObject(5,LocalDate.class))),employeeIds.toArray());
        if (!actor.writable()) {
            for (String id:employeeIds) {
                Person p=people.get(id);
                if ((!staff && p==null) || (p!=null && !actor.team_id().equals(p.team))) throw Problem.forbidden();
            }
        }
        return new ImportPlan(csv.total,csv.rows,csv.errors,()->{
            var orgs=new HashMap<String,Org>();
            db.query("SELECT org_id,org_type,parent_id FROM organizations",
                (RowCallbackHandler)r->orgs.put(r.getString(1),new Org(r.getString(2),r.getString(3))));
            if (staff) validateEmployees(csv,orgs,people);
            else validateAssignments(csv,orgs,people,employeeIds);
        },()->{
            if (staff) saveEmployees(csv.rows);
            else saveAssignments(csv.rows,actor);
        });
    }

    private void validateEmployees(DirectoryCsv csv,Map<String,Org> orgs,Map<String,Person> people) {
        var seen=new HashSet<String>();
        for (var row:csv.rows) {
            int n=row.row_number();
            String id=row.get("employee_id"),name=row.get("display_name"),base=row.get("base_id"),team=row.get("team_id");
            if (!ID.matcher(id).matches()) csv.error(n,"employee_id","INVALID_ID","请输入有效员工编号");
            else if (!seen.add(id)||people.containsKey(id)) csv.error(n,"employee_id","DUPLICATE_EMPLOYEE","员工编号重复或已使用");
            if (name.isBlank()||name.length()>300||name.chars().anyMatch(Character::isISOControl))
                csv.error(n,"display_name","INVALID_NAME","姓名须为 1 至 300 个可显示字符");
            if (!orgs.containsKey(base)||!"BASE".equals(orgs.get(base).type))
                csv.error(n,"base_id","UNKNOWN_BASE","基地无效");
            if (!orgs.containsKey(team)||!"TEAM".equals(orgs.get(team).type))
                csv.error(n,"team_id","UNKNOWN_TEAM","乘务队无效");
            else if (!base.equals(orgs.get(team).parent))
                csv.error(n,"team_id","TEAM_BASE_MISMATCH","乘务队不属于该基地");
            if (!QUALIFICATION.matcher(row.get("qualification")).matches())
                csv.error(n,"qualification","INVALID_QUALIFICATION","员工资格无效");
            if (!row.get("status").matches(Directory.STATUS))
                csv.error(n,"status","INVALID_STATUS","状态必须为 ACTIVE 或 INACTIVE");
            String hire=row.get("hire_date");
            try {
                if (hire.length()!=10 || LocalDate.parse(hire).getYear()<1000)
                    csv.error(n,"hire_date","INVALID_DATE","入职日期须为 YYYY-MM-DD");
            } catch (DateTimeException ex) {csv.error(n,"hire_date","INVALID_DATE","入职日期不存在");}
        }
    }

    private void validateAssignments(DirectoryCsv csv,Map<String,Org> orgs,Map<String,Person> people,List<String> ids) {
        var keys=ids(csv,"assignment_id");
        Set<String> seen=new HashSet<>();
        if (!keys.isEmpty()) seen.addAll(db.queryForList(
            "SELECT assignment_id FROM assignments WHERE assignment_id IN ("+params(keys)+")",String.class,keys.toArray()));
        Map<String,NavigableMap<LocalDateTime,LocalDateTime>> occupied=new HashMap<>();
        Map<String,Set<Slot>> pending=new HashMap<>();
        if (!ids.isEmpty()) db.query("""
            SELECT employee_id,start_at,end_at,status FROM assignments
            WHERE status IN ('APPROVED','SUBMITTED','DRAFT') AND employee_id IN (
            """+params(ids)+")",(RowCallbackHandler)r->{
                String emp=r.getString(1);
                var start=r.getObject(2,LocalDateTime.class);
                var end=r.getObject(3,LocalDateTime.class);
                if ("APPROVED".equals(r.getString(4))) occupied.computeIfAbsent(emp,k->new TreeMap<>()).put(start,end);
                else pending.computeIfAbsent(emp,k->new HashSet<>()).add(new Slot(start,end));
            },ids.toArray());

        for (var row:csv.rows) {
            int n=row.row_number();
            String key=row.get("assignment_id"),emp=row.get("employee_id");
            String home=row.get("home_base_id"),dest=row.get("destination_base_id");
            Person p=people.get(emp);
            if (!ID.matcher(key).matches()) csv.error(n,"assignment_id","INVALID_ID","派驻编号无效");
            else if (!seen.add(key)) csv.error(n,"assignment_id","DUPLICATE_ASSIGNMENT","派驻编号重复");
            if (p==null) csv.error(n,"employee_id","UNKNOWN_EMPLOYEE","员工不存在");
            else if (!"ACTIVE".equals(p.status)) csv.error(n,"employee_id","INACTIVE_EMPLOYEE","员工已停用");
            else if (!home.equals(p.base)) csv.error(n,"home_base_id","HOME_MISMATCH","原属基地与档案不符");
            if (!orgs.containsKey(dest)||!"BASE".equals(orgs.get(dest).type)||home.equals(dest))
                csv.error(n,"destination_base_id","INVALID_DESTINATION","目的基地须为其他有效基地");
            if (!QUALIFICATION.matcher(row.get("position_code")).matches())
                csv.error(n,"position_code","INVALID_POSITION","派驻岗位无效");
            if (!"DRAFT".equals(row.get("status")))
                csv.error(n,"status","INVALID_STATUS","在线新增派驻只能导入 DRAFT 草稿");
            var start=timestamp(csv,row,"start_at");
            var end=timestamp(csv,row,"end_at");
            if (start==null||end==null) continue;
            if (start.isAfter(end)) {csv.error(n,"end_at","INVALID_RANGE","结束早于开始");continue;}
            if (p!=null && start.plusHours(8).toLocalDate().isBefore(p.hire))
                csv.error(n,"start_at","BEFORE_HIRE","派驻早于入职");
            var ranges=occupied.computeIfAbsent(emp,k->new TreeMap<>());
            var prior=ranges.floorEntry(end);
            if (prior!=null&&!prior.getValue().isBefore(start))
                csv.error(n,"start_at","OVERLAP","与已生效或本批次派驻闭区间重叠");
            else if (pending.getOrDefault(emp,Set.of()).contains(new Slot(start,end)))
                csv.error(n,"start_at","DUPLICATE_ASSIGNMENT","相同时间段已有草稿或待审派驻");
            else ranges.put(start,end);
        }
    }

    private LocalDateTime timestamp(DirectoryCsv csv,Row row,String field) {
        try {return utc(row.get(field));}
        catch (Problem ex) {csv.error(row.row_number(),field,"INVALID_DATE",ex.getMessage());return null;}
    }

    private void saveEmployees(List<Row> rows) {
        SortedSet<String> bases=new TreeSet<>();
        rows.forEach(r->bases.add(r.get("base_id")));
        marks.advance(bases);
        db.batchUpdate("""
            INSERT INTO employees(employee_id,display_name,base_id,team_id,qualification,hire_date,status)
            VALUES(?,?,?,?,?,?,?)
            """,rows,500,(s,r)->{
                s.setString(1,r.get("employee_id"));s.setString(2,r.get("display_name").strip());
                s.setString(3,r.get("base_id"));s.setString(4,r.get("team_id"));s.setString(5,r.get("qualification"));
                s.setObject(6,LocalDate.parse(r.get("hire_date")));s.setString(7,r.get("status"));
            });
    }

    private void saveAssignments(List<Row> rows,Actor actor) {
        if (!"TEAM_ASSISTANT".equals(actor.role())) throw Problem.forbidden();
        db.batchUpdate("""
            INSERT INTO assignments(assignment_id,employee_id,home_base_id,destination_base_id,position_code,
                start_at,end_at,status,submitter_id,source_kind) VALUES(?,?,?,?,?,?,?,'DRAFT',?,'ONLINE')
            """,rows,500,(s,r)->{
                s.setString(1,r.get("assignment_id"));s.setString(2,r.get("employee_id"));
                s.setString(3,r.get("home_base_id"));s.setString(4,r.get("destination_base_id"));
                s.setString(5,r.get("position_code"));s.setObject(6,utc(r.get("start_at")));
                s.setObject(7,utc(r.get("end_at")));s.setString(8,actor.subject_id());
            });
    }
}
