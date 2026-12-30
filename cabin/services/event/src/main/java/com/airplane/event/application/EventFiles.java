package com.airplane.event.application;

import com.airplane.technical.*;
import org.apache.commons.csv.*;
import org.springframework.stereotype.Service;
import java.io.*;
import java.util.*;
import static com.airplane.technical.Values.*;

@Service
public class EventFiles {
    private static final int SOURCE_QUERY_SIZE = 500;
    private final SqlStore store;
    private final EventService events;
    public EventFiles(SqlStore store,EventService events) { this.store=store;this.events=events; }

    public Map<String,Object> importCsv(Actor a,String key,String mode,byte[] content) {
        a.require("TEAM_ASSISTANT");
        if(!Set.of("PREVIEW","COMMIT").contains(mode)) throw ApiError.invalid("INVALID_MODE","导入模式为PREVIEW或COMMIT");
        String fileHash=bytesHash(content),op="import-events:"+mode;
        Map<String,Object> payload=map("sha256",fileHash,"mode",mode);
        Map<String,Object> replay=store.replay(a,op,key,payload);if(replay!=null)return replay;
        Map<String,Map<String,Object>> people=events.people(a);
        List<CsvFiles.Row> rows=CsvFiles.parse(content,10000);
        return store.write(a,op,key,payload,()->{
            if(mode.equals("COMMIT")) {
                Map<String,Object> old=store.optional("SELECT report_json FROM import_batches WHERE owner_id=? AND file_hash=? AND mode='COMMIT' AND status='IMPORTED' ORDER BY created_at LIMIT 1",a.id(),fileHash);
                if(old!=null) {
                    for(var row:rows) a.check(EventService.person(people,identifier(row.fields(),"employee_id")));
                    return object(text(old,"report_json"));
                }
            }
            List<Map<String,Object>> errors=new ArrayList<>(), valid=new ArrayList<>();
            Set<String> sources=existingSources(rows);
            Map<List<String>,Optional<Map<String,Object>>> rules=new HashMap<>();
            for(CsvFiles.Row row:rows) {
                try {
                    Map<String,Object> p=EventService.person(people,identifier(row.fields(),"employee_id"));a.check(p);
                    if(!"ACTIVE".equals(text(p,"status"))) throw ApiError.invalid("INACTIVE_EMPLOYEE","停用人员不可新建业务");
                    Map<String,Object> data=events.validateEvent(row.fields(),p,(rule, version) -> rules
                        .computeIfAbsent(List.of(rule,version), ids -> Optional.ofNullable(events.findRule(ids.getFirst(),ids.getLast())))
                        .orElse(null));
                    String source=text(data,"source_no").toUpperCase(Locale.ROOT);
                    if(!sources.add(source))
                        throw new ApiError(409,"DUPLICATE_SOURCE","来源号已存在",map("field","source_no"));
                    if(!text(row.fields(),"status").isBlank()&&!"DRAFT".equals(text(row.fields(),"status")))
                        throw new ApiError(422,"ONLINE_STATUS_FORBIDDEN","普通导入只生成草稿",map("field","status"));
                    valid.add(data);
                } catch(ApiError e) {
                    if(e.status==403) throw e;
                    Object field=e.details instanceof Map<?,?> m?m.get("field"):null;
                    errors.add(map("row_number",row.rowNumber(),"field",field==null?"record":field,"code",e.code,"message",e.getMessage()));
                }
            }
            if(rows.isEmpty()) errors.add(map("row_number",1,"field","file","code","EMPTY_FILE","message","CSV无数据行"));
            String status=!errors.isEmpty()?"REJECTED":mode.equals("PREVIEW")?"VALIDATED":"IMPORTED", batch=id("IMP");
            if(status.equals("IMPORTED")) events.insertImportedDrafts(a,valid);
            Map<String,Object> result=map("batch_id",batch,"status",status,"total_rows",rows.size(),"errors",errors);
            store.db.update("INSERT INTO import_batches VALUES(?,?,?,?,?,?,?)",batch,a.id(),fileHash,mode,status,json(result),store.now());
            return result;
        });
    }

    private Set<String> existingSources(List<CsvFiles.Row> rows) {
        List<String> numbers = rows.stream().map(row -> text(row.fields(),"source_no"))
                .filter(number -> !number.isBlank() && number.length() <= 100).distinct().toList();
        Set<String> existing = new HashSet<>();
        for (int start = 0; start < numbers.size(); start += SOURCE_QUERY_SIZE) {
            List<String> part = numbers.subList(start, Math.min(start + SOURCE_QUERY_SIZE, numbers.size()));
            String placeholders = String.join(",", Collections.nCopies(part.size(), "?"));
            store.db.queryForList("SELECT source_no FROM events WHERE source_no IN (" + placeholders + ")",
                            String.class, part.toArray())
                    .forEach(source -> existing.add(source.toUpperCase(Locale.ROOT)));
        }
        return existing;
    }

    public Map<String,Object> export(Actor a,String key,Map<String,Object> input) {
        a.require("TEAM_ASSISTANT","TEAM_LEADER","DEPT_REVIEWER","AUDITOR");
        Map<String,Object> replay=store.replay(a,"export-events",key,input);if(replay!=null)return replay;
        choice(input,"format","CSV");Map<String,String> filters=new HashMap<>();
        nested(input,"filters").forEach((k,v)->{if(v!=null)filters.put(k,v.toString());});
        List<Map<String,Object>> list=events.filtered(a,filters,events.people(a));
        return store.write(a,"export-events",key,input,()->{
            String id=id("EXP");
            String[] headers={"event_id","employee_id","period_id","rule_id","rule_version","points_snapshot","status","source_no","description"};
            StringWriter buffer=new StringWriter();
            try(CSVPrinter out=new CSVPrinter(buffer,CSVFormat.DEFAULT.builder().setHeader(headers).get())) {
                for(Map<String,Object> item:list) {
                    List<String> row=new ArrayList<>();
                    for(String h:headers) row.add(h.equals("points_snapshot")?decimal(item,h):CsvFiles.protect(text(item,h)));
                    out.printRecord(row);
                }
            } catch(IOException e) { throw new IllegalStateException(e); }
            List<Map<String,Object>> employees=list.stream().map(r->map("employee_id",text(r,"employee_id"))).distinct().toList();
            store.db.update("INSERT INTO event_exports VALUES(?,?,?,?,?,?,?)",id,a.id(),a.scopeType(),a.scopeId(),json(employees),buffer.toString(),store.now());
            store.audit(a,"EXPORT",id,"CREATE",null,1,Map.of());
            return map("task_id",id,"status","SUCCEEDED","status_url","/api/v1/export-tasks/"+id,
                "download_url","/api/v1/export-tasks/"+id+"/download");
        });
    }

    private Map<String,Object> exportRow(Actor a,String id) {
        a.require("TEAM_ASSISTANT","TEAM_LEADER","DEPT_REVIEWER","AUDITOR");
        Map<String,Object> row=store.one("SELECT * FROM event_exports WHERE task_id=?",id);
        if(!a.id().equals(text(row,"owner_id"))||!a.scopeType().equals(text(row,"scope_type"))||!a.scopeId().equals(text(row,"scope_id"))) throw ApiError.denied();
        return row;
    }
    public Map<String,Object> exportState(Actor a,String id) {
        exportRow(a,id);return map("task_id",id,"status","SUCCEEDED","download_url","/api/v1/export-tasks/"+id+"/download");
    }
    public String download(Actor a,String id) {
        Map<String,Object> export=exportRow(a,id);
        Map<String,Map<String,Object>> people=events.people(a);
        for(Map<String,Object> person:objects(text(export,"employees_json"))) a.check(EventService.person(people,text(person,"employee_id")));
        return "\uFEFF"+text(export,"csv_text");
    }
}
