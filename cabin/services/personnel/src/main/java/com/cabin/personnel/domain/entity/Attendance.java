package com.cabin.personnel.domain.entity;

import jakarta.persistence.*;

@Entity
@Table(name="attendance")
public class Attendance {
    @Id public String attendanceId;
    public String employeeId;
    public String periodId;
    public String activeRevisionId;
    @Version public Long version;
}
