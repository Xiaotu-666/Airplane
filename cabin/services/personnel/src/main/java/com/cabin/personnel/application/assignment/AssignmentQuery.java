package com.cabin.personnel.application.assignment;

import com.cabin.personnel.api.dto.AssignmentDto.*;
import com.cabin.personnel.api.exception.Problem;
import com.cabin.personnel.application.employee.DirectoryQuery;
import com.cabin.personnel.domain.policy.AssignmentPolicy;
import com.cabin.personnel.infrastructure.security.Actor;
import org.springframework.jdbc.core.*;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import java.util.*;
import java.time.*;
import static com.cabin.personnel.domain.policy.AssignmentPolicy.*;

@Service
@Transactional(readOnly=true)
public class AssignmentQuery {
    private final JdbcTemplate db;
    private final DirectoryQuery directory;
    public AssignmentQuery(JdbcTemplate db,DirectoryQuery directory) {this.db=db;this.directory=directory;}

    private static final RowMapper<Entry> ROW=(r,n)->new Entry(r.getString("assignment_id"),
        r.getString("employee_id"),r.getString("home_base_id"),r.getString("destination_base_id"),
        r.getString("position_code"),display(r.getObject("start_at",LocalDateTime.class)),
        display(r.getObject("end_at",LocalDateTime.class)),r.getString("status"),r.getLong("version"),
        r.getString("submitter_id"),r.getString("source_kind"));

    public Listing list(Actor actor,String employee,String destination,String status,LocalDate first,LocalDate last,
                        int page,int size,boolean timeline) {
        if (page<1 || size<1 || size>100) throw Problem.invalid("分页参数无效");
        if (first!=null && last!=null && first.isAfter(last)) throw Problem.invalid("查询开始日期晚于结束日期");
        var scope=directory.scope(actor,null,null,employee);
        var args=new ArrayList<Object>();
        String sql=" FROM assignments a JOIN employees e ON a.employee_id=e.employee_id WHERE 1=1";
        if (scope.team()!=null) {sql+=" AND e.team_id=?";args.add(scope.team());}
        if (scope.employee()!=null) {sql+=" AND a.employee_id=?";args.add(scope.employee());}
        if (destination!=null) {sql+=" AND a.destination_base_id=?";args.add(destination);}
        if (status!=null) {sql+=" AND a.status=?";args.add(status);}
        if (first!=null) {sql+=" AND a.end_at>=?";args.add(first.atStartOfDay().minusHours(8));}
        if (last!=null) {sql+=" AND a.start_at<?";args.add(last.plusDays(1).atStartOfDay().minusHours(8));}
        long count=db.queryForObject("SELECT COUNT(*)"+sql,Long.class,args.toArray());
        args.add(size);args.add((page-1L)*size);
        String order=timeline?" ORDER BY a.start_at,a.assignment_id":" ORDER BY a.start_at DESC,a.assignment_id";
        var items=db.query("SELECT a.*"+sql+order+" LIMIT ? OFFSET ?",ROW,args.toArray());
        Map<String,List<String>> actions=new LinkedHashMap<>();
        for(var e:items) actions.put(e.assignment_id(),AssignmentPolicy.actions(actor,e));
        var bases=db.query("SELECT org_id,org_name FROM organizations WHERE org_type='BASE' ORDER BY org_id",
            (r,n)->new Destination(r.getString(1),r.getString(2)));
        return new Listing(items,page,size,count,actions,"TEAM_ASSISTANT".equals(actor.role()),bases);
    }

    public Entry find(Actor actor,String id) {
        Entry e=db.query("SELECT * FROM assignments WHERE assignment_id=?",ROW,id).stream().findFirst()
            .orElseThrow(()->new Problem(404,"UNKNOWN_ASSIGNMENT","派驻记录不存在"));
        directory.scope(actor,null,null,e.employee_id());
        return e;
    }

    public List<Review> history(Actor actor,String id) {
        find(actor,id);
        return db.query("""
            SELECT * FROM assignment_reviews WHERE assignment_id=? ORDER BY expected_version,review_id
            """,(r,n)->new Review(r.getString("action"),r.getString("actor_id"),r.getString("from_status"),
            r.getString("to_status"),r.getString("comment"),r.getLong("expected_version"),
            display(r.getObject("reviewed_at",LocalDateTime.class)),r.getString("trace_id")),id);
    }

    public List<Entry> conflicts(Actor actor,String employee,String start,String end) {
        directory.scope(actor,null,null,employee);
        var a=utc(start);var b=utc(end);
        interval(a,b);
        return overlaps(employee,a,b);
    }

    List<Entry> overlaps(String employee,LocalDateTime start,LocalDateTime end) {
        return db.query("""
            SELECT * FROM assignments WHERE employee_id=? AND status='APPROVED'
            AND start_at<=? AND end_at>=? ORDER BY start_at,assignment_id
            """,ROW,employee,end,start);
    }
}
