package com.cabin.personnel.application.attendance;

import com.cabin.personnel.api.dto.AttendanceDto.*;
import com.cabin.personnel.api.dto.Directory.Results;
import com.cabin.personnel.api.exception.Problem;
import com.cabin.personnel.application.employee.DirectoryQuery;
import com.cabin.personnel.domain.entity.*;
import com.cabin.personnel.domain.policy.AttendancePolicy;
import com.cabin.personnel.infrastructure.repository.*;
import com.cabin.personnel.infrastructure.security.Actor;
import org.springframework.data.domain.Pageable;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

@Service
@Transactional(readOnly=true)
public class AttendanceQuery {
    private final DirectoryQuery directory;
    private final Attendances records;
    private final AttendanceRevisions revisions;
    private final Organizations organizations;

    public AttendanceQuery(DirectoryQuery directory,Attendances records,AttendanceRevisions revisions,
                           Organizations organizations) {
        this.directory=directory;
        this.records=records;
        this.revisions=revisions;
        this.organizations=organizations;
    }

    public Results<Item> current(Actor actor,String period,String base,String team,String employee,Pageable page) {
        if (period!=null) AttendancePolicy.period(period);
        var scope=directory.scope(actor,base,team,employee);
        return new Results<>(records.current(period,base,scope.team(),scope.employee(),page)
            .map(r -> new Item((Attendance)r[0],(Employee)r[1],(AttendanceRevision)r[2])));
    }

    public Results<Revision> history(Actor actor,String id,Pageable page) {
        var a=records.findById(id).orElseThrow(() -> new Problem(404,"UNKNOWN_ATTENDANCE","考勤不存在"));
        directory.scope(actor,null,null,a.employeeId);
        return new Results<>(revisions.findByAttendanceIdAndStatusOrderByRevisionNoDesc(id,"APPROVED",page)
            .map(r -> new Revision(r.revisionId,r.revisionNo,r.dutyDays,r.absenceDays,r.flightMinutes,
                r.flightCount,r.sourceKind,r.revisionId.equals(a.activeRevisionId))));
    }

    public Coverage coverage(Actor actor,String period,String base,String team) {
        var policy=AttendancePolicy.period(period);
        var scope=directory.scope(actor,base,team,null);
        if (base!=null && organizations.findById(base).filter(o -> "BASE".equals(o.orgType)).isEmpty())
            throw Problem.invalid("基地不存在");
        if (team!=null && organizations.findById(team).filter(o -> "TEAM".equals(o.orgType)
                && (base==null || base.equals(o.parentId))).isEmpty())
            throw Problem.invalid("乘务队不存在或与基地不匹配");
        var missing=records.missing(period,policy.end(),base,scope.team(),scope.employee()).stream()
            .map(e -> new Missing(e.employeeId,e.displayName,e.teamId)).toList();
        return new Coverage(period,policy.days(),missing.isEmpty(),missing.isEmpty()?"OK":"MISSING_ATTENDANCE",missing);
    }
}
