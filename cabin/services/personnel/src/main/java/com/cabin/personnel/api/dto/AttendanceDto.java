package com.cabin.personnel.api.dto;

import com.cabin.personnel.domain.entity.*;
import java.util.List;

public class AttendanceDto {
    public record Item(String attendance_id,String employee_id,String display_name,String base_id,String team_id,
                       String period_id,int duty_days,int absence_days,int flight_minutes,int flight_count,
                       long version,String attendance_revision_id,boolean eligible,boolean full_attendance) {
        public Item(Attendance a,Employee e,AttendanceRevision r) {
            this(a.attendanceId,e.employeeId,e.displayName,e.baseId,e.teamId,a.periodId,r.dutyDays,
                r.absenceDays,r.flightMinutes,r.flightCount,a.version,r.revisionId,r.dutyDays>0,
                r.dutyDays>0 && r.absenceDays==0);
        }
    }
    public record Revision(String revision_id,long revision_no,int duty_days,int absence_days,
                           int flight_minutes,int flight_count,String source_kind,boolean active) {}
    public record Missing(String employee_id,String display_name,String team_id) {}
    public record Coverage(String period_id,long period_days,boolean ready,String code,List<Missing> missing) {}
    public record Row(int row_number,String attendance_id,String employee_id,String period_id,
                      int duty_days,int absence_days,int flight_minutes,int flight_count) {}
    public record Issue(int row_number,String field,String code,String message,String stage) {}
    public record Batch(String batch_id,String status,int total_rows,List<Issue> errors,List<Row> preview) {}
}
