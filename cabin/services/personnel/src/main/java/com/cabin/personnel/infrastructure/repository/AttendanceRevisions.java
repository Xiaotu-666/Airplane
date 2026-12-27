package com.cabin.personnel.infrastructure.repository;

import com.cabin.personnel.domain.entity.AttendanceRevision;
import org.springframework.data.domain.*;
import org.springframework.data.repository.Repository;

public interface AttendanceRevisions extends Repository<AttendanceRevision,String> {
    Page<AttendanceRevision> findByAttendanceIdAndStatusOrderByRevisionNoDesc(String id,String status,Pageable page);
}
