package com.cabin.performance.domain;

import com.cabin.performance.domain.PerformanceCalculator.Employee;
import com.cabin.performance.domain.PerformanceCalculator.Qualification;

import java.math.BigDecimal;
import java.util.ArrayList;
import java.util.Comparator;
import java.util.EnumMap;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

import static com.cabin.performance.domain.PerformanceCalculator.Qualification.*;

/** A single period's ranking population. Each base is ranked independently. */
final class Rankings {
    record Placement(Qualification groupCode, Integer rankNo, Integer groupSize, String grade) {
        static final Placement UNRANKED = new Placement(null, null, null, null);
    }

    private record Candidate(String employeeId, BigDecimal score, int minutes) {
    }

    private static final Comparator<Candidate> RANK_ORDER = Comparator.comparing(Candidate::score)
            .thenComparingInt(Candidate::minutes).reversed();
    private static final Comparator<Candidate> DISPLAY_ORDER = RANK_ORDER.thenComparing(Candidate::employeeId);

    private final Map<String, EnumMap<Qualification, List<Candidate>>> bases = new HashMap<>();

    void add(Employee employee, BigDecimal score, int minutes) {
        if (score == null) {
            return;
        }
        var groups = bases.computeIfAbsent(employee.baseId(), id -> new EnumMap<>(Qualification.class));
        groups.computeIfAbsent(employee.qualification(), code -> new ArrayList<>())
                .add(new Candidate(employee.employeeId(), score, minutes));
    }

    Map<String, Placement> rank() {
        Map<String, Placement> placements = new HashMap<>();
        for (var groups : bases.values()) {
            mergeSmallGroup(groups, TRAINEE, PROBATION);
            mergeSmallGroup(groups, PROBATION, CREW);
            groups.forEach((code, members) -> rankGroup(code, members, placements));
        }
        return placements;
    }

    private static void mergeSmallGroup(Map<Qualification, List<Candidate>> groups,
                                        Qualification source, Qualification target) {
        List<Candidate> members = groups.get(source);
        if (members != null && members.size() < 35) {
            groups.remove(source);
            groups.computeIfAbsent(target, code -> new ArrayList<>()).addAll(members);
        }
    }

    private static void rankGroup(Qualification code, List<Candidate> members,
                                  Map<String, Placement> placements) {
        members.sort(DISPLAY_ORDER);
        int size = members.size();
        int a = cutoff(size, 10);
        int b = cutoff(size, 30);
        int c = cutoff(size, 90);
        int d = cutoff(size, 95);
        Candidate previous = null;
        Placement placement = null;
        for (int index = 0; index < size; index++) {
            Candidate member = members.get(index);
            // Employee ID stabilizes sorting but never breaks a tie.
            if (previous == null || RANK_ORDER.compare(previous, member) != 0) {
                int rank = index + 1;
                String grade = rank <= a ? "A" : rank <= b ? "B" : rank <= c ? "C" : rank <= d ? "D" : "E";
                placement = new Placement(code, rank, size, grade);
            }
            placements.put(member.employeeId(), placement);
            previous = member;
        }
    }

    private static int cutoff(int size, int percent) {
        return (int) ((size * (long) percent + 99) / 100);
    }
}
