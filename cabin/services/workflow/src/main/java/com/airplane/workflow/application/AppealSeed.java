package com.airplane.workflow.application;

import com.airplane.technical.*;
import org.springframework.boot.CommandLineRunner;
import org.springframework.core.env.Environment;
import org.springframework.stereotype.Component;
import java.nio.file.*;
import java.util.*;
import static com.airplane.technical.Values.*;

@Component
public class AppealSeed implements CommandLineRunner {
    private final SqlStore store;
    private final Remote remote;
    private final Environment env;
    public AppealSeed(SqlStore store,Remote remote,Environment env) { this.store=store;this.remote=remote;this.env=env; }

    @Override public void run(String... args) throws Exception {
        String path=env.getProperty("cabin.seed.dir","");
        if(path.isBlank()) return;
        Path dir=Path.of(path);
        byte[] pubs=Files.readAllBytes(dir.resolve("publications.csv"));
        byte[] appeals=Files.readAllBytes(dir.resolve("appeals.csv"));
        byte[] employees=Files.readAllBytes(dir.resolve("employees.csv"));
        String hash=hash(List.of(bytesHash(pubs),bytesHash(appeals),bytesHash(employees)));
        Map<String,Object> existing=store.optional("SELECT file_hash FROM workflow_d_seed WHERE seed_name='CABIN-1.1'");
        if(existing!=null) {
            if(!hash.equals(text(existing,"file_hash"))) throw new IllegalStateException("Seed mismatch");
            return;
        }
        Map<String,Map<String,Object>> people=new HashMap<>();
        CsvFiles.parse(employees,10000).forEach(row->people.put(text(row.fields(),"employee_id"),row.fields()));
        List<Map<String,Object>> publications=new ArrayList<>();
        String trace=id("SEED");
        for(CsvFiles.Row row:CsvFiles.parse(pubs,10000)) {
            Map<String,Object> p=row.fields();
            Map<String,Object> version=remote.get("performance","/internal/v1/result-versions/by-business-version?period_id="+
                Remote.encode(text(p,"period_id"))+"&scope_type="+Remote.encode(text(p,"scope_type"))+"&scope_id="+
                Remote.encode(text(p,"scope_id"))+"&result_version="+Remote.encode(text(p,"result_version")),trace);
            p.put("version_id",identifier(version,"version_id"));
            publications.add(p);
        }
        store.atomic(()->{
            if(store.db.queryForObject("SELECT COUNT(*) FROM appeals",Integer.class)!=0 || store.db.queryForObject("SELECT COUNT(*) FROM publications",Integer.class)!=0)
                throw new IllegalStateException("History initialization requires empty workflow publication and appeal tables");
            for(Map<String,Object> p:publications) {
                store.db.update("INSERT INTO publications VALUES(?,?,?,?,?,?,?,?,?,?,?)",text(p,"publication_id"),text(p,"period_id"),
                    text(p,"scope_type"),text(p,"scope_id"),integer(p,"result_version"),text(p,"version_id"),text(p,"status"),text(p,"start_at"),text(p,"end_at"),text(p,"approved_by"),1);
            }
            for(CsvFiles.Row row:CsvFiles.parse(appeals,10000)) {
                Map<String,Object> r=row.fields(), p=people.get(text(r,"employee_id"));
                if(p==null) throw new IllegalStateException("Unknown historical appellant");
                Map<String,Object> pub=store.one("SELECT * FROM publications WHERE publication_id=?",text(r,"publication_id"));
                String status=choice(r,"status","SUBMITTED","REJECTED");
                store.db.update("""
                    INSERT INTO appeals(appeal_id,publication_id,target_version_id,employee_id,base_id,team_id,submitted_at,
                     reason,status,version,active_key,resolution,trace_id) VALUES(?,?,?,?,?,?,?,?,?,?,?,?,?)
                    """,text(r,"appeal_id"),text(pub,"publication_id"),text(pub,"version_id"),text(r,"employee_id"),text(p,"base_id"),text(p,"team_id"),
                    text(r,"submitted_at"),text(r,"reason"),status,1,status.equals("SUBMITTED")?hash(List.of(text(pub,"publication_id"),text(r,"employee_id"))):null,
                    text(r,"resolution"),trace);
            }
            store.db.update("INSERT INTO workflow_d_seed VALUES(?,?,?)","CABIN-1.1",hash,store.now());
            return null;
        });
    }
}
