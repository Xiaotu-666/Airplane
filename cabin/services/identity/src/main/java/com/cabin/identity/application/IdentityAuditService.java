package com.cabin.identity.application;

import com.cabin.identity.domain.IdentityActor;
import com.cabin.identity.domain.IdentityException;
import java.time.Clock;
import java.time.Instant;
import java.util.ArrayList;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;
import java.util.UUID;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.stereotype.Service;

/** Account, credential and session events are persisted in the identity-owned database. */
@Service
public class IdentityAuditService {
    private final JdbcTemplate db;
    private final Clock clock;

    public IdentityAuditService(JdbcTemplate db, Clock clock) {
        this.db = db;
        this.clock = clock;
    }

    public void record(String actorId, String actorRole, String objectType, String objectId, String action,
                       Integer beforeVersion, Integer afterVersion, String outcome, String trace, String detail) {
        db.update("""
                INSERT INTO identity_audit(audit_id,actor_id,actor_role,object_type,object_id,action_name,
                    before_version,after_version,outcome,trace_id,occurred_at,detail)
                VALUES(?,?,?,?,?,?,?,?,?,?,?,?)
                """, "IAUD-" + UUID.randomUUID(), clip(actorId == null ? "anonymous" : actorId, 100),
                clip(actorRole, 40), clip(objectType, 30), clip(objectId == null ? "-" : objectId, 100),
                clip(action, 40), beforeVersion, afterVersion, clip(outcome, 20),
                clip(trace == null || trace.isBlank() ? "unknown" : trace, 100),
                Instant.now(clock).toString(), clip(detail, 500));
    }

    private static String clip(String value, int max) {
        if (value == null) return null;
        return value.length() <= max ? value : value.substring(0, max);
    }

    public Map<String, Object> list(IdentityActor actor, Map<String, String> params) {
        if (!actor.hasRole("SYSTEM_ADMIN", "AUDITOR")) {
            throw IdentityException.forbidden("仅系统管理员和审计员可以查询身份审计");
        }
        return entries(params);
    }

    public Map<String,Object> trace(Map<String,String> params) {
        if (params.getOrDefault("traceId","").isBlank()) {
            throw IdentityException.invalid("TRACE_REQUIRED","跨服务审计须指定追踪 ID","traceId");
        }
        return entries(params);
    }

    private Map<String,Object> entries(Map<String,String> params) {
        int page = intParam(params.get("page"), 1, "page");
        int size = intParam(params.get("page_size"), 20, "page_size");
        if (page < 1 || size < 1 || size > 100) {
            throw IdentityException.invalid("INVALID_PAGE", "page>=1，page_size为1至100", "page");
        }
        StringBuilder sql = new StringBuilder(" FROM identity_audit WHERE 1=1");
        List<Object> args = new ArrayList<>();
        for (String[] filter : new String[][]{{"object_type", "object_type"}, {"object_id", "object_id"},
                {"action", "action_name"}, {"actor_id", "actor_id"}}) {
            String value = params.get(filter[0]);
            if (value != null && !value.isBlank()) {
                sql.append(" AND ").append(filter[1]).append("=?");
                args.add(value.strip());
            }
        }
        String trace = params.get("traceId");
        if (trace != null && !trace.isBlank()) {
            sql.append(" AND trace_id=?");
            args.add(trace.strip());
        }
        Long total = db.queryForObject("SELECT COUNT(*)" + sql, Long.class, args.toArray());
        List<Object> pageArgs = new ArrayList<>(args);
        pageArgs.add(size);
        pageArgs.add((long) (page - 1) * size);
        List<Map<String, Object>> items = db.query("SELECT *" + sql
                        + " ORDER BY occurred_at DESC,audit_id DESC LIMIT ? OFFSET ?",
                (rs, n) -> {
                    Map<String, Object> row = new LinkedHashMap<>();
                    row.put("audit_id", rs.getString("audit_id"));
                    row.put("actor_id", rs.getString("actor_id"));
                    row.put("actor_role", rs.getString("actor_role"));
                    row.put("service", "identity");
                    row.put("object_type", rs.getString("object_type"));
                    row.put("object_id", rs.getString("object_id"));
                    row.put("action", rs.getString("action_name"));
                    row.put("before_version", rs.getObject("before_version"));
                    row.put("after_version", rs.getObject("after_version"));
                    row.put("outcome", rs.getString("outcome"));
                    row.put("occurred_at", rs.getString("occurred_at"));
                    row.put("traceId", rs.getString("trace_id"));
                    row.put("detail", rs.getString("detail"));
                    return row;
                }, pageArgs.toArray());
        Map<String, Object> result = new LinkedHashMap<>();
        result.put("items", items);
        result.put("page", page);
        result.put("page_size", size);
        result.put("total", total == null ? 0 : total);
        return result;
    }

    public static int intParam(String value, int defaultValue, String field) {
        if (value == null || value.isBlank()) return defaultValue;
        try {
            return Integer.parseInt(value.strip());
        } catch (NumberFormatException ex) {
            throw IdentityException.invalid("INVALID_PAGE", field + "须为整数", field);
        }
    }
}
