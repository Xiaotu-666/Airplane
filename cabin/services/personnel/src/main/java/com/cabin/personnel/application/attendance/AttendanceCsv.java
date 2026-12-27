package com.cabin.personnel.application.attendance;

import com.cabin.personnel.api.dto.AttendanceDto.*;
import com.cabin.personnel.api.dto.ImportDto.Issue;
import com.cabin.personnel.api.dto.Directory;
import com.cabin.personnel.api.exception.Problem;
import com.cabin.personnel.domain.policy.AttendancePolicy;
import java.io.*;
import java.nio.charset.StandardCharsets;
import java.util.*;
import java.util.regex.Pattern;

final class AttendanceCsv {
    private static final String[] FIELDS={"attendance_id","employee_id","period_id","duty_days","absence_days",
                                          "flight_minutes","flight_count"};
    private static final Pattern ID=Pattern.compile(Directory.ID);
    private static final Pattern NUMBER=Pattern.compile("[0-9]+");
    final List<Row> rows=new ArrayList<>();
    final List<Issue> errors=new ArrayList<>();
    int total;

    AttendanceCsv(byte[] bytes) {
        try (var reader=new BufferedReader(new InputStreamReader(new ByteArrayInputStream(bytes),
                StandardCharsets.UTF_8.newDecoder()))) {
            String header=reader.readLine();
            if (header==null || !Arrays.equals(FIELDS,fields(header.replaceFirst("^\uFEFF","")))) {
                error(1,"header","INVALID_HEADER","表头与考勤模板不一致");
                return;
            }
            String line;
            Set<String> ids=new HashSet<>(), businessKeys=new HashSet<>();
            while ((line=reader.readLine())!=null) {
                if (++total>10000) {
                    total=10000;
                    error(10002,"file","ROW_LIMIT","一批最多 10000 行");
                    break;
                }
                parse(line,total+1,ids,businessKeys);
            }
            if (total==0) error(2,"file","EMPTY_FILE","缺少考勤数据");
        } catch (IOException ex) {
            error(total+2,"file","INVALID_ENCODING","文件须为 UTF-8 或 UTF-8 BOM");
        }
    }

    // 模板只含编码、月份、非负整数，允许双引号包裹，不允许字段内换行或分隔符。
    private String[] fields(String line) {
        String[] cells=line.split(",",8);
        for (int i=0;i<cells.length;i++) {
            String s=cells[i];
            if (s.length()>=2 && s.startsWith("\"") && s.endsWith("\"")) cells[i]=s.substring(1,s.length()-1);
        }
        return cells;
    }

    private void parse(String line,int n,Set<String> ids,Set<String> keys) {
        String[] c=fields(line);
        if (c.length!=7) { error(n,"row","COLUMN_COUNT","应有 7 列"); return; }
        int before=errors.size();
        for (int i=0;i<2;i++) if (!ID.matcher(c[i]).matches())
            error(n,FIELDS[i],"INVALID_ID","编码缺失或格式错误");
        AttendancePolicy period=null;
        try { period=AttendancePolicy.period(c[2]); }
        catch (Problem ex) { error(n,FIELDS[2],ex.code,ex.getMessage()); }
        int[] v=new int[4];
        for (int i=0;i<4;i++) {
            try {
                if (!NUMBER.matcher(c[i+3]).matches()) throw new NumberFormatException();
                v[i]=Integer.parseInt(c[i+3]);
            } catch (NumberFormatException ex) {
                error(n,FIELDS[i+3],"INVALID_INTEGER","必须填写非负整数");
            }
        }
        if (period!=null && (long)v[0]+v[1]>period.days())
            error(n,"duty_days","DAYS_EXCEEDED","工作与缺勤日数合计超过周期 "+period.days()+" 天");
        if (errors.size()!=before) return;
        if (!ids.add(c[0]) || !keys.add(c[1]+"/"+c[2])) {
            error(n,"employee_id","DUPLICATE_ATTENDANCE","文件内考勤编号或员工月份重复"); return;
        }
        rows.add(new Row(n,c[0],c[1],c[2],v[0],v[1],v[2],v[3]));
    }

    void error(int n,String field,String code,String message) {
        errors.add(new Issue(n,field,code,message,"VALIDATION"));
    }
}
