package com.cabin.performance.application;

import org.junit.jupiter.api.Test;

import static org.junit.jupiter.api.Assertions.assertEquals;

class ResultExportsTest {
    @Test
    void formulaPrefixesInTextAreNeutralizedAndCsvQuotesAreEscaped() {
        for (String id : new String[]{"=1+2", "+cmd", "-example", "@name", "\t =3"}) {
            assertEquals("\"'" + id + "\"", ResultExports.text(id));
        }
        assertEquals("\"A,\"\"B\"\"\"", ResultExports.text("A,\"B\""));
    }
}
