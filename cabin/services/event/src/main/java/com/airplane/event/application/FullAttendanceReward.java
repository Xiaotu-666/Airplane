package com.airplane.event.application;

import com.airplane.technical.ApiError;
import java.math.BigDecimal;
import java.text.Normalizer;
import java.util.Locale;
import java.util.Map;
import java.util.regex.Pattern;

import static com.airplane.technical.Values.decimal;
import static com.airplane.technical.Values.text;

final class FullAttendanceReward {
    private static final Pattern SEPARATORS = Pattern.compile("[^\\p{L}\\p{N}]");

    private FullAttendanceReward() {}

    static boolean matches(Map<String, Object> rule) {
        return new BigDecimal(decimal(rule, "points")).signum() > 0
                && (identifiesFullAttendance(text(rule, "rule_id"))
                || identifiesFullAttendance(text(rule, "rule_name")));
    }

    static void reject(Map<String, Object> rule, String field) {
        if (matches(rule)) {
            throw new ApiError(422, "FULL_ATTENDANCE_AUTOMATIC",
                    "全勤奖励由考勤自动核算，不可通过计分规则或奖惩事件重复加分",
                    Map.of("field", field));
        }
    }

    private static boolean identifiesFullAttendance(String label) {
        String normalized = Normalizer.normalize(label, Normalizer.Form.NFKC).toLowerCase(Locale.ROOT);
        String compact = SEPARATORS.matcher(normalized).replaceAll("");
        return compact.contains("全勤") || compact.contains("满勤")
                || compact.contains("fullattendance") || compact.contains("perfectattendance");
    }
}
