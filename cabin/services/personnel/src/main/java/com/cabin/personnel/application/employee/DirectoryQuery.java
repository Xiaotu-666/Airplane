package com.cabin.personnel.application.employee;

import com.cabin.personnel.api.dto.Directory.*;
import com.cabin.personnel.api.exception.Problem;
import com.cabin.personnel.infrastructure.repository.*;
import com.cabin.personnel.infrastructure.security.Actor;
import org.springframework.data.domain.*;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import java.util.List;

@Service
@Transactional(readOnly=true)
public class DirectoryQuery {
    private final Employees employees;
    private final Organizations organizations;

    public DirectoryQuery(Employees employees, Organizations organizations) {
        this.employees=employees;
        this.organizations=organizations;
    }

    private Org team(Actor actor) {
        if ("ALL".equals(actor.scope())) return null;
        String id="SELF".equals(actor.scope())
            ? employees.findById(actor.employee_id()).orElseThrow(Problem::forbidden).teamId
            : actor.team_id();
        return organizations.findById(id).filter(o -> "TEAM".equals(o.orgType))
            .map(Org::new).orElseThrow(Problem::forbidden);
    }

    public Results<Org> organizations(Actor actor, Pageable page) {
        var team=team(actor);
        if (team==null) return new Results<>(organizations.findAll(page).map(Org::new));
        var base=organizations.findById(team.parent_id()).orElseThrow(Problem::forbidden);
        var root=organizations.findById(base.parentId).orElseThrow(Problem::forbidden);
        var tree=List.of(new Org(root),new Org(base),team);
        int start=(int)Math.min(page.getOffset(),tree.size());
        return new Results<>(tree.subList(start,Math.min(tree.size(),start+page.getPageSize())),
                             page.getPageNumber()+1,page.getPageSize(),tree.size());
    }

    public Results<Staff> employees(Actor actor,String base,String team,String qualification,
                                    String status,String employee,Pageable page) {
        var scope=scope(actor,base,team,employee);
        return new Results<>(employees.search(base,scope.team(),qualification,status,scope.employee(),page).map(Staff::new));
    }

    public record Scope(String team,String employee) {}

    public Scope scope(Actor actor,String base,String team,String employee) {
        var allowed=team(actor);
        if (allowed!=null) {
            if ((base!=null && !base.equals(allowed.parent_id())) ||
                (team!=null && !team.equals(allowed.org_id()))) throw Problem.forbidden();
            team=allowed.org_id();
            if ("SELF".equals(actor.scope())) {
                if (employee!=null && !employee.equals(actor.employee_id())) throw Problem.forbidden();
                employee=actor.employee_id();
            } else if (employee!=null && !employees.findById(employee)
                .map(e -> allowed.org_id().equals(e.teamId)).orElse(false)) throw Problem.forbidden();
        }
        return new Scope(team,employee);
    }
}
