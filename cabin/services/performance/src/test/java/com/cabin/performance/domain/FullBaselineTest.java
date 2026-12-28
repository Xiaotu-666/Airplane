package com.cabin.performance.domain;

import com.cabin.performance.domain.PerformanceCalculator.AggregateResult;
import com.cabin.performance.domain.PerformanceCalculator.Attendance;
import com.cabin.performance.domain.PerformanceCalculator.Cycle;
import com.cabin.performance.domain.PerformanceCalculator.Employee;
import com.cabin.performance.domain.PerformanceCalculator.Event;
import com.cabin.performance.domain.PerformanceCalculator.MonthlyResult;
import com.cabin.performance.domain.PerformanceCalculator.Qualification;
import com.cabin.performance.domain.PerformanceCalculator.SourceType;
import org.apache.commons.csv.CSVRecord;
import org.junit.jupiter.api.Test;

import java.math.BigDecimal;
import java.time.LocalDate;
import java.time.YearMonth;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.HashSet;
import java.util.List;
import java.util.Map;
import java.util.Set;

import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.junit.jupiter.api.Assertions.assertNull;
import static org.junit.jupiter.api.Assertions.assertTrue;

class FullBaselineTest {
    private static final String INPUT = "01_业务数据";
    private static final String EXPECTED = "02_核对基准";

    private record Key(String period, String employeeId) {
    }

    @Test
    void recomputesAllMonthsAndCyclesFromBusinessData() {
        PerformanceCalculator calculator = new PerformanceCalculator();
        List<Employee> employees = CsvFixtures.read(INPUT, "employees.csv").stream()
                .map(row -> new Employee(row.get("employee_id"), row.get("base_id"),
                        Qualification.valueOf(row.get("qualification"))))
                .toList();
        List<YearMonth> periods = CsvFixtures.read(INPUT, "periods.csv").stream()
                .map(row -> YearMonth.parse(row.get("period_id")))
                .toList();
        assertEquals(240, employees.size());
        assertEquals(12, periods.size());

        Map<YearMonth, List<Attendance>> attendance = new HashMap<>();
        Map<Key, String> attendanceIds = new HashMap<>();
        for (CSVRecord row : CsvFixtures.read(INPUT, "attendance.csv")) {
            YearMonth period = YearMonth.parse(row.get("period_id"));
            String employeeId = row.get("employee_id");
            Key key = new Key(period.toString(), employeeId);
            assertNull(attendanceIds.put(key, row.get("attendance_id")), "Duplicate attendance " + key);
            attendance.computeIfAbsent(period, ignored -> new ArrayList<>()).add(
                    new Attendance(employeeId, period, Integer.parseInt(row.get("duty_days")),
                            Integer.parseInt(row.get("absence_days")), Integer.parseInt(row.get("flight_minutes"))));
        }
        assertEquals(2880, attendanceIds.size());

        Map<YearMonth, List<Event>> events = new HashMap<>();
        List<CSVRecord> eventRows = CsvFixtures.read(INPUT, "events.csv");
        assertEquals(7209, eventRows.size());
        for (CSVRecord row : eventRows) {
            SourceType source = SourceType.valueOf(row.get("source_type"));
            LocalDate issued = row.get("issued_on").isEmpty() ? null : LocalDate.parse(row.get("issued_on"));
            LocalDate received = LocalDate.parse(row.get("received_on"));
            YearMonth period = PerformanceCalculator.periodOf(source, issued, received);
            events.computeIfAbsent(period, ignored -> new ArrayList<>()).add(
                    new Event(row.get("event_id"), row.get("employee_id"), source, issued, received,
                            new BigDecimal(row.get("points_snapshot")), "APPROVED".equals(row.get("status"))));
        }

        List<MonthlyResult> monthly = new ArrayList<>();
        for (YearMonth period : periods) {
            monthly.addAll(calculator.monthly(period, employees, attendance.getOrDefault(period, List.of()),
                    events.getOrDefault(period, List.of())));
        }
        List<AggregateResult> aggregate = new ArrayList<>();
        for (Cycle cycle : Cycle.values()) {
            aggregate.addAll(calculator.aggregate(2025, cycle, employees, monthly));
        }

        // Only the test adapter maps calculator output to the seed's result IDs and initial version.
        Map<Key, Map<String, String>> monthlyRows = new HashMap<>();
        for (MonthlyResult result : monthly) {
            Key key = new Key(result.period().toString(), result.employeeId());
            Map<String, String> fields = commonFields(key, result.baseId(), result.groupCode(), result.totalScore(),
                    result.flightMinutes(), result.rankNo(), result.groupSize(), result.grade());
            fields.put("result_id", "MR-" + attendanceIds.get(key));
            fields.put("period_id", key.period());
            fields.put("approved_event_count", Integer.toString(result.approvedEventCount()));
            fields.put("event_points", result.eventPoints().toPlainString());
            fields.put("attendance_points", result.attendancePoints().toPlainString());
            fields.put("raw_score", result.rawScore().toPlainString());
            fields.put("version", "1");
            assertNull(monthlyRows.put(key, fields), "Duplicate monthly result " + key);
        }
        compare("monthly_expected.csv", "period_id", 2880, monthlyRows);

        Map<Key, Map<String, String>> aggregateRows = new HashMap<>();
        for (AggregateResult result : aggregate) {
            Key key = new Key(result.cycleId(), result.employeeId());
            Map<String, String> fields = commonFields(key, result.baseId(), result.groupCode(), result.totalScore(),
                    result.flightMinutes(), result.rankNo(), result.groupSize(), result.grade());
            fields.put("result_id", "AR-" + key.period() + "-" + key.employeeId());
            fields.put("cycle_id", key.period());
            fields.put("work_months", Integer.toString(result.workMonths()));
            fields.put("raw_sum", result.rawSum().toPlainString());
            fields.put("bonus", result.bonus().toPlainString());
            assertNull(aggregateRows.put(key, fields), "Duplicate aggregate result " + key);
        }
        compare("aggregate_expected.csv", "cycle_id", 720, aggregateRows);
    }

    private static Map<String, String> commonFields(Key key, String baseId, Qualification groupCode,
                                                     BigDecimal totalScore, int flightMinutes,
                                                     Integer rankNo, Integer groupSize, String grade) {
        Map<String, String> fields = new HashMap<>();
        fields.put("employee_id", key.employeeId());
        fields.put("base_id", baseId);
        fields.put("group_code", groupCode.name());
        fields.put("total_score", totalScore.toPlainString());
        fields.put("flight_minutes", Integer.toString(flightMinutes));
        fields.put("rank_no", rankNo.toString());
        fields.put("group_size", groupSize.toString());
        fields.put("grade", grade);
        return fields;
    }

    private static void compare(String file, String periodField, int expectedCount,
                                Map<Key, Map<String, String>> actual) {
        List<CSVRecord> expected = CsvFixtures.read(EXPECTED, file);
        assertEquals(expectedCount, expected.size(), file);
        Set<Key> seen = new HashSet<>();
        int fieldCount = 0;
        for (CSVRecord row : expected) {
            Key key = new Key(row.get(periodField), row.get("employee_id"));
            assertTrue(seen.add(key), "Duplicate baseline key " + key);
            Map<String, String> fields = actual.remove(key);
            assertEquals(row.toMap(), fields, () -> file + " " + key);
            fieldCount += row.size();
        }
        assertTrue(actual.isEmpty(), () -> "Unexpected keys in " + file + ": " + actual.keySet());
        System.out.printf("%s: %d rows, %d fields, 0 differences%n", file, seen.size(), fieldCount);
    }
}
