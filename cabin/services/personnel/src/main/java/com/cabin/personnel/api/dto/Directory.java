package com.cabin.personnel.api.dto;

import com.cabin.personnel.domain.entity.*;
import jakarta.validation.constraints.*;
import java.time.LocalDate;
import java.util.List;
import org.springframework.data.domain.Page;

public class Directory {
    public static final String ID = "[A-Za-z0-9][A-Za-z0-9_-]{0,63}";
    public static final String QUALIFICATION = "MANAGER|CABIN|CREW|PROBATION|TRAINEE";
    public static final String STATUS = "ACTIVE|INACTIVE";

    public record Org(@NotNull @Pattern(regexp=ID) String org_id,
                      @Pattern(regexp=ID) String parent_id,
                      @NotNull @Pattern(regexp="COMPANY|BASE|TEAM") String org_type,
                      @NotBlank @Size(max=300) String org_name) {
        public Org(Organization o) { this(o.orgId,o.parentId,o.orgType,o.orgName); }
    }
    public record Edit(@NotNull @Pattern(regexp=ID) String employee_id,
                       @NotBlank @Size(max=300) String display_name,
                       @NotNull @Pattern(regexp=ID) String base_id,
                       @NotNull @Pattern(regexp=ID) String team_id,
                       @NotNull @Pattern(regexp=QUALIFICATION) String qualification,
                       @NotNull LocalDate hire_date,
                       @NotNull @Pattern(regexp=STATUS) String status,
                       @PositiveOrZero Long expected_version) {}
    public record Staff(String employee_id,String display_name,String base_id,String team_id,
                        String qualification,LocalDate hire_date,String status,long version) {
        public Staff(Employee e) {
            this(e.employeeId,e.displayName,e.baseId,e.teamId,e.qualification,e.hireDate,e.status,e.version);
        }
    }
    public record Results<T>(List<T> items,int page,int page_size,long total) {
        public Results(Page<T> p) { this(p.getContent(),p.getNumber()+1,p.getSize(),p.getTotalElements()); }
    }
}
