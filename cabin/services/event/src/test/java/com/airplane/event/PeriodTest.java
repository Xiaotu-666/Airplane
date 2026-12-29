package com.airplane.event;

import com.airplane.technical.Values;
import com.airplane.technical.CsvFiles;
import org.junit.jupiter.api.Test;
import java.time.LocalDate;
import java.util.Map;
import java.nio.file.Files;
import java.nio.file.Path;
import static org.junit.jupiter.api.Assertions.*;

class PeriodTest {
    @Test void documentAndNoticeUseSpecifiedDate() throws Exception {
        Path repo=Path.of("").toAbsolutePath().resolve("../../..").normalize();
        try(var folders=Files.list(repo)) {
            Path data=folders.filter(p->p.getFileName().toString().endsWith("最终发放版")).findFirst().orElseThrow();
            Path csv=data.resolve("02_数据包/03_异常与边界/period_cases.csv");
            for(CsvFiles.Row row:CsvFiles.parse(Files.readAllBytes(csv),10000)) {
                Map<String,Object> r=row.fields();
                String date="DOCUMENT".equals(r.get("source_type"))?Values.text(r,"issued_on"):Values.text(r,"received_on");
                assertEquals(r.get("expected_period"),Values.accountingPeriod(LocalDate.parse(date)),Values.text(r,"case_id"));
            }
        }
    }

    @Test void yearTransitionAndExactDecimals() {
        assertEquals("2026-01",Values.accountingPeriod(LocalDate.of(2025,12,26)));
        assertEquals("2025-12",Values.accountingPeriod(LocalDate.of(2025,12,25)));
        assertEquals("-2.00",Values.decimal(Map.of("points","-2"),"points"));
        assertThrows(RuntimeException.class,()->Values.decimal(Map.of("points","0.001"),"points"));
        assertEquals("'-SUM(1,2)",CsvFiles.protect("-SUM(1,2)"));
    }
}
