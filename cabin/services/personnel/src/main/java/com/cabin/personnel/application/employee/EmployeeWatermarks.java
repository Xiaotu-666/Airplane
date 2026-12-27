package com.cabin.personnel.application.employee;

import com.cabin.personnel.api.exception.Problem;
import java.util.*;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.stereotype.Component;
import org.springframework.transaction.annotation.*;

@Component
public class EmployeeWatermarks {
    private final JdbcTemplate db;
    public EmployeeWatermarks(JdbcTemplate db) {this.db=db;}

    @Transactional(propagation=Propagation.MANDATORY)
    public void advance(SortedSet<String> bases) {
        // 档案暂未按生效日期拆分，保守地保护新旧基地所有已登记月份。
        for (String base:bases) {
            // 新基地首次维护员工时补齐发放版的月份水位，避免该基地的来源变更丢失。
            var periods=db.queryForList("SELECT period_id FROM scope_guard WHERE base_id=?",String.class,base);
            for (String period:com.cabin.personnel.domain.policy.AttendancePolicy.MONTHS) {
                if (!periods.contains(period)) db.update("""
                    INSERT INTO scope_guard(base_id,period_id) VALUES(?,?)
                    ON DUPLICATE KEY UPDATE source_version=scope_guard.source_version
                    """,base,period);
            }
            var locks=db.queryForList("""
                SELECT command_id FROM scope_guard WHERE base_id=? ORDER BY period_id FOR UPDATE
                """,String.class,base);
            if (locks.stream().anyMatch(Objects::nonNull))
                throw new Problem(409,"PUBLICATION_LOCKED","相关基地正在公示处理，请稍后重试");
            db.update("UPDATE scope_guard SET source_version=source_version+1 WHERE base_id=?",base);
        }
    }
}
