package com.cabin.performance.domain;

import com.cabin.performance.domain.Rankings.Placement;

import java.math.BigDecimal;
import java.math.RoundingMode;
import java.time.LocalDate;
import java.time.YearMonth;
import java.util.ArrayList;
import java.util.Collection;
import java.util.HashSet;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;
import java.util.Set;

/** CABIN-1.1 calculations over a complete roster. All state is local to a single calculation. */
public final class PerformanceCalculator {
    private static final BigDecimal ZERO = new BigDecimal("0.00");
    private static final BigDecimal BASE_SCORE = new BigDecimal("100.00");
    private static final BigDecimal FULL_ATTENDANCE = new BigDecimal("1.00");

    public enum Qualification { MANAGER, CABIN, CREW, PROBATION, TRAINEE }
    public enum SourceType { DOCUMENT, NOTICE }

    public enum Cycle {
        H1(1, 6, "2.00"), H2(7, 6, "2.00"), Y(1, 12, "4.00");

        private final int firstMonth;
        private final int months;
        private final BigDecimal bonus;

        Cycle(int firstMonth, int months, String bonus) {
            this.firstMonth = firstMonth;
            this.months = months;
            this.bonus = new BigDecimal(bonus);
        }
    }

    public record Employee(String employeeId, String baseId, Qualification qualification) {
        public Employee {
            if (employeeId == null || employeeId.isBlank() || baseId == null || baseId.isBlank()
                    || qualification == null) {
                throw new IllegalArgumentException("INVALID_EMPLOYEE: " + employeeId);
            }
        }
    }

    public record Attendance(String employeeId, YearMonth period, int dutyDays, int absenceDays,
                             int flightMinutes) {
    }

    public record Event(String eventId, String employeeId, SourceType sourceType, LocalDate issuedOn,
                        LocalDate receivedOn, BigDecimal points, boolean approved) {
    }

    public record MonthlyResult(String employeeId, YearMonth period, String baseId, Qualification groupCode,
                                int approvedEventCount, BigDecimal eventPoints, BigDecimal attendancePoints,
                                BigDecimal rawScore, BigDecimal totalScore, int flightMinutes,
                                Integer rankNo, Integer groupSize, String grade) {
        public boolean participating() {
            return totalScore != null;
        }
    }

    public record AggregateResult(String employeeId, String cycleId, String baseId, Qualification groupCode,
                                  int workMonths, BigDecimal rawSum, BigDecimal bonus, BigDecimal totalScore,
                                  int flightMinutes, Integer rankNo, Integer groupSize, String grade) {
        public boolean participating() {
            return totalScore != null;
        }
    }

    public static YearMonth periodOf(SourceType type, LocalDate issuedOn, LocalDate receivedOn) {
        if (type == null) {
            throw new IllegalArgumentException("INVALID_SOURCE_TYPE");
        }
        LocalDate date = type == SourceType.DOCUMENT ? issuedOn : receivedOn;
        if (date == null) {
            throw new IllegalArgumentException(type == SourceType.DOCUMENT
                    ? "MISSING_ISSUED_DATE" : "MISSING_RECEIVED_DATE");
        }
        YearMonth month = YearMonth.from(date);
        return date.getDayOfMonth() <= 25 ? month : month.plusMonths(1);
    }

    /** Attendance must cover the requested month. Events may span months and approval states. */
    public List<MonthlyResult> monthly(YearMonth period, Collection<Employee> employees,
                                       Collection<Attendance> attendance, Collection<Event> events) {
        Map<String, Month> months = new LinkedHashMap<>();
        for (Employee employee : employees) {
            if (months.put(employee.employeeId(), new Month(employee)) != null) {
                throw new IllegalArgumentException("DUPLICATE_EMPLOYEE: " + employee.employeeId());
            }
        }

        // The 26th through the following 25th has the length of the preceding calendar month.
        int days = period.minusMonths(1).lengthOfMonth();
        for (Attendance row : attendance) {
            Month month = requireEmployee(months, row.employeeId());
            if (month.attendance != null) {
                throw new IllegalArgumentException("DUPLICATE_ATTENDANCE: " + row.employeeId());
            }
            if (!period.equals(row.period()) || row.dutyDays() < 0 || row.absenceDays() < 0
                    || row.dutyDays() > days - row.absenceDays() || row.flightMinutes() < 0) {
                throw new IllegalArgumentException("INVALID_ATTENDANCE: " + row.employeeId());
            }
            month.attendance = row;
        }
        requireComplete(period.toString(), months.values().stream()
                .filter(month -> month.attendance == null).map(month -> month.employee.employeeId()).toList());

        Set<String> eventIds = new HashSet<>();
        for (Event event : events) {
            if (!event.approved() || !period.equals(periodOf(event.sourceType(), event.issuedOn(), event.receivedOn()))) {
                continue;
            }
            Month month = requireEmployee(months, event.employeeId());
            if (event.eventId() == null || event.eventId().isBlank() || event.points() == null
                    || (event.points().scale() > 2 && event.points().stripTrailingZeros().scale() > 2)) {
                throw new IllegalArgumentException("INVALID_EVENT: " + event.eventId());
            }
            if (!eventIds.add(event.eventId())) {
                throw new IllegalArgumentException("DUPLICATE_EVENT: " + event.eventId());
            }
            month.eventCount++;
            month.eventPoints = month.eventPoints.add(event.points());
        }

        Rankings rankings = new Rankings();
        for (Month month : months.values()) {
            month.score();
            rankings.add(month.employee, month.totalScore, month.attendance.flightMinutes());
        }
        Map<String, Placement> placements = rankings.rank();
        List<MonthlyResult> results = new ArrayList<>(months.size());
        for (Month month : months.values()) {
            Employee employee = month.employee;
            Placement rank = placements.getOrDefault(employee.employeeId(), Placement.UNRANKED);
            results.add(new MonthlyResult(employee.employeeId(), period, employee.baseId(), rank.groupCode(),
                    month.eventCount, month.eventPoints, month.attendancePoints, month.rawScore, month.totalScore,
                    month.attendance.flightMinutes(), rank.rankNo(), rank.groupSize(), rank.grade()));
        }
        return results;
    }

    private static final class Month {
        final Employee employee;
        Attendance attendance;
        int eventCount;
        BigDecimal eventPoints = ZERO;
        BigDecimal attendancePoints = ZERO;
        BigDecimal rawScore;
        BigDecimal totalScore;

        Month(Employee employee) {
            this.employee = employee;
        }

        void score() {
            eventPoints = eventPoints.setScale(2, RoundingMode.UNNECESSARY);
            if (attendance.dutyDays() == 0) {
                return;
            }
            attendancePoints = attendance.absenceDays() == 0 ? FULL_ATTENDANCE : ZERO;
            rawScore = eventPoints.add(attendancePoints);
            totalScore = BASE_SCORE.add(rawScore);
        }
    }

    /** Re-rank the cycle's participants using the supplied roster and one fixed result per month. */
    public List<AggregateResult> aggregate(int year, Cycle cycle, Collection<Employee> employees,
                                           Collection<MonthlyResult> monthlyResults) {
        String cycleId = year + "-" + cycle;
        Map<String, Totals> totals = new LinkedHashMap<>();
        for (Employee employee : employees) {
            if (totals.put(employee.employeeId(), new Totals(employee, cycle.months)) != null) {
                throw new IllegalArgumentException("DUPLICATE_EMPLOYEE: " + employee.employeeId());
            }
        }
        for (MonthlyResult row : monthlyResults) {
            int index = row.period().getMonthValue() - cycle.firstMonth;
            if (row.period().getYear() != year || index < 0 || index >= cycle.months) {
                continue;
            }
            Totals total = requireEmployee(totals, row.employeeId());
            if (!total.employee.baseId().equals(row.baseId())) {
                throw new IllegalArgumentException("BASE_MISMATCH: " + row.employeeId());
            }
            total.add(index, row);
        }
        requireComplete(cycleId, totals.values().stream().filter(total -> total.records != cycle.months)
                .map(total -> total.employee.employeeId()).toList());

        Rankings rankings = new Rankings();
        for (Totals total : totals.values()) {
            total.score(cycle);
            rankings.add(total.employee, total.totalScore, total.flightMinutes);
        }
        Map<String, Placement> placements = rankings.rank();
        List<AggregateResult> results = new ArrayList<>(totals.size());
        for (Totals total : totals.values()) {
            Employee employee = total.employee;
            Placement rank = placements.getOrDefault(employee.employeeId(), Placement.UNRANKED);
            results.add(new AggregateResult(employee.employeeId(), cycleId, employee.baseId(), rank.groupCode(),
                    total.workMonths, total.rawSum, total.bonus, total.totalScore, total.flightMinutes,
                    rank.rankNo(), rank.groupSize(), rank.grade()));
        }
        return results;
    }

    private static final class Totals {
        final Employee employee;
        final boolean[] seen;
        int records;
        int workMonths;
        int fullMonths;
        int flightMinutes;
        BigDecimal rawSum = ZERO;
        BigDecimal bonus = ZERO;
        BigDecimal totalScore;

        Totals(Employee employee, int months) {
            this.employee = employee;
            this.seen = new boolean[months];
        }

        void add(int index, MonthlyResult row) {
            if (seen[index]) {
                throw new IllegalArgumentException("DUPLICATE_MONTH: " + row.employeeId() + " " + row.period());
            }
            seen[index] = true;
            records++;
            if (!row.participating()) {
                return;
            }
            workMonths++;
            if (FULL_ATTENDANCE.compareTo(row.attendancePoints()) == 0) {
                fullMonths++;
            }
            rawSum = rawSum.add(row.rawScore());
            flightMinutes = Math.addExact(flightMinutes, row.flightMinutes());
        }

        void score(Cycle cycle) {
            if (workMonths == 0) {
                return;
            }
            bonus = fullMonths == cycle.months ? cycle.bonus : ZERO;
            // Round the final score once, including the base, even when the net adjustment is negative.
            BigDecimal divisor = BigDecimal.valueOf(workMonths);
            totalScore = BASE_SCORE.multiply(divisor).add(rawSum).add(bonus)
                    .divide(divisor, 2, RoundingMode.HALF_UP);
        }
    }

    private static <T> T requireEmployee(Map<String, T> roster, String employeeId) {
        T employee = roster.get(employeeId);
        if (employee == null) {
            throw new IllegalArgumentException("UNKNOWN_EMPLOYEE: " + employeeId);
        }
        return employee;
    }

    private static void requireComplete(String period, List<String> missing) {
        if (!missing.isEmpty()) {
            throw new IllegalArgumentException("MISSING_ATTENDANCE: " + period + " " + missing);
        }
    }
}
