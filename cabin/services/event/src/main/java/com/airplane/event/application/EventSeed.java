package com.airplane.event.application;

import com.airplane.technical.*;
import org.springframework.boot.CommandLineRunner;
import org.springframework.core.env.Environment;
import org.springframework.stereotype.Component;
import java.nio.file.*;
import java.util.*;
import static com.airplane.technical.Values.*;

@Component
public class EventSeed implements CommandLineRunner {
    private final EventService events;
    private final SqlStore store;
    private final Environment env;
    public EventSeed(EventService events,SqlStore store,Environment env) { this.events=events;this.store=store;this.env=env; }

    @Override public void run(String... args) throws Exception {
        String path=env.getProperty("cabin.seed.dir","");
        if(path.isBlank()) return;
        Path directory=Path.of(path);
        Map<String,byte[]> inputs=new LinkedHashMap<>();
        for(String file:List.of("rules.csv","events.csv","event_reviews.csv","employees.csv"))
            inputs.put(file,Files.readAllBytes(directory.resolve(file)));
        String fingerprint=hash(inputs.entrySet().stream().map(e->map("file",e.getKey(),"hash",bytesHash(e.getValue()))).toList());
        store.atomic(()->{
            Map<String,Object> existing=store.optional("SELECT file_hash FROM event_seed WHERE seed_name='CABIN-1.1'");
            if(existing!=null) {
                if(!fingerprint.equals(text(existing,"file_hash"))) throw new IllegalStateException("Seed mismatch");
                return null;
            }
            if(store.db.queryForObject("SELECT COUNT(*) FROM events",Integer.class)!=0 || store.db.queryForObject("SELECT COUNT(*) FROM rules",Integer.class)!=0)
                throw new IllegalStateException("Historical initialization requires empty event tables");
            Map<String,Map<String,Object>> employees=new HashMap<>(), reviews=new HashMap<>();
            for(CsvFiles.Row row:CsvFiles.parse(inputs.get("employees.csv"),10000)) employees.put(text(row.fields(),"employee_id"),row.fields());
            for(CsvFiles.Row row:CsvFiles.parse(inputs.get("event_reviews.csv"),10000)) reviews.put(text(row.fields(),"event_id"),row.fields());
            for(CsvFiles.Row row:CsvFiles.parse(inputs.get("rules.csv"),10000)) events.insertRule(events.rule(row.fields()));
            for(CsvFiles.Row row:CsvFiles.parse(inputs.get("events.csv"),10000)) {
                Map<String,Object> f=row.fields(), p=EventService.person(employees,identifier(f,"employee_id"));
                String event=identifier(f,"event_id"),status=choice(f,"status","APPROVED","REJECTED","SUBMITTED","DRAFT");
                Map<String,Object> review=reviews.remove(event);
                Map<String,Object> data=events.validateEvent(f,p);
                String submitter=review!=null?text(review,"submitter_user_id"):"SEED-INITIALIZER";
                events.insertRoot(data,submitter,event,status);
                String rev=text(events.root(event),"current_revision");
                if(review!=null) {
                    if(submitter.equals(text(review,"reviewer_user_id"))||!Set.of("APPROVED","REJECTED").contains(status)
                        ||!status.equals("APPROVE".equals(text(review,"decision"))?"APPROVED":"REJECTED"))
                        throw new IllegalStateException("Historical review is inconsistent: "+event);
                    store.db.update("UPDATE event_revisions SET submitted_by=?,reviewer_id=?,review_comment=?,reviewed_at=? WHERE revision_id=?",
                        submitter,text(review,"reviewer_user_id"),text(review,"comment"),text(review,"reviewed_at"),rev);
                    store.db.update("INSERT INTO event_reviews VALUES(?,?,?,?,?,?,?,?)",text(review,"review_id"),event,rev,submitter,
                        text(review,"reviewer_user_id"),text(review,"decision"),text(review,"comment"),text(review,"reviewed_at"));
                } else if(status.equals("APPROVED")||status.equals("REJECTED")) throw new IllegalStateException("Missing historical review: "+event);
                if(status.equals("SUBMITTED")) {
                    // Resolve the team assistant from the synthetic team's identifier.
                    String team=text(p,"team_id");
                    store.db.update("UPDATE event_revisions SET submitted_by=? WHERE revision_id=?",
                        "U-TEAM_ASSISTANT-"+team.substring("TEAM-".length()),rev);
                }
                if(status.equals("APPROVED")) events.affect(data,p);
            }
            if(!reviews.isEmpty()) throw new IllegalStateException("Historical review references unknown events");
            store.db.update("INSERT INTO event_seed VALUES(?,?,?)","CABIN-1.1",fingerprint,store.now());
            return null;
        });
    }
}
