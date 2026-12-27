package com.cabin.personnel.application.dataimport;

import com.cabin.personnel.api.dto.ImportDto.*;
import com.cabin.personnel.api.exception.Problem;
import com.cabin.personnel.application.attendance.AttendanceImport;
import com.cabin.personnel.infrastructure.security.Actor;
import java.security.*;
import java.util.*;
import java.nio.charset.StandardCharsets;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.*;
import tools.jackson.databind.ObjectMapper;

@Service
public class ImportService {
    private final JdbcTemplate db;
    private final ObjectMapper json;
    private final AttendanceImport attendance;
    private final DirectoryImport directory;

    public ImportService(JdbcTemplate db,ObjectMapper json,AttendanceImport attendance,DirectoryImport directory) {
        this.db=db;
        this.json=json;
        this.attendance=attendance;
        this.directory=directory;
    }

    private static String hash(byte[] data) {
        try { return HexFormat.of().formatHex(MessageDigest.getInstance("SHA-256").digest(data)); }
        catch (NoSuchAlgorithmException ex) { throw new IllegalStateException(ex); }
    }
    private static String digest(String value) { return hash(value.getBytes(StandardCharsets.UTF_8)); }

    @Transactional(isolation=Isolation.READ_COMMITTED)
    public Batch run(String resource,Actor actor,String trace,String key,String mode,String name,byte[] bytes) {
        if (!actor.canImport()) throw Problem.forbidden();
        boolean commit=mode.equals("COMMIT");
        String fileHash=hash(bytes), user=actor.subject_id();
        String scope=actor.writable()?"ALL":actor.team_id();
        String operation=resource.toUpperCase(Locale.ROOT)+"_"+mode;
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

        var csv=switch(resource) {
            case "attendance" -> attendance.prepare(actor,bytes,commit);
            case "employees","assignments" -> directory.prepare(resource,actor,bytes,commit);
            default -> throw Problem.invalid("未知导入资源");
        };
        if (token.get("response_body")!=null)
            return json.readValue(token.get("response_body").toString(),Batch.class);

        String previewScope=digest(user+"/"+scope);
        var existing=db.queryForList("""
            SELECT batch_id FROM import_batch WHERE resource_type=? AND mode='COMMIT'
            AND file_hash=? AND status='SUCCEEDED' AND dedupe_scope='DEFAULT'
            """,String.class,resource,fileHash);
        Batch result;
        if (commit && !existing.isEmpty()) {
            result=new Batch(existing.getFirst(),"IMPORTED",csv.total(),List.of(),List.of(),true);
        } else {
            if (existing.isEmpty()) csv.validate().run();
            if (resource.equals("assignments") && existing.isEmpty() && actor.writable() && csv.errors().isEmpty())
                throw new Problem(403,"FORBIDDEN","新增派驻须由所属队助理导入");
            if (commit && csv.errors().isEmpty()) {
                int reused=db.queryForObject("""
                    SELECT COUNT(*) FROM idempotency_record WHERE subject_id=? AND operation=? AND idempotency_key=?
                    """,Integer.class,user,resource.toUpperCase(Locale.ROOT)+"_PREVIEW",key);
                if (reused>0) throw new Problem(409,"IDEMPOTENCY_CONFLICT","预览和确认须使用不同幂等键");
                int previews=db.queryForObject("""
                    SELECT COUNT(*) FROM import_batch WHERE resource_type=? AND mode='PREVIEW'
                    AND file_hash=? AND status='SUCCEEDED' AND dedupe_scope=?
                    """,Integer.class,resource,fileHash,previewScope);
                if (previews==0) throw new Problem(409,"PREVIEW_REQUIRED","请先预览相同文件");
                csv.write().run();
            }
            String dedupe=!csv.errors().isEmpty()?digest(previewScope+"/"+json.writeValueAsString(csv.errors())):
                (commit?"DEFAULT":previewScope);
            result=recordBatch(resource,csv,mode,name,fileHash,dedupe,user);
            if (!existing.isEmpty()) result=new Batch(result.batch_id(),result.status(),result.total_rows(),
                result.errors(),result.preview(),true);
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
            json.writeValueAsString(Map.of("file_hash",fileHash,"status",result.status(),"rows",csv.total(),
                "role",actor.role(),"scope",scope,"existing",result.existing())),trace);
        return result;
    }

    private Batch recordBatch(String resource,ImportPlan csv,String mode,String name,String fileHash,String scope,String user) {
        boolean ok=csv.errors().isEmpty(), commit=mode.equals("COMMIT");
        String id=UUID.randomUUID().toString();
        int bad=(int)csv.errors().stream().map(Issue::row_number).distinct().count();
        db.update("""
            INSERT INTO import_batch(batch_id,resource_type,mode,file_name,file_hash,dedupe_scope,status,
                total_rows,accepted_rows,error_rows,operator_id,completed_at)
            VALUES(?,?,?,?,?,?,?,?,?,?,?,UTC_TIMESTAMP(6))
            ON DUPLICATE KEY UPDATE batch_id=batch_id
            """,id,resource,mode,name,fileHash,scope,ok?"SUCCEEDED":"FAILED",csv.total(),ok&&commit?csv.total():0,
            Math.min(csv.total(),bad),user);
        String batch=db.queryForObject("""
            SELECT batch_id FROM import_batch WHERE resource_type=? AND mode=? AND file_hash=?
            AND dedupe_scope=? FOR UPDATE
            """,String.class,resource,mode,fileHash,scope);
        if (!ok && id.equals(batch)) db.batchUpdate("""
            INSERT INTO import_error(batch_id,line_no,field_name,error_code,message) VALUES(?,?,?,?,?)
            """,csv.errors(),500,(s,e)->{
                s.setString(1,batch); s.setInt(2,e.row_number()); s.setString(3,e.field());
                s.setString(4,e.code()); s.setString(5,e.message());
            });
        return new Batch(batch,!ok?"REJECTED":commit?"IMPORTED":"VALIDATED",csv.total(),csv.errors(),
            ok&&!commit?csv.rows().stream().limit(10).toList():List.of(),false);
    }

}
