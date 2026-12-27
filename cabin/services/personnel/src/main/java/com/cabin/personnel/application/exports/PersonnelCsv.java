package com.cabin.personnel.application.exports;

import com.cabin.personnel.api.dto.AssignmentDto;
import com.cabin.personnel.api.dto.Directory;
import com.cabin.personnel.api.exception.Problem;
import com.cabin.personnel.application.assignment.AssignmentQuery;
import com.cabin.personnel.application.employee.DirectoryQuery;
import com.cabin.personnel.infrastructure.security.Actor;
import java.nio.charset.StandardCharsets;
import java.time.LocalDate;
import java.time.format.DateTimeParseException;
import java.util.*;
import java.util.regex.Pattern;
import org.springframework.data.domain.PageRequest;
import org.springframework.stereotype.Component;

@Component
public class PersonnelCsv {
    private static final int LIMIT=10000;
    private static final Pattern FORMULA=Pattern.compile("^[\\s\\p{Z}\\p{Cf}\\p{Cc}]*[=+@－＝＋＠-]");
    private final DirectoryQuery directory;
    private final AssignmentQuery assignments;

    public PersonnelCsv(DirectoryQuery directory,AssignmentQuery assignments) {
        this.directory=directory;
        this.assignments=assignments;
    }

    public record File(byte[] content,Set<String> employees,int count) {}

    static void row(StringBuilder out,Object... values) {
        boolean first=true;
        for (Object value:values) {
            if (!first) out.append(',');
            first=false;
            if (value instanceof Number) {out.append(value);continue;}
            String text=Objects.toString(value,"");
            out.append('"');
            if (FORMULA.matcher(text).find()) out.append("'");
            out.append(text.replace("\"","\"\"")).append('"');
        }
        out.append("\r\n");
    }

    private static LocalDate date(String value) {
        try {return value==null?null:LocalDate.parse(value);}
        catch (DateTimeParseException e) {throw Problem.invalid("日期格式应为 yyyy-MM-dd");}
    }

    public void validate(String type,Map<String,String> f) {
        boolean staff=type.equals("employees");
        Set<String> allowed=staff?Set.of("employee_id","base_id","team_id","status","qualification"):
            Set.of("employee_id","destination_base_id","status","start_on","end_on");
        f.forEach((k,v)->{
            if (!allowed.contains(k) || v==null) throw Problem.invalid("筛选项不适用于该资源");
            if (k.endsWith("_on")) {date(v);return;}
            String pattern=switch(k) {
                case "status" -> staff?Directory.STATUS:AssignmentDto.STATES;
                case "qualification" -> Directory.QUALIFICATION;
                default -> Directory.ID;
            };
            if (!v.matches(pattern)) throw Problem.invalid("请检查导出筛选值");
        });
    }

    public File generate(Actor actor,String type,Map<String,String> f) {
        var ids=new TreeSet<String>();
        boolean staff=type.equals("employees");
        var out=new StringBuilder("\uFEFF");
        out.append(staff?"employee_id,display_name,base_id,team_id,qualification,hire_date,status,version":
            "assignment_id,employee_id,home_base_id,destination_base_id,position_code,start_at,end_at,status,version");
        out.append("\r\n");
        int count=0;
        long total;
        for (int page=1;;page++) {
            if (staff) {
                var result=directory.employees(actor,f.get("base_id"),f.get("team_id"),f.get("qualification"),
                    f.get("status"),f.get("employee_id"),PageRequest.of(page-1,100));
                total=result.total();
                for (var e:result.items()) {
                    ids.add(e.employee_id());
                    row(out,e.employee_id(),e.display_name(),e.base_id(),e.team_id(),e.qualification(),
                        e.hire_date(),e.status(),e.version());
                }
                count+=result.items().size();
            } else {
                var result=assignments.list(actor,f.get("employee_id"),f.get("destination_base_id"),f.get("status"),
                    date(f.get("start_on")),date(f.get("end_on")),page,100,false);
                total=result.total();
                for (var a:result.items()) {
                    ids.add(a.employee_id());
                    row(out,a.assignment_id(),a.employee_id(),a.home_base_id(),a.destination_base_id(),
                        a.position_code(),a.start_at(),a.end_at(),a.status(),a.version());
                }
                count+=result.items().size();
            }
            if (total>LIMIT) throw new Problem(422,"EXPORT_LIMIT","单次最多导出一万行，请缩小筛选范围");
            if (count>=total) break;
        }
        return new File(out.toString().getBytes(StandardCharsets.UTF_8),ids,count);
    }
}
