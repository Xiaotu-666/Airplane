package com.cabin.personnel.domain.entity;

import jakarta.persistence.*;

@Entity
@Table(name="attendance_revision")
public class AttendanceRevision {
    @Id public String revisionId;
    public String attendanceId;
    public long revisionNo;
    public String previousRevisionId;
    public int dutyDays;
    public int absenceDays;
    public int flightMinutes;
    public int flightCount;
    public String status;
    public String sourceKind;
    @Version public Long version;
}
