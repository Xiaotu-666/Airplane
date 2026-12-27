package com.cabin.personnel.domain.policy;

import com.cabin.personnel.api.exception.Problem;
import java.time.YearMonth;
import java.time.LocalDate;
import java.time.temporal.ChronoUnit;

public record AttendancePolicy(LocalDate start,LocalDate end) {
    // CABIN-1.1 发布的 12 个考核月，绩效服务拥有周期主数据。
    public static final java.util.List<String> MONTHS=java.util.stream.IntStream.rangeClosed(1,12)
        .mapToObj(month->YearMonth.of(2025,month).toString()).toList();

    public static AttendancePolicy period(String id) {
        if (id==null || !MONTHS.contains(id))
            throw new Problem(422,"UNKNOWN_PERIOD","考核月须在 2025-01 至 2025-12 内");
        var month=YearMonth.parse(id);
        return new AttendancePolicy(month.minusMonths(1).atDay(26),month.atDay(25));
    }

    public long days() { return ChronoUnit.DAYS.between(start,end)+1; }
}
