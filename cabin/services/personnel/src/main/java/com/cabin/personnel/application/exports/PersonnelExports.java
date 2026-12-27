package com.cabin.personnel.application.exports;

import com.cabin.personnel.api.exception.Problem;
import com.cabin.personnel.infrastructure.security.Actor;
import java.security.*;
import java.time.*;
import java.util.*;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.scheduling.annotation.Scheduled;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.*;
import tools.jackson.databind.ObjectMapper;

@Service
public class PersonnelExports {
    private final JdbcTemplate db;
    private final PersonnelCsv csv;
    private final ObjectMapper json;
    public PersonnelExports(JdbcTemplate db,PersonnelCsv csv,ObjectMapper json) {
        this.db=db;this.csv=csv;this.json=json;
    }

    public record Task(String task_id,String status,String status_url,String version_id,String download_url,
                       Instant expires_at,int row_count,String resource_type) {}
    public record Download(String filename,byte[] bytes) {}

    private static String digest(byte[] input) {
        try {return HexFormat.of().formatHex(MessageDigest.getInstance("SHA-256").digest(input));}
        catch (NoSuchAlgorithmException e) {throw new IllegalStateException(e);}
    }

    @Transactional(isolation=Isolation.REPEATABLE_READ)
    public Task create(Actor actor,String type,Map<String,String> filters,String key,String trace) {
        if (!actor.canExport()) throw Problem.forbidden();
        if (!key.matches("[!-~]{1,128}")) throw Problem.invalid("无效的幂等键");
        csv.validate(type,filters);
        String request=digest(json.writeValueAsBytes(List.of(type,new TreeMap<>(filters))));
        db.update("""
            INSERT INTO idempotency_record(subject_id,operation,idempotency_key,request_hash,status,expires_at)
            VALUES(?,'PERSONNEL_EXPORT',?,?,'IN_PROGRESS',UTC_TIMESTAMP(6)+INTERVAL 30 DAY)
            ON DUPLICATE KEY UPDATE status=status
            """,actor.subject_id(),key,request);
        var record=db.queryForMap("""
            SELECT request_hash,resource_id FROM idempotency_record
            WHERE subject_id=? AND operation='PERSONNEL_EXPORT' AND idempotency_key=? FOR UPDATE
            """,actor.subject_id(),key);
        if (!request.equals(record.get("request_hash")))
            throw new Problem(409,"IDEMPOTENCY_CONFLICT","同一幂等键不能用于其他导出条件");
        if (record.get("resource_id")!=null) return status(actor,record.get("resource_id").toString());
        var file=csv.generate(actor,type,filters);
        String id="PER-"+UUID.randomUUID();
        db.update("""
            INSERT INTO export_task(task_id,operator_id,resource_type,query_filter,status,expires_at,
                authority_hash,version_id,row_count)
            VALUES(?,?,?,?,'SUCCEEDED',UTC_TIMESTAMP(6)+INTERVAL 24 HOUR,?,?,?)
            """,id,actor.subject_id(),type,json.writeValueAsString(filters),digest(json.writeValueAsBytes(actor)),
            digest(file.content()),file.count());
        db.update("INSERT INTO personnel_export_file(task_id,employee_ids,content) VALUES(?,?,?)",
            id,json.writeValueAsString(file.employees()),file.content());
        var task=status(actor,id);
        db.update("""
            UPDATE idempotency_record SET status='SUCCEEDED',resource_id=?,response_status=202,response_body=?
            WHERE subject_id=? AND operation='PERSONNEL_EXPORT' AND idempotency_key=?
            """,id,json.writeValueAsString(task),actor.subject_id(),key);
        audit(actor,task,"EXPORT_CREATE",trace);
        return task;
    }

    @Transactional(readOnly=true,isolation=Isolation.REPEATABLE_READ)
    public Task status(Actor actor,String id) {
        if (!actor.canExport()) throw Problem.forbidden();
        String path="/api/v1/export-tasks/"+id;
        var task=db.query("""
            SELECT *,expires_at<=UTC_TIMESTAMP(6) AS expired FROM export_task WHERE task_id=?
            """,(r,n)->{
                if (!actor.subject_id().equals(r.getString("operator_id")) ||
                    !digest(json.writeValueAsBytes(actor)).equals(r.getString("authority_hash"))) throw Problem.forbidden();
                if (r.getBoolean("expired")) throw new Problem(410,"EXPORT_EXPIRED","导出文件已过期，请重新导出");
                return new Task(id,r.getString("status"),path,r.getString("version_id"),path+"/download",
                    r.getObject("expires_at",LocalDateTime.class).toInstant(ZoneOffset.UTC),
                    r.getInt("row_count"),r.getString("resource_type"));
            },id).stream().findFirst().orElseThrow(()->new Problem(404,"NOT_FOUND","导出任务不存在"));
        // 用户身份未变时，仍可能有员工已调出本队。
        if (!"ALL".equals(actor.scope())) {
            int denied=db.queryForObject("""
                SELECT COUNT(*) FROM personnel_export_file f
                JOIN JSON_TABLE(f.employee_ids,'$[*]' COLUMNS(emp VARCHAR(64) PATH '$')) j ON TRUE
                LEFT JOIN employees e ON e.employee_id=j.emp COLLATE utf8mb4_0900_as_cs
                WHERE f.task_id=? AND (e.employee_id IS NULL OR
                  (?='TEAM' AND e.team_id<>?) OR (?='SELF' AND e.employee_id<>?))
                """,Integer.class,id,actor.scope(),actor.team_id(),actor.scope(),actor.employee_id());
            if (denied!=0) throw Problem.forbidden();
        }
        return task;
    }

    @Transactional(isolation=Isolation.REPEATABLE_READ)
    public Download download(Actor actor,String id,String trace) {
        Task task=status(actor,id);
        byte[] content=db.query("SELECT content FROM personnel_export_file WHERE task_id=?",
            (rs,n)->rs.getBytes(1),id).stream().findFirst().orElseThrow(()->new Problem(410,"EXPORT_EXPIRED","文件已清理"));
        if (!digest(content).equals(task.version_id())) throw new Problem(409,"EXPORT_CHANGED","文件校验失败，请重新导出");
        audit(actor,task,"EXPORT_DOWNLOAD",trace);
        return new Download(task.resource_type()+"-"+id+".csv",content);
    }

    private void audit(Actor actor,Task task,String action,String trace) {
        db.update("""
            INSERT INTO audit_log(audit_id,actor_id,actor_kind,action,resource_type,resource_id,team_id,
                                  before_data,after_data,trace_id)
            VALUES(?,?,'USER',?,'EXPORT_TASK',?,?,?,?,?)
            """,UUID.randomUUID().toString(),actor.subject_id(),action,task.task_id(),actor.team_id(),
            "EXPORT_DOWNLOAD".equals(action)?json.writeValueAsString(Map.of("version",task.version_id())):null,
            json.writeValueAsString(Map.of("version",task.version_id(),"role",actor.role(),
                "resource",task.resource_type(),"rows",task.row_count())),trace);
    }

    @Scheduled(fixedDelay=3600000)
    public void cleanup() {
        db.update("""
            DELETE f FROM personnel_export_file f JOIN export_task t ON t.task_id=f.task_id
            WHERE t.expires_at<=UTC_TIMESTAMP(6)
            """);
        db.update("""
            DELETE FROM idempotency_record WHERE operation='PERSONNEL_EXPORT'
            AND status='SUCCEEDED' AND expires_at<=UTC_TIMESTAMP(6)
            """);
    }
}
