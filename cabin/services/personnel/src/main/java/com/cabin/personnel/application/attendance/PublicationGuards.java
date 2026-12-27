package com.cabin.personnel.application.attendance;

import com.cabin.personnel.api.exception.Problem;
import com.cabin.personnel.application.snapshot.PersonnelSnapshots;
import com.cabin.personnel.infrastructure.client.WorkflowClient;
import jakarta.validation.constraints.*;
import java.util.*;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.scheduling.annotation.*;
import org.springframework.stereotype.Service;
import org.springframework.transaction.TransactionDefinition;
import org.springframework.transaction.support.TransactionTemplate;
import org.springframework.transaction.PlatformTransactionManager;
import static com.cabin.personnel.api.dto.Directory.ID;

@Service
@EnableScheduling
public class PublicationGuards {
    private final JdbcTemplate db;
    private final PersonnelSnapshots snapshots;
    private final WorkflowClient workflow;
    private final TransactionTemplate tx;
    private static final org.slf4j.Logger LOG=org.slf4j.LoggerFactory.getLogger(PublicationGuards.class);
    public PublicationGuards(JdbcTemplate db,PersonnelSnapshots snapshots,WorkflowClient workflow,PlatformTransactionManager manager) {
        this.db=db;
        this.snapshots=snapshots;
        this.workflow=workflow;
        tx=new TransactionTemplate(manager);
        tx.setIsolationLevel(TransactionDefinition.ISOLATION_READ_COMMITTED);
    }

    public record Request(@NotNull @Pattern(regexp=ID) String command_id,@NotBlank String period_id,
                          @NotBlank String scope_type,@NotNull @Pattern(regexp=ID) String scope_id,
                          @NotNull @Pattern(regexp="[a-f0-9]{64}") String expected_source_version) {}
    public record Guard(String guard_id,Request request,String status,String terminal_status) {}

    private Guard find(boolean byCommand,String id,boolean lock) {
        return db.query("SELECT * FROM publication_guard WHERE owner='workflow' AND "+
            (byCommand?"command_id":"guard_id")+"=?"+(lock?" FOR UPDATE":""),
            (rs,n)->new Guard(rs.getString("guard_id"),new Request(rs.getString("command_id"),
                rs.getString("period_id"),rs.getString("scope_type"),rs.getString("scope_id"),
                rs.getString("source_version")),rs.getString("status"),rs.getString("terminal_status")),id)
            .stream().findFirst().orElseThrow(()->new Problem(404,"NOT_FOUND","公示保护不存在"));
    }
    public Guard get(String id) {return find(false,id,false);}

    public Guard acquire(Request r,String trace) {
        return tx.execute(t->{
            String id=UUID.randomUUID().toString();
            db.update("""
                INSERT INTO publication_guard(guard_id,command_id,owner,period_id,scope_type,scope_id,source_version)
                VALUES(?,?,'workflow',?,?,?,?) ON DUPLICATE KEY UPDATE command_id=publication_guard.command_id
                """,id,r.command_id(),r.period_id(),r.scope_type(),r.scope_id(),r.expected_source_version());
            Guard saved=find(true,r.command_id(),true);
            if (!saved.request().equals(r)) throw new Problem(409,"IDEMPOTENCY_CONFLICT","命令与原保护范围或版本不符");
            if (!id.equals(saved.guard_id())) return saved;
            String base=PersonnelSnapshots.base(r.scope_type(),r.scope_id());
            com.cabin.personnel.domain.policy.AttendancePolicy.period(r.period_id());
            // ALL 包含暂无参评人的基地，防止保护期间新增参评人。
            var bases=db.queryForList("""
                SELECT org_id FROM organizations WHERE org_type='BASE' AND (? IS NULL OR org_id=?) ORDER BY org_id
                """,String.class,base,base);
            for (String b:bases) {
                db.update("""
                    INSERT INTO scope_guard(base_id,period_id) VALUES(?,?)
                    ON DUPLICATE KEY UPDATE source_version=scope_guard.source_version
                    """,b,r.period_id());
                int changed=db.update("""
                    UPDATE scope_guard SET command_id=?,guard_token=?,guard_owner='workflow',acquired_at=UTC_TIMESTAMP(6)
                    WHERE base_id=? AND period_id=? AND command_id IS NULL
                    """,r.command_id(),id,b,r.period_id());
                if (changed!=1) throw new Problem(409,"SOURCE_BUSY","已有公示命令正在保护来源");
            }
            var current=snapshots.version(r.period_id(),r.scope_type(),r.scope_id());
            if (!r.expected_source_version().equals(current.source_version()))
                throw new Problem(409,"SOURCE_STALE","来源版本已变化，请重新核算");
            audit(saved,trace);
            return saved;
        });
    }

    public Guard release(String id,String command,String trace) {
        Guard g=get(id);
        if (!g.request().command_id().equals(command)) throw Problem.forbidden();
        if ("RELEASED".equals(g.status())) return g;
        String terminal=workflow.terminal(command,trace);
        return tx.execute(t->{
            Guard current=find(false,id,true);
            if ("RELEASED".equals(current.status())) return current;
            int changed=db.update("""
                UPDATE scope_guard SET command_id=NULL,guard_token=NULL,guard_owner=NULL,acquired_at=NULL
                WHERE command_id=? AND guard_token=? AND guard_owner='workflow'
                """,command,id);
            if (changed==0) throw new Problem(409,"GUARD_MISMATCH","保护记录不一致");
            db.update("""
                UPDATE publication_guard SET status='RELEASED',terminal_status=?,released_at=UTC_TIMESTAMP(6)
                WHERE guard_id=?
                """,terminal,id);
            Guard released=get(id);
            audit(released,trace);
            return released;
        });
    }

    private void audit(Guard g,String trace) {
        db.update("""
            INSERT INTO audit_log(audit_id,actor_id,actor_kind,action,resource_type,resource_id,after_data,trace_id)
            VALUES(?,'workflow','SERVICE',?,'PUBLICATION_GUARD',?,JSON_OBJECT('command_id',?,'terminal',?,'source_version',?),?)
            """,UUID.randomUUID().toString(),"GUARD_"+g.status(),g.guard_id(),g.request().command_id(),
            g.terminal_status(),g.request().expected_source_version(),trace);
    }

    @Scheduled(fixedDelayString="${GUARD_RECOVERY_MS:60000}")
    public void recover() {
        for (var id:db.queryForList("SELECT guard_id FROM publication_guard WHERE status='HELD'",String.class)) {
            try {release(id,get(id).request().command_id(),UUID.randomUUID().toString());}
            catch (Problem e) {
                if (!"COMMAND_PENDING".equals(e.code)) LOG.warn("公示保护保留 {} {}",id,e.code);
            }
        }
    }
}
