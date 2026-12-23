package com.airplane.technical;

import tools.jackson.core.type.TypeReference;
import tools.jackson.databind.json.JsonMapper;

import java.math.BigDecimal;
import java.nio.charset.StandardCharsets;
import java.security.MessageDigest;
import java.time.LocalDate;
import java.time.YearMonth;
import java.util.*;

public final class Values {
    private Values() {}
    public static final JsonMapper JSON = JsonMapper.builder().build();

    public static Map<String,Object> map(Object... pairs) {
        Map<String,Object> result = new LinkedHashMap<>();
        for (int i=0; i<pairs.length; i+=2) result.put((String)pairs[i], pairs[i+1]);
        return result;
    }

    public static String text(Map<String,?> row, String name) {
        Object value = row.get(name);
        return value == null ? "" : value.toString();
    }

    public static String required(Map<String,?> row, String name) {
        String value = text(row,name).strip();
        if (value.isEmpty()) throw new ApiError(422,"REQUIRED_FIELD",name+"不能为空",map("field",name));
        if (value.length()>2000) throw new ApiError(422,"INVALID_FIELD",name+"过长",map("field",name));
        return value;
    }

    public static String identifier(Map<String,?> row, String name) {
        String value = required(row,name);
        if (!value.matches("[A-Za-z0-9._:-]{1,100}"))
            throw new ApiError(422,"INVALID_FIELD",name+"格式非法",map("field",name));
        return value;
    }

    public static String choice(Map<String,?> data, String field, String... allowed) {
        String value = required(data,field);
        if (!Arrays.asList(allowed).contains(value)) throw new ApiError(422,"INVALID_ENUM",field+"取值非法",map("field",field));
        return value;
    }

    public static int integer(Map<String,?> row,String name) {
        try {
            return new BigDecimal(required(row,name)).intValueExact();
        } catch (ArithmeticException | NumberFormatException e) {
            throw ApiError.invalid("INVALID_NUMBER",name+"须为整数");
        }
    }

    public static LocalDate date(Map<String,?> row,String field) {
        try {
            return LocalDate.parse(required(row,field));
        } catch (java.time.DateTimeException e) {
            throw new ApiError(422,"INVALID_DATE",field+"须为合法ISO日期",map("field",field));
        }
    }

    public static YearMonth period(String period) {
        try {
            return YearMonth.parse(period);
        } catch (java.time.DateTimeException e) {
            throw ApiError.invalid("INVALID_DATE","考核月格式须为YYYY-MM");
        }
    }

    public static String accountingPeriod(LocalDate date) {
        return YearMonth.from(date.getDayOfMonth()>=26?date.plusMonths(1):date).toString();
    }

    public static String decimal(Map<String,?> row,String field) {
        try {
            BigDecimal n=new BigDecimal(required(row,field)).setScale(2,java.math.RoundingMode.UNNECESSARY);
            if (n.precision()>10) throw new ArithmeticException();
            return n.toPlainString();
        } catch (ArithmeticException | NumberFormatException e) {
            throw new ApiError(422,"INVALID_POINTS","分值须为DECIMAL(10,2)",map("field",field));
        }
    }

    public static String id(String prefix) {
        return prefix+"-"+UUID.randomUUID();
    }

    public static String json(Object value) {
        return JSON.writeValueAsString(value);
    }

    public static Map<String,Object> object(String value) {
        return JSON.readValue(value,new TypeReference<Map<String,Object>>(){});
    }

    public static List<Map<String,Object>> objects(String value) {
        return JSON.readValue(value,new TypeReference<List<Map<String,Object>>>(){});
    }

    @SuppressWarnings("unchecked")
    public static Map<String,Object> nested(Map<String,Object> data,String field) {
        if (!(data.get(field) instanceof Map<?,?> m)) throw ApiError.invalid("REQUIRED_FIELD",field+"须为对象");
        return (Map<String,Object>)m;
    }

    @SuppressWarnings("unchecked")
    public static List<Map<String,Object>> items(Map<String,Object> data) {
        if (!(data.get("items") instanceof List<?> list))
            throw new ApiError(503,"DEPENDENCY_UNAVAILABLE","依赖响应缺少items");
        return list.stream().map(x -> (Map<String,Object>)x).toList();
    }

    private static Object canonical(Object value) {
        if (value instanceof Map<?,?> m) {
            Map<String,Object> sorted = new TreeMap<>();
            m.forEach((k,v)->sorted.put(k.toString(),canonical(v)));
            return sorted;
        }
        if (value instanceof List<?> list) return list.stream().map(Values::canonical).toList();
        return value;
    }

    public static String hash(Object value) {
        return bytesHash(json(canonical(value)).getBytes(StandardCharsets.UTF_8));
    }

    public static String bytesHash(byte[] bytes) {
        try {
            return HexFormat.of().formatHex(MessageDigest.getInstance("SHA-256").digest(bytes));
        } catch (java.security.NoSuchAlgorithmException e) {
            throw new IllegalStateException(e);
        }
    }

    public static Map<String,Object> page(List<?> list,int page,int size) {
        checkPage(page,size);
        int from=(int)Math.min((long)(page-1)*size,list.size());
        int to=Math.min(from+size,list.size());
        return map("items",list.subList(from,to),"page",page,"page_size",size,"total",list.size());
    }

    public static void checkPage(int page,int size) {
        if (page<1||size<1||size>100) throw ApiError.invalid("INVALID_PAGE","page>=1，page_size为1至100");
    }

    public static void version(Map<String,Object> command,int actual) {
        if(integer(command,"expected_version")!=actual) throw ApiError.conflict("VERSION_CONFLICT","版本已经变化，请刷新后重试");
    }
}
