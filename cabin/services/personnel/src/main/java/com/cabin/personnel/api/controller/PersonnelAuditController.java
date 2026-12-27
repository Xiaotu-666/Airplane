package com.cabin.personnel.api.controller;

import com.cabin.personnel.api.dto.Directory.Results;
import com.cabin.personnel.api.exception.Problem;
import java.time.*;
import java.util.*;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.web.bind.annotation.*;

@RestController
public class PersonnelAuditController {
    private final JdbcTemplate db;
    public PersonnelAuditController(JdbcTemplate db) {this.db=db;}

    public record Record(String audit_id,String actor_id,String role,String service,String object_type,
                         String object_id,String action,String before_version,String after_version,
                         Instant occurred_at,String traceId,String outcome) {}

    // 供流程服务按授权汇总。只投影追踪字段，不返回原始 JSON 或导出内容。
    @GetMapping("/internal/v1/personnel-audits")
    @Transactional(readOnly=true)
    public Results<Record> list(@RequestParam(required=false) String object_type,
            @RequestParam(required=false) String object_id,@RequestParam(required=false) String traceId,
            @RequestParam(defaultValue="1") int page,@RequestParam(defaultValue="20") int page_size) {
        if (page<1 || page_size<1 || page_size>100) throw Problem.invalid("分页参数无效");
        var args=new ArrayList<Object>();
        String where=" FROM audit_log WHERE 1=1";
        if (object_type!=null) {where+=" AND resource_type=?";args.add(object_type);}
        if (object_id!=null) {where+=" AND resource_id=?";args.add(object_id);}
        if (traceId!=null) {where+=" AND trace_id=?";args.add(traceId);}
        long total=db.queryForObject("SELECT COUNT(*)"+where,Long.class,args.toArray());
        args.add(page_size);args.add((page-1L)*page_size);
        var records=db.query("""
            SELECT audit_id,actor_id,COALESCE(after_data->>'$.role',
                CASE WHEN actor_kind='SERVICE' THEN 'SERVICE' END) AS actor_role,resource_type,resource_id,action,
              CASE WHEN resource_type='ATTENDANCE_REVISION' THEN
                CASE WHEN action<>'CORRECTION_DRAFT' THEN CAST((after_data->>'$.version')-1 AS CHAR) END
                ELSE before_data->>'$.version' END AS prior_version,
              COALESCE(after_data->>'$.version',after_data->>'$.assignment.version',
                after_data->>'$.snapshot.source_version',after_data->>'$.source_version') AS current_version,
              occurred_at,trace_id,CASE WHEN resource_type='IMPORT_BATCH' AND after_data->>'$.status'='REJECTED'
                THEN 'REJECTED' ELSE 'SUCCESS' END AS outcome
            """+where+" ORDER BY occurred_at DESC,audit_id LIMIT ? OFFSET ?",(r,n)->new Record(
                r.getString(1),r.getString(2),r.getString(3),"personnel",r.getString(4),r.getString(5),
                r.getString(6),r.getString(7),r.getString(8),r.getObject(9,LocalDateTime.class).toInstant(ZoneOffset.UTC),
                r.getString(10),r.getString(11)),args.toArray());
        return new Results<>(records,page,page_size,total);
    }
}
