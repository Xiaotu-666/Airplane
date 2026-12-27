package com.cabin.personnel.application.exports;

import java.math.BigDecimal;
import org.junit.jupiter.api.Test;
import static org.junit.jupiter.api.Assertions.assertEquals;

class PersonnelCsvTest {
    @Test
    void distinguishNumericScoreFromUntrustedText() {
        var line=new StringBuilder();
        PersonnelCsv.row(line,new BigDecimal("-12.50"),"-12.50","=1+2","+3","@cmd","\t=5","a,\"b\"");
        assertEquals("-12.50,\"'-12.50\",\"'=1+2\",\"'+3\",\"'@cmd\",\"'\t=5\",\"a,\"\"b\"\"\"\r\n",line.toString());
    }
}
