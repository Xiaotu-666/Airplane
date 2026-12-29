package com.cabin.performance.api;

import com.cabin.performance.application.CalculationException;
import java.time.LocalDateTime;
import java.time.ZoneOffset;
import java.util.ArrayList;
import java.util.LinkedHashMap;
import java.util.Map;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.RestController;

@RestController
class PerformanceAuditController {
    private final JdbcTemplate db;

    PerformanceAuditController(JdbcTemplate db) {
        this.db=db;
    }

    @GetMapping("/internal/v1/audits")
    @Transactional(readOnly=true)
    Map<String,Object> trace(@RequestParam String traceId,
                             @RequestParam(name="object_type",defaultValue="") String kind,
                             @RequestParam(name="object_id",defaultValue="") String id,
                             @RequestParam(defaultValue="1") int page,
                             @RequestParam(name="page_size",defaultValue="20") int size) {
        if (traceId.isBlank()) throw new CalculationException(422,"TRACE_REQUIRED","跨服务审计须指定追踪 ID");
        if (page<1 || size<1 || size>100) throw new CalculationException(422,"INVALID_PAGE","分页参数无效");
        if (!kind.isBlank() && !"CALCULATION".equals(kind)) {
            return Map.of("items",java.util.List.of(),"page",page,"page_size",size,"total",0);
        }
        var args=new ArrayList<Object>();
        args.add(traceId);
        String from="""
            FROM audit_log a JOIN calc_task t ON t.task_id=a.task_id
            LEFT JOIN result_version v ON v.task_id=t.task_id WHERE a.trace_id=?
            """;
        if (!id.isBlank()) {
            from+=" AND (a.task_id=? OR v.version_id=?)";
            args.add(id);
            args.add(id);
        }
        long total=db.queryForObject("SELECT COUNT(*) "+from,Long.class,args.toArray());
        args.add(size);
        args.add((page-1L)*size);
        var items=db.query("""
            SELECT a.audit_id,a.actor_id,a.action,a.task_id,a.occurred_at,t.original_version_id,v.version_id
            """+from+" ORDER BY a.occurred_at,a.audit_id LIMIT ? OFFSET ?",(rs,n)->{
            Map<String,Object> row=new LinkedHashMap<>();
            row.put("audit_id",rs.getString(1));
            row.put("actor_id",rs.getString(2));
            row.put("action",rs.getString(3));
            row.put("object_type","CALCULATION");
            row.put("object_id",rs.getString(4));
            row.put("occurred_at",rs.getObject(5,LocalDateTime.class).toInstant(ZoneOffset.UTC));
            row.put("before_version",rs.getString(6));
            row.put("after_version",rs.getString(7));
            row.put("traceId",traceId);
            return row;
        },args.toArray());
        return Map.of("items",items,"page",page,"page_size",size,"total",total);
    }
}
