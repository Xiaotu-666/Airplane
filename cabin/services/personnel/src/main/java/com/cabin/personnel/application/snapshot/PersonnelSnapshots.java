package com.cabin.personnel.application.snapshot;

import com.cabin.personnel.api.dto.Directory.Results;
import com.cabin.personnel.api.dto.Snapshots.*;
import com.cabin.personnel.api.exception.Problem;
import com.cabin.personnel.domain.policy.AttendancePolicy;
import java.security.*;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.*;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.jdbc.core.RowCallbackHandler;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.*;
import tools.jackson.databind.MapperFeature;
import tools.jackson.databind.json.JsonMapper;

@Service
@Transactional(readOnly=true,isolation=Isolation.REPEATABLE_READ)
public class PersonnelSnapshots {
    private final JdbcTemplate db;
    // 与绩效 SourceClient.canonical 保持相同的递归字段顺序。水位使用 TreeMap。
    private final JsonMapper json=JsonMapper.builder().enable(MapperFeature.SORT_PROPERTIES_ALPHABETICALLY).build();

    public PersonnelSnapshots(JdbcTemplate db) { this.db=db; }

    private String digest(Object value) {
        try {
            return HexFormat.of().formatHex(MessageDigest.getInstance("SHA-256").digest(json.writeValueAsBytes(value)));
        } catch (NoSuchAlgorithmException ex) { throw new IllegalStateException(ex); }
    }

    public static String base(String type,String id) {
        if ("ALL".equals(type) && "CO-SIM".equals(id)) return null;
        if ("BASE".equals(type) && id.matches(com.cabin.personnel.api.dto.Directory.ID)) return id;
        throw new Problem(422,"INVALID_SCOPE","仅支持完整基地 BASE 或全公司 ALL/CO-SIM");
    }

    public List<Reference> references(String period) {
        var end=period==null?null:AttendancePolicy.period(period).end();
        return db.query("""
            SELECT employee_id,base_id,team_id,qualification FROM employees
            WHERE status='ACTIVE' AND (? IS NULL OR hire_date<=?) ORDER BY employee_id
            """,(rs,n)->new Reference(rs.getString(1),rs.getString(2),rs.getString(3),rs.getString(4)),end,end);
    }

    public Version version(String period,String type,String id) {
        String base=base(type,id);
        var end=AttendancePolicy.period(period).end();
        var marks=new TreeMap<String,Long>();
        db.query("""
            SELECT DISTINCT e.base_id,COALESCE(g.source_version,0)
            FROM employees e LEFT JOIN scope_guard g ON e.base_id=g.base_id AND g.period_id=?
            WHERE e.status='ACTIVE' AND e.hire_date<=? AND (? IS NULL OR e.base_id=?)
            """,(RowCallbackHandler)rs->marks.put(rs.getString(1),rs.getLong(2)),period,end,base,base);
        if (marks.isEmpty()) throw new Problem(422,"INVALID_SCOPE","范围内没有应核算人员");
        return new Version(period,digest(List.of(period,type,id,marks)),marks);
    }

    private record Stored(String name,Item item) {}

    private static Item item(ResultSet rs,String period) throws SQLException {
        String employee=rs.getString("employee_id");
        String revision=rs.getString("attendance_revision_id");
        var work=revision==null?null:new Work(rs.getInt("absence_days"),revision,rs.getInt("duty_days"),
            employee,rs.getInt("flight_count"),rs.getInt("flight_minutes"),period);
        return new Item(work,rs.getString("base_id"),employee,rs.getString("qualification"),rs.getString("team_id"));
    }

    private List<Stored> materialize(Request request) {
        String base=base(request.scope_type(),request.scope_id());
        var period=AttendancePolicy.period(request.period_id());
        var rows=db.query("""
            SELECT e.employee_id,e.display_name,e.base_id,e.team_id,e.qualification,
                r.revision_id AS attendance_revision_id,r.duty_days,r.absence_days,r.flight_minutes,r.flight_count
            FROM employees e
            LEFT JOIN attendance a ON a.employee_id=e.employee_id AND a.period_id=?
            LEFT JOIN attendance_revision r ON r.revision_id=a.active_revision_id AND r.status='APPROVED'
            WHERE e.status='ACTIVE' AND e.hire_date<=? AND (? IS NULL OR e.base_id=?)
            ORDER BY e.employee_id
            """,(rs,n)->new Stored(rs.getString("display_name"),item(rs,request.period_id())),
            request.period_id(),period.end(),base,base);
        var missing=rows.stream().map(Stored::item).filter(i->i.attendance()==null)
            .map(i->Map.of("employee_id",i.employee_id())).toList();
        if (!missing.isEmpty()) throw new Problem(422,"MISSING_ATTENDANCE","缺失生效考勤，已阻断快照创建",missing);
        for (var row:rows) {
            var a=row.item().attendance();
            if ((long)a.duty_days()+a.absence_days()>period.days())
                throw new Problem(422,"INVALID_ATTENDANCE","考勤合计超过实际考核天数");
        }
        return rows;
    }

    // 两个唯一键分别保护请求重放与同一任务换键重试。锁顺序固定为请求、任务。
    private Metadata claim(String operation,String key,String hash) {
        db.update("""
            INSERT INTO idempotency_record(subject_id,operation,idempotency_key,request_hash,status)
            VALUES('performance',?,?,?,'IN_PROGRESS') ON DUPLICATE KEY UPDATE status=status
            """,operation,key,hash);
        var found=db.queryForMap("""
            SELECT request_hash,response_body FROM idempotency_record
            WHERE subject_id='performance' AND operation=? AND idempotency_key=? FOR UPDATE
            """,operation,key);
        if (!hash.equals(found.get("request_hash"))) throw new Problem(409,"IDEMPOTENCY_CONFLICT","任务或请求参数冲突");
        Object body=found.get("response_body");
        return body==null?null:json.readValue(body.toString(),Metadata.class);
    }

    private void finish(String operation,String key,Metadata meta) {
        db.update("""
            UPDATE idempotency_record SET status='SUCCEEDED',response_status=201,resource_id=?,response_body=?
            WHERE subject_id='performance' AND operation=? AND idempotency_key=?
            """,meta.snapshot_id(),json.writeValueAsString(meta),operation,key);
    }

    @Transactional(isolation=Isolation.REPEATABLE_READ)
    public Metadata create(Request request,String key,Set<String> allowed,String trace) {
        String hash=digest(request);
        Metadata previous=claim("SNAPSHOT_REQUEST",key,hash);
        if (previous==null) previous=claim("SNAPSHOT_TASK",request.task_id(),hash);
        if (previous!=null) {
            if (!allowed.equals(previous.watermarks().keySet())) throw Problem.forbidden();
            finish("SNAPSHOT_REQUEST",key,previous);
            return previous;
        }
        // MySQL 一致性读确保水位、人员与考勤取自同一视图。回查在事务开始前完成。
        var version=version(request.period_id(),request.scope_type(),request.scope_id());
        if (!allowed.equals(version.watermarks().keySet())) throw Problem.forbidden();
        var rows=materialize(request);
        String id=UUID.randomUUID().toString();
        var meta=new Metadata(id,version.source_version(),rows.size(),
            digest(rows.stream().map(Stored::item).toList()),version.watermarks());
        db.update("""
            INSERT INTO source_snapshot(snapshot_id,task_id,period_id,scope_type,scope_id,operator_id,
                source_version,item_count,content_hash) VALUES(?,?,?,?,?,?,?,?,?)
            """,id,request.task_id(),request.period_id(),request.scope_type(),request.scope_id(),
            request.operator_id(),meta.source_version(),meta.count(),meta.hash());
        version.watermarks().forEach((base,v)->db.update("""
            INSERT INTO snapshot_scope(snapshot_id,base_id,source_version) VALUES(?,?,?)
            """,id,base,v));
        db.batchUpdate("""
            INSERT INTO snapshot_item(snapshot_id,item_key,employee_id,display_name,base_id,team_id,qualification,
                attendance_revision_id,duty_days,absence_days,flight_minutes,flight_count)
            VALUES(?,?,?,?,?,?,?,?,?,?,?,?)
            """,rows,250,(s,row)->{
                var i=row.item();
                var a=i.attendance();
                s.setString(1,id);s.setString(2,i.employee_id());s.setString(3,i.employee_id());
                s.setString(4,row.name());s.setString(5,i.base_id());s.setString(6,i.team_id());
                s.setString(7,i.qualification());s.setString(8,a.attendance_revision_id());
                s.setInt(9,a.duty_days());s.setInt(10,a.absence_days());
                s.setInt(11,a.flight_minutes());s.setInt(12,a.flight_count());
            });
        finish("SNAPSHOT_REQUEST",key,meta);
        finish("SNAPSHOT_TASK",request.task_id(),meta);
        db.update("""
            INSERT INTO audit_log(audit_id,actor_id,actor_kind,action,resource_type,resource_id,base_id,after_data,trace_id)
            VALUES(?,'performance','SERVICE','CREATE_SNAPSHOT','PERSONNEL_SNAPSHOT',?,?,?,?)
            """,UUID.randomUUID().toString(),id,base(request.scope_type(),request.scope_id()),
            json.writeValueAsString(Map.of("operator_id",request.operator_id(),"task_id",request.task_id(),"snapshot",meta)),trace);
        return meta;
    }

    public Owner owner(String id) {
        var bases=Set.copyOf(db.queryForList("SELECT base_id FROM snapshot_scope WHERE snapshot_id=?",String.class,id));
        return db.query("SELECT task_id,operator_id,period_id FROM source_snapshot WHERE snapshot_id=?",
            (rs,n)->new Owner(rs.getString(1),rs.getString(2),rs.getString(3),bases),id).stream()
            .findFirst().orElseThrow(()->new Problem(404,"UNKNOWN_SNAPSHOT","快照不存在"));
    }

    public Results<Item> page(String id,int page,int size) {
        var meta=db.queryForMap("SELECT item_count,period_id FROM source_snapshot WHERE snapshot_id=?",id);
        var rows=db.query("""
            SELECT * FROM snapshot_item WHERE snapshot_id=? ORDER BY item_key LIMIT ? OFFSET ?
            """,(rs,n)->item(rs,meta.get("period_id").toString()),id,size,(page-1L)*size);
        return new Results<>(rows,page,size,((Number)meta.get("item_count")).longValue());
    }
}
