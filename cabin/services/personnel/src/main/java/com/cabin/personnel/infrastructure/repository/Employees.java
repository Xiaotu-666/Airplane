package com.cabin.personnel.infrastructure.repository;

import com.cabin.personnel.domain.entity.Employee;
import org.springframework.data.jpa.repository.*;
import org.springframework.data.domain.*;

public interface Employees extends JpaRepository<Employee,String> {
    @Query("""
        select e from Employee e where (:base is null or e.baseId=:base)
          and (:team is null or e.teamId=:team)
          and (:qualification is null or e.qualification=:qualification)
          and (:status is null or e.status=:status)
          and (:employee is null or e.employeeId=:employee)
        order by e.employeeId
        """)
    Page<Employee> search(String base, String team, String qualification, String status,
                          String employee, Pageable pageable);
}
