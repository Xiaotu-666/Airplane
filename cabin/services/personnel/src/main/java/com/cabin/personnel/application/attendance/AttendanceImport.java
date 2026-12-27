package com.cabin.personnel.application.attendance;

import com.cabin.personnel.api.dto.AttendanceDto.*;
import com.cabin.personnel.api.exception.Problem;
import com.cabin.personnel.domain.policy.AttendancePolicy;
import com.cabin.personnel.infrastructure.security.Actor;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.jdbc.core.RowCallbackHandler;
import org.springframework.stereotype.Service;
import com.cabin.personnel.application.dataimport.ImportPlan;
import java.util.*;
import java.time.LocalDate;

@Service
public class AttendanceImport {
    private final JdbcTemplate db;
    public AttendanceImport(JdbcTemplate db) { this.db=db; }

    private record Person(String base,String team,String status,LocalDate hired) {}
    private record Scope(String base,String period) {}

    public ImportPlan prepare(Actor actor,byte[] bytes,boolean commit) {
        if (!actor.canImport()) throw Problem.forbidden();
        var csv=new AttendanceCsv(bytes);
        var people=loadPeople(csv,commit);
        if (!actor.writable()) {
            for (var row:csv.rows) {
                var person=people.get(row.employee_id());
                if (person==null || !actor.team_id().equals(person.team)) throw Problem.forbidden();
            }
        }
        return new ImportPlan(csv.total,csv.rows,csv.errors,()->validate(csv,people),
            ()->write(csv.rows,people,actor.subject_id()));
    }

    private Map<String,Person> loadPeople(AttendanceCsv csv,boolean lock) {
        Map<String,Person> people=new HashMap<>();
        var ids=csv.rows.stream().map(Row::employee_id).distinct().sorted().toList();
        if (ids.isEmpty()) return people;
        String params=String.join(",",Collections.nCopies(ids.size(),"?"));
        db.query("SELECT employee_id,base_id,team_id,status,hire_date FROM employees WHERE employee_id IN ("+
            params+") ORDER BY employee_id"+(lock?" FOR UPDATE":""),
            (RowCallbackHandler) rs -> people.put(rs.getString(1),new Person(rs.getString(2),rs.getString(3),
                rs.getString(4),rs.getDate(5).toLocalDate())),ids.toArray());
        return people;
    }

    private void validate(AttendanceCsv csv,Map<String,Person> people) {
        if (csv.rows.isEmpty()) return;
        var ids=new HashSet<String>();
        var pairs=new HashSet<String>();
        var values=new ArrayList<Object>();
        for (var row:csv.rows) values.add(row.attendance_id());
        String marks=String.join(",",Collections.nCopies(values.size(),"?"));
        for (var row:csv.rows) { values.add(row.employee_id()); values.add(row.period_id()); }
        String keys=String.join(",",Collections.nCopies(csv.rows.size(),"(?,?)"));
        db.query("SELECT attendance_id,employee_id,period_id FROM attendance WHERE attendance_id IN ("+
            marks+") OR (employee_id,period_id) IN ("+keys+")",(RowCallbackHandler) rs -> {
                ids.add(rs.getString(1));
                pairs.add(rs.getString(2)+"/"+rs.getString(3));
            },values.toArray());
        for (var row:csv.rows) {
            Person person=people.get(row.employee_id());
            int n=row.row_number();
            if (person==null) csv.error(n,"employee_id","UNKNOWN_EMPLOYEE","员工不存在");
            else if (!"ACTIVE".equals(person.status)) csv.error(n,"employee_id","INACTIVE_EMPLOYEE","员工已停用");
            else if (person.hired.isAfter(AttendancePolicy.period(row.period_id()).end()))
                csv.error(n,"period_id","BEFORE_HIRE","考核月早于入职日期");
            else if (ids.contains(row.attendance_id()) || pairs.contains(row.employee_id()+"/"+row.period_id()))
                csv.error(n,"employee_id","DUPLICATE_ATTENDANCE","考勤编号或员工月份已存在，请走更正流程");
        }
    }

    private void write(List<Row> rows,Map<String,Person> people,String user) {
        var scopes=new TreeSet<>(Comparator.comparing(Scope::base).thenComparing(Scope::period));
        for (var row:rows) scopes.add(new Scope(people.get(row.employee_id()).base,row.period_id()));
        for (var scope:scopes) {
            db.update("""
                INSERT INTO scope_guard(base_id,period_id) VALUES(?,?)
                ON DUPLICATE KEY UPDATE source_version=source_version
                """,scope.base,scope.period);
            if (db.update("""
                UPDATE scope_guard SET source_version=source_version+1 WHERE base_id=? AND period_id=?
                AND command_id IS NULL
                """,scope.base,scope.period)!=1) throw new Problem(409,"SOURCE_BUSY","公示保护中，稍后重试");
        }
        Map<String,String> revisions=new HashMap<>();
        db.batchUpdate("INSERT INTO attendance(attendance_id,employee_id,period_id) VALUES(?,?,?)",rows,500,
            (s,r)->{
                s.setString(1,r.attendance_id()); s.setString(2,r.employee_id()); s.setString(3,r.period_id());
            });
        db.batchUpdate("""
            INSERT INTO attendance_revision(revision_id,attendance_id,revision_no,duty_days,absence_days,
                flight_minutes,flight_count,status,created_by,source_kind)
            VALUES(?,?,1,?,?,?,?,'APPROVED',?,'ONLINE')
            """,rows,500,(s,r)->{
                var id=UUID.randomUUID().toString();
                revisions.put(r.attendance_id(),id);
                s.setString(1,id); s.setString(2,r.attendance_id()); s.setInt(3,r.duty_days());
                s.setInt(4,r.absence_days()); s.setInt(5,r.flight_minutes()); s.setInt(6,r.flight_count());
                s.setString(7,user);
            });
        db.batchUpdate("UPDATE attendance SET active_revision_id=? WHERE attendance_id=?",rows,500,
            (s,r)->{s.setString(1,revisions.get(r.attendance_id())); s.setString(2,r.attendance_id());});
    }
}
