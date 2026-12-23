package com.airplane.workflow;

import com.airplane.technical.CsvFiles;
import com.airplane.technical.Values;
import com.airplane.workflow.application.AppealService;
import org.junit.jupiter.api.Test;
import java.nio.file.Files;
import java.nio.file.Path;
import java.time.OffsetDateTime;
import java.util.Map;
import static org.junit.jupiter.api.Assertions.*;

class PublicationClockTest {
    @Test void specificationClockCases() throws Exception {
        Path repo=Path.of("").toAbsolutePath().resolve("../../..").normalize();
        try(var folders=Files.list(repo)) {
            Path source=folders.filter(p->p.getFileName().toString().endsWith("最终发放版")).findFirst().orElseThrow();
            for(CsvFiles.Row r:CsvFiles.parse(Files.readAllBytes(source.resolve("02_数据包/03_异常与边界/publication_clock_cases.csv")),10000)) {
                Map<String,Object> row=r.fields();
                row.put("status","PUBLICIZED");
                assertEquals("YES".equals(row.get("expected_can_appeal")),
                    AppealService.open(row,OffsetDateTime.parse(Values.text(row,"clock_at")).toInstant()),Values.text(row,"case_id"));
            }
        }
    }
    @Test void replacedPublicationCannotAcceptNewAppeal() {
        Map<String,Object> p=Map.of("status","SUPERSEDED","start_at","2025-12-30T09:00:00+08:00","end_at","2026-01-01T09:00:00+08:00");
        assertFalse(AppealService.open(p,OffsetDateTime.parse("2025-12-30T10:00:00+08:00").toInstant()));
    }
}
