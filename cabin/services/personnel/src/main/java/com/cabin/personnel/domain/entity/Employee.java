package com.cabin.personnel.domain.entity;

import jakarta.persistence.*;
import java.time.LocalDate;

@Entity
@Table(name="employees")
public class Employee {
    @Id public String employeeId;
    public String displayName;
    public String baseId;
    public String teamId;
    public String qualification;
    public LocalDate hireDate;
    public String status;
    @Version public Long version;
}
