package com.cabin.personnel.application.attendance;

import com.cabin.personnel.api.dto.AttendanceDto.*;
import com.cabin.personnel.api.exception.Problem;
import com.cabin.personnel.domain.policy.AttendancePolicy;
import com.cabin.personnel.infrastructure.security.Actor;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.jdbc.core.RowCallbackHandler;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import tools.jackson.databind.ObjectMapper;
import java.security.*;
import java.util.*;
import java.time.LocalDate;
import java.nio.charset.StandardCharsets;

@Service
public class AttendanceImport {
    private final JdbcTemplate db;
    private final ObjectMapper json;
    public AttendanceImport(JdbcTemplate db,ObjectMapper json) { this.db=db; this.json=json; }

    private record Person(String base,String team,String status,LocalDate hired) {}
    private record Scope(String base,String period) {}
    private static String hash(byte[] data) {
        try { return HexFormat.of().formatHex(MessageDigest.getInstance("SHA-256").digest(data)); }
        catch (NoSuchAlgorithmException ex) { throw new IllegalStateException(ex); }
    }
    private static String digest(String value) { return hash(value.getBytes(StandardCharsets.UTF_8)); }

    @Transactional
    public Batch run(Actor actor,String trace,String key,String mode,String name,byte[] bytes) {
        if (!actor.canImportAttendance()) throw Problem.forbidden();
        var csv=new AttendanceCsv(bytes);
        boolean commit=mode.equals("COMMIT");
        String fileHash=hash(bytes), user=actor.subject_id();
        String scope=actor.writable()?"ALL":actor.team_id();
        String operation="ATTENDANCE_"+mode;
        String request=digest(scope+"/"+fileHash);
        db.update("""
            INSERT INTO idempotency_record(subject_id,operation,idempotency_key,request_hash,status,expires_at)
            VALUES(?,?,?,?,'IN_PROGRESS',UTC_TIMESTAMP(6)+INTERVAL 30 DAY)
            ON DUPLICATE KEY UPDATE status=status
            """,user,operation,key,request);
        var token=db.queryForMap("""
            SELECT request_hash,response_body FROM idempotency_record
            WHERE subject_id=? AND operation=? AND idempotency_key=? FOR UPDATE
            """,user,operation,key);
        if (!request.equals(token.get("request_hash")))
            throw new Problem(409,"IDEMPOTENCY_CONFLICT","同一幂等键不能更换文件或范围");

        var people=loadPeople(csv,commit);
        if (!actor.writable()) {
            for (var row:csv.rows) {
                var person=people.get(row.employee_id());
                if (person==null || !scope.equals(person.team)) throw Problem.forbidden();
            }
        }
        if (token.get("response_body")!=null)
            return json.readValue(token.get("response_body").toString(),Batch.class);

        String previewScope=digest(user+"/"+scope);
        var existing=db.queryForList("""
            SELECT batch_id FROM import_batch WHERE resource_type='attendance' AND mode='COMMIT'
            AND file_hash=? AND status='SUCCEEDED' AND dedupe_scope='DEFAULT'
            """,String.class,fileHash);
        Batch result;
        if (commit && !existing.isEmpty()) {
            result=new Batch(existing.getFirst(),"IMPORTED",csv.total,List.of(),List.of());
        } else {
            if (existing.isEmpty()) validate(csv,people);
            if (commit && csv.errors.isEmpty()) {
                int previews=db.queryForObject("""
                    SELECT COUNT(*) FROM import_batch WHERE resource_type='attendance' AND mode='PREVIEW'
                    AND file_hash=? AND status='SUCCEEDED' AND dedupe_scope=?
                    """,Integer.class,fileHash,previewScope);
                if (previews==0) throw new Problem(409,"PREVIEW_REQUIRED","请先预览相同文件");
                write(csv.rows,people,user);
            }
            String dedupe=!csv.errors.isEmpty()?digest(previewScope+"/"+json.writeValueAsString(csv.errors)):
                (commit?"DEFAULT":previewScope);
            result=recordBatch(csv,mode,name,fileHash,dedupe,user);
        }
        boolean failed="REJECTED".equals(result.status());
        db.update("""
            UPDATE idempotency_record SET status=?,response_status=?,resource_id=?,response_body=?
            WHERE subject_id=? AND operation=? AND idempotency_key=?
            """,failed?"FAILED":"SUCCEEDED",failed?422:201,result.batch_id(),json.writeValueAsString(result),
            user,operation,key);
        db.update("""
            INSERT INTO audit_log(audit_id,actor_id,actor_kind,action,resource_type,resource_id,after_data,trace_id)
            VALUES(?,?,'USER',?,'IMPORT_BATCH',?,?,?)
            """,UUID.randomUUID().toString(),user,operation,result.batch_id(),
            json.writeValueAsString(Map.of("file_hash",fileHash,"status",result.status(),"rows",csv.total)),trace);
        return result;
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

    private Batch recordBatch(AttendanceCsv csv,String mode,String name,String fileHash,String scope,String user) {
        boolean ok=csv.errors.isEmpty(), commit=mode.equals("COMMIT");
        String id=UUID.randomUUID().toString();
        int bad=(int)csv.errors.stream().map(Issue::row_number).distinct().count();
        db.update("""
            INSERT INTO import_batch(batch_id,resource_type,mode,file_name,file_hash,dedupe_scope,status,
                total_rows,accepted_rows,error_rows,operator_id,completed_at)
            VALUES(?,'attendance',?,?,?,?,?,?,?,?,?,UTC_TIMESTAMP(6))
            ON DUPLICATE KEY UPDATE batch_id=batch_id
            """,id,mode,name,fileHash,scope,ok?"SUCCEEDED":"FAILED",csv.total,ok&&commit?csv.total:0,
            Math.min(csv.total,bad),user);
        String batch=db.queryForObject("""
            SELECT batch_id FROM import_batch WHERE resource_type='attendance' AND mode=? AND file_hash=?
            AND dedupe_scope=? FOR UPDATE
            """,String.class,mode,fileHash,scope);
        if (!ok && id.equals(batch)) db.batchUpdate("""
            INSERT INTO import_error(batch_id,line_no,field_name,error_code,message) VALUES(?,?,?,?,?)
            """,csv.errors,500,(s,e)->{
                s.setString(1,batch); s.setInt(2,e.row_number()); s.setString(3,e.field());
                s.setString(4,e.code()); s.setString(5,e.message());
            });
        return new Batch(batch,!ok?"REJECTED":commit?"IMPORTED":"VALIDATED",csv.total,csv.errors,
            ok&&!commit?csv.rows.stream().limit(10).toList():List.of());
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
