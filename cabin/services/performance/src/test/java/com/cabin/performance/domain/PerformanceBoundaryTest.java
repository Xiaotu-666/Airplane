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
import java.util.List;
import java.util.Map;
import java.util.stream.Collectors;

import static com.cabin.performance.domain.PerformanceCalculator.periodOf;
import static org.junit.jupiter.api.Assertions.*;

class PerformanceBoundaryTest {
    private static final YearMonth MARCH = YearMonth.of(2025, 3);
    private static final Employee EMPLOYEE = new Employee("E1", "B1", Qualification.CREW);
    private final PerformanceCalculator calculator = new PerformanceCalculator();

    @Test
    void periodCasesUseTheCorrectSourceDate() {
        List<CSVRecord> cases = boundaryCases("period_cases.csv");
        assertEquals(4, cases.size());
        for (CSVRecord row : cases) {
            SourceType type = SourceType.valueOf(row.get("source_type"));
            LocalDate issuedOn = row.get("issued_on").isEmpty() ? null : LocalDate.parse(row.get("issued_on"));
            LocalDate receivedOn = LocalDate.parse(row.get("received_on"));
            assertEquals(YearMonth.parse(row.get("expected_period")), periodOf(type, issuedOn, receivedOn),
                    row.get("case_id"));
        }
        assertEquals(YearMonth.of(2026, 1), periodOf(SourceType.NOTICE, null, LocalDate.of(2025, 12, 26)));
        assertThrows(IllegalArgumentException.class, () -> periodOf(SourceType.DOCUMENT, null, MARCH.atDay(25)));
        assertThrows(IllegalArgumentException.class, () -> periodOf(SourceType.NOTICE, MARCH.atDay(25), null));
    }

    @Test
    void monthlyScoreIncludesOnlyApprovedEventsInTheRequestedPeriod() {
        List<Event> events = List.of(
                notice("first", "E1", LocalDate.of(2025, 2, 26), "2", true),
                new Event("last", "E1", SourceType.DOCUMENT, MARCH.atDay(25), MARCH.atDay(26),
                        new BigDecimal("-1"), true),
                notice("pending", "E1", MARCH.atDay(25), "3", false),
                notice("outside", "E1", MARCH.atDay(26), "7", true));
        MonthlyResult result = calculator.monthly(MARCH, List.of(EMPLOYEE),
                List.of(new Attendance("E1", MARCH, 20, 0, 3000)), events).get(0);
        assertEquals(2, result.approvedEventCount());
        assertEquals(new BigDecimal("1.00"), result.eventPoints());
        assertEquals(new BigDecimal("1.00"), result.attendancePoints());
        assertEquals(new BigDecimal("2.00"), result.rawScore());
        assertEquals(new BigDecimal("102.00"), result.totalScore());
    }

    @Test
    void missingInvalidAndDuplicateAttendanceCannotProduceResults() {
        IllegalArgumentException missing = assertThrows(IllegalArgumentException.class,
                () -> calculator.monthly(MARCH, List.of(EMPLOYEE), List.of(), List.of()));
        assertTrue(missing.getMessage().contains("MISSING_ATTENDANCE"));
        assertTrue(missing.getMessage().contains("E1"));
        assertThrows(IllegalArgumentException.class, () -> calculator.monthly(MARCH, List.of(EMPLOYEE),
                List.of(new Attendance("E1", MARCH, -1, 0, 0)), List.of()));
        // 2025-02-26 through 2025-03-25 spans 28 days.
        assertThrows(IllegalArgumentException.class, () -> calculator.monthly(MARCH, List.of(EMPLOYEE),
                List.of(new Attendance("E1", MARCH, 28, 1, 0)), List.of()));
        Attendance attendance = new Attendance("E1", MARCH, 1, 0, 0);
        assertThrows(IllegalArgumentException.class, () -> calculator.monthly(MARCH, List.of(EMPLOYEE),
                List.of(attendance, attendance), List.of()));
        Event event = notice("duplicate", "E1", MARCH.atDay(1), "1", true);
        assertThrows(IllegalArgumentException.class, () -> calculator.monthly(MARCH, List.of(EMPLOYEE),
                List.of(attendance), List.of(event, event)));
    }

    @Test
    void zeroDutyDaysDoNotEarnFullAttendanceOrCountTowardGroupSize() {
        List<Employee> employees = List.of(EMPLOYEE, new Employee("E2", "B1", Qualification.CREW));
        List<Attendance> attendance = List.of(new Attendance("E1", MARCH, 0, 0, 0),
                new Attendance("E2", MARCH, 1, 0, 0));
        List<MonthlyResult> results = calculator.monthly(MARCH, employees, attendance, List.of());
        assertEquals(2, results.size());
        MonthlyResult inactive = results.stream().filter(r -> r.employeeId().equals("E1")).findFirst().orElseThrow();
        assertFalse(inactive.participating());
        assertEquals(0, inactive.attendancePoints().signum());
        assertNull(inactive.rawScore());
        assertNull(inactive.totalScore());
        assertNull(inactive.rankNo());
        assertNull(inactive.grade());
        MonthlyResult active = results.stream().filter(MonthlyResult::participating).findFirst().orElseThrow();
        assertEquals(1, active.groupSize());
        assertEquals(1, active.rankNo());
    }

    @Test
    void groupingCasesApplyBothThresholdsIndependentlyForEachBase() {
        List<CSVRecord> cases = boundaryCases("grouping_cases.csv");
        assertEquals(159, cases.size());
        List<Employee> employees = cases.stream()
                .map(row -> new Employee(row.get("employee_id"), row.get("base_id"),
                        Qualification.valueOf(row.get("qualification"))))
                .toList();
        List<Attendance> attendance = employees.stream()
                .map(employee -> new Attendance(employee.employeeId(), MARCH, 1, 0, 0)).toList();
        Map<String, MonthlyResult> results = byEmployee(calculator.monthly(MARCH, employees, attendance, List.of()));
        assertEquals(cases.size(), results.size());
        for (CSVRecord row : cases) {
            String employeeId = row.get("employee_id");
            assertEquals(row.get("expected_group"), results.get(employeeId).groupCode().name(), employeeId);
        }
    }

    @Test
    void mergedProbationGroupIsEvaluatedAgainAt34And35() {
        for (int mergedSize : List.of(34, 35)) {
            List<Employee> employees = new ArrayList<>();
            employees.add(EMPLOYEE);
            for (int i = 0; i < mergedSize; i++) {
                Qualification qualification = i < 20 ? Qualification.TRAINEE : Qualification.PROBATION;
                employees.add(new Employee("M" + i, "B1", qualification));
            }
            List<Attendance> attendance = employees.stream()
                    .map(employee -> new Attendance(employee.employeeId(), MARCH, 1, 0, 0)).toList();
            Map<String, MonthlyResult> results = byEmployee(calculator.monthly(MARCH, employees, attendance, List.of()));
            Qualification expected = mergedSize == 34 ? Qualification.CREW : Qualification.PROBATION;
            for (int i = 0; i < mergedSize; i++) {
                MonthlyResult result = results.get("M" + i);
                assertEquals(expected, result.groupCode());
                assertEquals(35, result.groupSize());
            }
        }
    }

    @Test
    void cycleRoundsTheFinalScoreAfterAddingTheBase() {
        List<MonthlyResult> months = new ArrayList<>();
        for (int i = 1; i <= 6; i++) {
            YearMonth month = YearMonth.of(2025, i);
            int duty = i <= 2 ? 1 : 0;
            Attendance attendance = new Attendance("E1", month, duty, duty, 0);
            List<Event> events = i == 1 ? List.of(notice("penalty", "E1", month.atDay(1), "-0.01", true)) : List.of();
            months.addAll(calculator.monthly(month, List.of(EMPLOYEE), List.of(attendance), events));
        }
        AggregateResult result = calculator.aggregate(2025, Cycle.H1, List.of(EMPLOYEE), months).get(0);
        assertEquals(new BigDecimal("100.00"), result.totalScore());
    }

    @Test
    void rankingCasesMatchCompetitionRanksSizesAndGrades() {
        List<CSVRecord> cases = boundaryCases("ranking_cases.csv");
        assertEquals(144, cases.size());
        Map<String, List<CSVRecord>> groups = cases.stream().collect(Collectors.groupingBy(row -> row.get("case_id")));
        for (List<CSVRecord> group : groups.values()) {
            List<Employee> employees = new ArrayList<>();
            List<Attendance> attendance = new ArrayList<>();
            List<Event> events = new ArrayList<>();
            // Reverse the input order so expected ranks cannot come from file order.
            for (int index = group.size() - 1; index >= 0; index--) {
                CSVRecord row = group.get(index);
                String employeeId = row.get("employee_id");
                employees.add(new Employee(employeeId, "B1", Qualification.CREW));
                attendance.add(new Attendance(employeeId, MARCH, 1, 1, Integer.parseInt(row.get("flight_minutes"))));
                BigDecimal points = new BigDecimal(row.get("total_score")).subtract(BigDecimal.valueOf(100));
                events.add(notice(employeeId, employeeId, MARCH.atDay(1), points.toPlainString(), true));
            }
            Map<String, MonthlyResult> results = byEmployee(calculator.monthly(MARCH, employees, attendance, events));
            assertEquals(group.size(), results.size());
            for (CSVRecord row : group) {
                MonthlyResult result = results.get(row.get("employee_id"));
                String label = row.get("case_id") + "/" + row.get("employee_id");
                assertEquals(Integer.parseInt(row.get("rank_no")), result.rankNo(), label);
                assertEquals(Integer.parseInt(row.get("group_size")), result.groupSize(), label);
                assertEquals(row.get("grade"), result.grade(), label);
            }
        }
    }

    @Test
    void tiesCrossingTheGradeBoundaryShareTheHigherGrade() {
        List<Employee> employees = List.of(EMPLOYEE, new Employee("E2", "B1", Qualification.CREW),
                new Employee("E3", "B1", Qualification.CREW), new Employee("E4", "B1", Qualification.CREW),
                new Employee("E5", "B1", Qualification.CREW));
        List<Attendance> attendance = employees.stream()
                .map(employee -> new Attendance(employee.employeeId(), MARCH, 1, 0, 0)).toList();
        List<Event> events = List.of(notice("one", "E1", MARCH.atDay(1), "1", true),
                notice("two", "E2", MARCH.atDay(1), "1", true));
        Map<String, MonthlyResult> results = byEmployee(calculator.monthly(MARCH, employees, attendance, events));
        assertEquals(1, results.get("E1").rankNo());
        assertEquals(1, results.get("E2").rankNo());
        assertEquals("A", results.get("E1").grade());
        assertEquals("A", results.get("E2").grade());
        assertEquals(3, results.get("E3").rankNo());
        assertEquals("C", results.get("E3").grade());
    }

    @Test
    void aggregateCasesDistinguishPartialWorkZeroWorkAndMissingMonths() {
        List<CSVRecord> cases = boundaryCases("aggregate_cases.csv");
        assertEquals(7, cases.size());
        for (CSVRecord row : cases) {
            String caseId = row.get("case_id");
            Cycle cycle = Cycle.valueOf(row.get("cycle_id").split("-")[1]);
            String[] raw = row.get("monthly_raw").split(";");
            String[] worked = row.get("monthly_worked").split(";");
            String[] full = row.get("monthly_full").split(";");
            List<MonthlyResult> months = new ArrayList<>();
            for (int i = 0; i < raw.length; i++) {
                YearMonth month = YearMonth.of(2025, i + 1);
                int dutyDays = Integer.parseInt(worked[i]);
                int fullAttendance = Integer.parseInt(full[i]);
                Attendance attendance = new Attendance("E1", month, dutyDays, dutyDays - fullAttendance, 0);
                BigDecimal points = new BigDecimal(raw[i]).subtract(BigDecimal.valueOf(fullAttendance));
                Event event = notice("event-" + i, "E1", month.atDay(1), points.toPlainString(), true);
                months.addAll(calculator.monthly(month, List.of(EMPLOYEE), List.of(attendance), List.of(event)));
            }
            String status = row.get("expected_status");
            if (status.equals("MISSING_ATTENDANCE")) {
                IllegalArgumentException missing = assertThrows(IllegalArgumentException.class,
                        () -> calculator.aggregate(2025, cycle, List.of(EMPLOYEE), months), caseId);
                assertTrue(missing.getMessage().contains(status), caseId);
                assertTrue(missing.getMessage().contains("E1"), caseId);
                continue;
            }
            List<AggregateResult> results = calculator.aggregate(2025, cycle, List.of(EMPLOYEE), months);
            assertEquals(1, results.size(), caseId);
            AggregateResult result = results.get(0);
            assertEquals(Integer.parseInt(row.get("expected_work_months")), result.workMonths(), caseId);
            assertEquals(new BigDecimal(row.get("expected_raw_sum")), result.rawSum(), caseId);
            assertEquals(new BigDecimal(row.get("expected_bonus")), result.bonus(), caseId);
            assertEquals(status.equals("CALCULATED"), result.participating(), caseId);
            if (result.participating()) {
                assertEquals(new BigDecimal(row.get("expected_score")), result.totalScore(), caseId);
            } else {
                assertNull(result.totalScore(), caseId);
                assertNull(result.rankNo(), caseId);
                assertNull(result.grade(), caseId);
            }
        }
    }

    private static List<CSVRecord> boundaryCases(String file) {
        return CsvFixtures.read("03_异常与边界", file);
    }

    private static Event notice(String eventId, String employeeId, LocalDate date, String points, boolean approved) {
        return new Event(eventId, employeeId, SourceType.NOTICE, null, date, new BigDecimal(points), approved);
    }

    private static Map<String, MonthlyResult> byEmployee(List<MonthlyResult> results) {
        return results.stream().collect(Collectors.toMap(MonthlyResult::employeeId, result -> result));
    }
}
