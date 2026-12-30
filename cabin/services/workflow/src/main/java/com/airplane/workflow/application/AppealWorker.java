package com.airplane.workflow.application;

import com.airplane.technical.*;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.scheduling.annotation.Scheduled;
import org.springframework.stereotype.Component;
import java.util.*;
import static com.airplane.technical.Values.*;

@Component
public class AppealWorker {
    private static final Logger LOG=LoggerFactory.getLogger(AppealWorker.class);
    private final SqlStore store;
    private final Remote remote;
    private final AppealService appeals;
    private final PublicationCoverage coverage;
    public AppealWorker(SqlStore store,Remote remote,AppealService appeals,PublicationCoverage coverage) {
        this.store=store;this.remote=remote;this.appeals=appeals;this.coverage=coverage;
    }

    @Scheduled(fixedDelayString="${cabin.appeals.poll-ms:3000}")
    public void advance() {
        for(Map<String,Object> appeal:store.rows("SELECT * FROM appeals WHERE status IN ('CORRECTION_PENDING','RECALC_PENDING') ORDER BY submitted_at,appeal_id")) {
            String id=text(appeal,"appeal_id"),trace=text(appeal,"trace_id");
            try {
                if(text(appeal,"status").equals("CORRECTION_PENDING")) findCorrection(appeal);
                else advanceCommands(appeal);
                store.db.update("UPDATE appeals SET last_error=NULL WHERE appeal_id=?",id);
            } catch(ApiError error) {
                store.db.update("UPDATE appeals SET last_error=? WHERE appeal_id=?",error.code,id);
                LOG.warn("appeal={} trace={} awaiting recovery: {}",id,trace,error.code);
            } catch(Exception error) {
                store.db.update("UPDATE appeals SET last_error='COMMAND_FAILURE' WHERE appeal_id=?",id);
                LOG.warn("appeal={} trace={} awaiting recovery: {}",id,trace,error.getClass().getSimpleName());
            }
        }
    }

    private void findCorrection(Map<String,Object> appeal) {
        String id=text(appeal,"appeal_id"),trace=text(appeal,"trace_id");
        boolean attendance="ATTENDANCE".equals(text(appeal,"correction_kind"));
        List<Map<String,Object>> corrections=items(remote.get(attendance?"personnel":"event",
            "/internal/v1/"+(attendance?"attendance-corrections":"event-corrections")+"?appeal_id="+Remote.encode(id),trace));
        if(corrections.isEmpty()) return;
        Map<String,Object> correction=corrections.getFirst();
        if(!"APPROVED".equals(text(correction,"status"))||!text(appeal,"employee_id").equals(text(correction,"employee_id")))
            throw ApiError.conflict("INVALID_CORRECTION","更正尚未生效或人员不一致");
        String revision=identifier(correction,"revision_id");
        store.atomic(()->{
            Map<String,Object> current=appeals.stored(id);
            if(!"CORRECTION_PENDING".equals(text(current,"status"))) return null;
            Map<String,Object> original=appeals.publication(text(current,"publication_id"));
            // Preserve the scope of any formal publication that a correction affects.
            Map<List<String>, String> targets=new LinkedHashMap<>();
            String oldPeriod=period(required(correction,"old_period_id")).toString();
            String newPeriod=period(required(correction,"new_period_id")).toString();
            String oldBase=identifier(correction,"old_base_id"),newBase=identifier(correction,"new_base_id");
            if(!oldPeriod.equals(text(original,"period_id")) ||
                ("BASE".equals(text(original,"scope_type")) && !oldBase.equals(text(original,"scope_id"))))
                throw ApiError.conflict("INVALID_CORRECTION","来源原月份或基地与申诉公示不符");
            target(targets,original,oldPeriod,oldBase);
            target(targets,original,newPeriod,newBase);
            for(List<String> target:targets.keySet()) {
                String command="RC-"+hash(List.of(id,revision,target)).substring(0,40);
                store.db.update("INSERT INTO appeal_commands(command_id,appeal_id,period_id,scope_type,scope_id,revision_id,state,attempt) VALUES(?,?,?,?,?,?,?,?)",
                    command,id,target.get(0),target.get(1),target.get(2),revision,"PENDING",1);
                store.db.update("INSERT INTO appeal_command_origin(command_id,version_id) VALUES(?,?)",
                    command, targets.get(target));
            }
            store.db.update("UPDATE appeals SET status='RECALC_PENDING',revision_id=?,version=version+1 WHERE appeal_id=?",revision,id);
            store.audit(Actor.internal("workflow",trace),"APPEAL",id,"CORRECTION_EFFECTIVE",integer(current,"version"),integer(current,"version")+1,current);
            return null;
        });
    }

    private void target(Map<List<String>,String> targets,Map<String,Object> original,String period,String base) {
        period(period);
        if(period.equals(text(original,"period_id")) && coverage.isCurrent(original,base)) {
            targets.put(List.of(period,text(original,"scope_type"),text(original,"scope_id")), text(original,"version_id"));
        } else addTarget(targets,original,period,base);
    }

    private void addTarget(Map<List<String>,String> targets,Map<String,Object> original,String period,String base) {
        Map<String,Object> current=coverage.current(period,base);
        if (current == null) {
            targets.putIfAbsent(List.of(period,"BASE",base),text(original,"version_id"));
        } else {
            targets.putIfAbsent(List.of(period,text(current,"scope_type"),text(current,"scope_id")),text(current,"version_id"));
        }
    }

    private void advanceCommands(Map<String,Object> appeal) {
        String id=text(appeal,"appeal_id"),trace=text(appeal,"trace_id");
        ApiError pendingError=null;
        for(var command:store.rows("SELECT * FROM appeal_commands WHERE appeal_id=? ORDER BY period_id,scope_id",id)) {
            try {
                advanceCommand(appeal,command);
            } catch(ApiError error) {
                pendingError=error;
            }
        }
        if(pendingError!=null) throw pendingError;
        closeIfRepublished(id,trace);
    }

    private void advanceCommand(Map<String,Object> appeal,Map<String,Object> command) {
        String id=text(appeal,"appeal_id"),trace=text(appeal,"trace_id");
        String cid=text(command,"command_id"),state=text(command,"state");
        if(state.equals("PENDING")) {
            int attempt=integer(command,"attempt");
            var origin = store.optional("SELECT version_id FROM appeal_command_origin WHERE command_id=?", cid);
            String originId = origin == null ? text(appeal,"target_version_id") : text(origin,"version_id");
            Map<String,Object> task=remote.post("performance","/internal/v1/correction-calculations",
                map("appeal_id",id,"revision_id",text(command,"revision_id"),"period_id",text(command,"period_id"),
                    "scope_type",text(command,"scope_type"),"scope_id",text(command,"scope_id"),
                    "rule_set_version","CABIN-1.1","original_version_id",originId),
                cid+"-"+attempt,trace);
            store.atomic(()->{
                store.db.update("UPDATE appeal_commands SET state='SENT',task_id=?,last_error=NULL WHERE command_id=? AND state='PENDING' AND attempt=?",
                    identifier(task,"task_id"),cid,attempt);
                return null;
            });
        } else if(state.equals("SENT")) {
            Map<String,Object> task=remote.get("performance","/internal/v1/calculation-tasks/"+Remote.encode(text(command,"task_id")),trace);
            String taskStatus=choice(task,"status","PENDING","RUNNING","SUCCEEDED","FAILED");
            if(taskStatus.equals("SUCCEEDED")) {
                store.db.update("UPDATE appeal_commands SET state='CALCULATED',version_id=?,last_error=NULL WHERE command_id=? AND state='SENT' AND task_id=?",
                    identifier(task,"version_id"),cid,text(command,"task_id"));
            } else if(taskStatus.equals("FAILED")) {
                store.db.update("UPDATE appeal_commands SET state='PENDING',attempt=attempt+1,last_error=?,task_id=NULL WHERE command_id=? AND state='SENT' AND task_id=?",
                    text(task,"failure_code"),cid,text(command,"task_id"));
                throw ApiError.conflict("RECALC_FAILED","复算失败，待重试");
            }
        } else if(state.equals("CALCULATED")) {
            Map<String,Object> pub=store.optional("""
                SELECT p.publication_id FROM publications p JOIN publication_effect e ON e.publication_id=p.publication_id
                WHERE p.period_id=? AND p.scope_type=? AND p.scope_id=? AND p.version_id=? AND e.activated=TRUE
                 AND p.status IN ('PUBLICIZED','FINALIZED','SUPERSEDED')
                """,text(command,"period_id"),text(command,"scope_type"),text(command,"scope_id"),text(command,"version_id"));
            if(pub!=null) store.db.update("UPDATE appeal_commands SET state='PUBLICIZED',new_publication_id=? WHERE command_id=? AND state='CALCULATED'",
                text(pub,"publication_id"),cid);
        }
    }

    private void closeIfRepublished(String id,String trace) {
        store.atomic(()->{
            Map<String,Object> current=appeals.stored(id);
            if("RECALC_PENDING".equals(text(current,"status"))&&
                store.db.queryForObject("SELECT COUNT(*) FROM appeal_commands WHERE appeal_id=?",Integer.class,id)>0&&
                store.db.queryForObject("SELECT COUNT(*) FROM appeal_commands WHERE appeal_id=? AND state<>'PUBLICIZED'",Integer.class,id)==0) {
                store.db.update("UPDATE appeals SET status='CLOSED',active_key=NULL,version=version+1 WHERE appeal_id=?",id);
                store.audit(Actor.internal("workflow",trace),"APPEAL",id,"REPUBLISHED",integer(current,"version"),integer(current,"version")+1,current);
            }
            return null;
        });
    }
}
