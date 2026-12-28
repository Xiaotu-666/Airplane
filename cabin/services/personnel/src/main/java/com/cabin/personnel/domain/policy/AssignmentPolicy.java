package com.cabin.personnel.domain.policy;

import com.cabin.personnel.api.exception.Problem;
import com.cabin.personnel.api.dto.AssignmentDto.Entry;
import com.cabin.personnel.infrastructure.security.Actor;
import java.time.*;
import java.time.format.DateTimeFormatter;
import java.util.List;

public final class AssignmentPolicy {
    public static final ZoneOffset LOCAL=ZoneOffset.ofHours(8);
    public static LocalDateTime utc(String time) {
        try {
            var t=OffsetDateTime.parse(time).withOffsetSameInstant(ZoneOffset.UTC);
            if (t.getNano()%1000!=0 || t.getYear()<1000 || t.getYear()>9999) throw Problem.invalid("时间超出支持范围或精度超过微秒");
            return t.toLocalDateTime();
        } catch (DateTimeException e) { throw new Problem(422,"INVALID_DATE","请输入带时区的 ISO 日期时间"); }
    }
    public static String display(LocalDateTime time) {
        return time.atOffset(ZoneOffset.UTC).withOffsetSameInstant(LOCAL).format(DateTimeFormatter.ISO_OFFSET_DATE_TIME);
    }
    public static void interval(LocalDateTime start,LocalDateTime end) {
        if (start.isAfter(end)) throw new Problem(422,"INVALID_RANGE","派驻开始时间不能晚于结束时间");
    }
    public static List<String> actions(Actor actor,Entry e) {
        boolean owner=actor.subject_id().equals(e.submitter_id());
        if ("TEAM_ASSISTANT".equals(actor.role()) && owner) {
            if ("DRAFT".equals(e.status())) return List.of("SUBMIT","CANCEL");
            if ("SUBMITTED".equals(e.status())) return List.of("CANCEL");
        }
        if ("TEAM_LEADER".equals(actor.role()) && !owner) {
            if ("SUBMITTED".equals(e.status())) return List.of("APPROVE","REJECT");
            if ("APPROVED".equals(e.status())) return List.of("CANCEL");
        }
        return List.of();
    }
}
