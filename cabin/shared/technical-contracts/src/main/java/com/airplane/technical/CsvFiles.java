package com.airplane.technical;

import org.apache.commons.csv.*;
import java.io.*;
import java.nio.ByteBuffer;
import java.nio.charset.*;
import java.util.*;

public final class CsvFiles {
    private CsvFiles() {}
    public record Row(int rowNumber,Map<String,Object> fields) {}

    public static List<Row> parse(byte[] file,int limit) {
        try {
            String decoded=StandardCharsets.UTF_8.newDecoder().onMalformedInput(CodingErrorAction.REPORT)
                .decode(ByteBuffer.wrap(file)).toString();
            if(decoded.startsWith("\uFEFF")) decoded=decoded.substring(1);
            List<Row> result=new ArrayList<>();
            CSVFormat format=CSVFormat.DEFAULT.builder().setHeader().setSkipHeaderRecord(true).setIgnoreEmptyLines(false).get();
            try(CSVParser parser=format.parse(new StringReader(decoded))) {
                if(parser.getHeaderNames().size()!=new HashSet<>(parser.getHeaderNames()).size())
                    throw ApiError.invalid("INVALID_CSV","CSV表头存在重复字段");
                long next=2;
                for(CSVRecord line:parser) {
                    if(result.size()>=limit) throw ApiError.invalid("IMPORT_LIMIT","每批最多"+limit+"条记录");
                    if(!line.isConsistent()) throw ApiError.invalid("INVALID_CSV","CSV第"+next+"行列数不一致");
                    result.add(new Row(Math.toIntExact(next),new LinkedHashMap<>(line.toMap())));
                    next=parser.getCurrentLineNumber()+1;
                }
            }
            return result;
        } catch(ApiError e) { throw e; }
        catch(Exception e) { throw ApiError.invalid("INVALID_CSV","CSV须为合法UTF-8或UTF-8 BOM文件"); }
    }

    public static String protect(String text) {
        String s=text.stripLeading();
        return !s.isEmpty()&&"=+-@".indexOf(s.charAt(0))>=0?"'"+text:text;
    }
}
