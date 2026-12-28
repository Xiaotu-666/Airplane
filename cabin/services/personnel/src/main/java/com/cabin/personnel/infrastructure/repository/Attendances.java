package com.cabin.personnel.infrastructure.repository;

import com.cabin.personnel.domain.entity.*;
import java.util.List;
import java.time.LocalDate;
import org.springframework.data.domain.*;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.Repository;
import java.util.Optional;

public interface Attendances extends Repository<Attendance,String> {
    Optional<Attendance> findById(String id);

    @Query("""
        select a,e,r from Attendance a join Employee e on e.employeeId=a.employeeId
        join AttendanceRevision r on r.revisionId=a.activeRevisionId and r.status='APPROVED'
        where (:period is null or a.periodId=:period) and (:base is null or e.baseId=:base)
          and (:team is null or e.teamId=:team) and (:employee is null or e.employeeId=:employee)
        order by a.periodId desc, a.employeeId
        """)
    Page<Object[]> current(String period,String base,String team,String employee,Pageable page);

    @Query("""
        select e from Employee e where e.status='ACTIVE' and e.hireDate<=:endDate
          and (:base is null or e.baseId=:base) and (:team is null or e.teamId=:team)
          and (:employee is null or e.employeeId=:employee)
          and not exists (select a.attendanceId from Attendance a join AttendanceRevision r
              on a.activeRevisionId=r.revisionId and r.status='APPROVED'
              where a.employeeId=e.employeeId and a.periodId=:period)
        order by e.employeeId
        """)
    List<Employee> missing(String period,LocalDate endDate,String base,String team,String employee);
}
