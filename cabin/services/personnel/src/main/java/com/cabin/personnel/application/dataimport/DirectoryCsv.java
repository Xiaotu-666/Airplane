package com.cabin.personnel.application.dataimport;

import com.cabin.personnel.api.dto.ImportDto.Issue;
import java.io.*;
import java.nio.charset.StandardCharsets;
import java.util.*;

final class DirectoryCsv {
    static final String EMPLOYEES="employee_id,display_name,base_id,team_id,qualification,hire_date,status";
    static final String ASSIGNMENTS="assignment_id,employee_id,home_base_id,destination_base_id,position_code,start_at,end_at,status";
    final List<Row> rows=new ArrayList<>();
    final List<Issue> errors=new ArrayList<>();
    int total;

    record Row(int row_number,Map<String,String> values) {
        String get(String field) {return values.get(field);}
    }

    DirectoryCsv(byte[] bytes,boolean staff) {
        var names=List.of((staff?EMPLOYEES:ASSIGNMENTS).split(","));
        try (var reader=new BufferedReader(new InputStreamReader(new ByteArrayInputStream(bytes),
                StandardCharsets.UTF_8.newDecoder()))) {
            String header=reader.readLine();
            if (header==null || !names.equals(parse(header.replaceFirst("^\uFEFF","")))) {
                error(1,"header","INVALID_HEADER","表头与模板不一致");
                return;
            }
            String line;
            while ((line=reader.readLine())!=null) {
                if (total==10000) {
                    error(10002,"file","ROW_LIMIT","每批最多 10000 条记录");
                    break;
                }
                int n=++total+1;
                var cells=parse(line);
                if (cells==null || cells.size()!=names.size()) {
                    error(n,"row","INVALID_ROW","请检查列数、引号或字段内换行");
                    continue;
                }
                Map<String,String> fields=new LinkedHashMap<>();
                for(int i=0;i<cells.size();i++) fields.put(names.get(i),cells.get(i));
                rows.add(new Row(n,fields));
            }
            if (total==0) error(2,"file","EMPTY_FILE","没有可导入的数据");
        } catch (IOException ex) {
            error(total+2,"file","INVALID_ENCODING","文件必须是 UTF-8 或 UTF-8 BOM");
        }
    }

    // 模板字段均为单行，支持带逗号的姓名及双引号转义。
    private static List<String> parse(String line) {
        List<String> out=new ArrayList<>();
        int i=0;
        while(out.size()<9) {
            if(i<line.length() && line.charAt(i)=='"') {
                i++;
                var text=new StringBuilder();
                while(true) {
                    if(i==line.length()) return null;
                    char c=line.charAt(i++);
                    if(c!='"') text.append(c);
                    else if(i<line.length() && line.charAt(i)=='"') {text.append('"');i++;}
                    else break;
                }
                out.add(text.toString());
            } else {
                int start=i;
                while(i<line.length() && line.charAt(i)!=',') {
                    if(line.charAt(i)=='"') return null;
                    i++;
                }
                out.add(line.substring(start,i));
            }
            if(i==line.length()) return out;
            if(line.charAt(i++)!=',') return null;
        }
        return null;
    }

    void error(int n,String field,String code,String message) {
        errors.add(new Issue(n,field,code,message,"VALIDATION"));
    }
}
