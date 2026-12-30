package com.airplane.workflow.application;

import static com.airplane.technical.Values.*;

import com.airplane.technical.Actor;
import com.airplane.technical.ApiError;
import com.airplane.technical.SqlStore;
import java.time.Clock;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.HashSet;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;
import java.util.Set;
import org.springframework.stereotype.Service;

/**
 * Team pre-review and department final review for immutable performance result versions.
 * Every decision uses the workflow resource's expected_version and is appended to a history table.
 */
@Service
public class ReviewService {
    private static final Set<String> READERS = Set.of("TEAM_LEADER", "TEAM_ASSISTANT", "DEPT_REVIEWER", "AUDITOR");
    private final SqlStore store;
    private final WorkflowPerformanceClient perf;
    private final Clock clock;

    public ReviewService(SqlStore store, WorkflowPerformanceClient perf, Clock clock) {
        this.store = store;
        this.perf = perf;
        this.clock = clock;
    }

    public Map<String, Object> list(Actor actor, Map<String, String> params) {
        requireReader(actor);
        int page = number(params.get("page"), 1, "page");
        int size = number(params.get("page_size"), 20, "page_size");
        checkPage(page, size);
        List<Map<String, Object>> candidates = perf.candidates(actor.traceId());
        Map<String, Map<String, Object>> reviews = new HashMap<>();
        for (Map<String, Object> row : store.rows("SELECT * FROM workflow_review")) {
            reviews.put(text(row, "version_id"), row);
        }
        Map<String, List<Map<String, Object>>> pre = new HashMap<>();
        for (Map<String, Object> row : store.rows("SELECT * FROM workflow_pre_review ORDER BY team_id")) {
            pre.computeIfAbsent(text(row, "version_id") + "#" + integer(row, "round_no"), k -> new ArrayList<>()).add(row);
        }
        Map<String, List<Map<String, Object>>> publications = new HashMap<>();
        for (Map<String, Object> row : store.rows(
                "SELECT * FROM publications ORDER BY start_at DESC,publication_id DESC")) {
            publications.computeIfAbsent(text(row, "version_id"), k -> new ArrayList<>()).add(row);
        }
        List<Map<String, Object>> all = new ArrayList<>();
        for (Map<String, Object> candidate : candidates) {
            if (!canSee(actor, candidate)) continue;
            Map<String, Object> state = buildState(actor, candidate, reviews.get(text(candidate, "version_id")),
                    pre, publications.getOrDefault(text(candidate, "version_id"), List.of()), null);
            if (matches(state, params)) all.add(state);
        }
        return page(all, page, size);
    }

    public Map<String, Object> detail(Actor actor, String versionId) {
        requireReader(actor);
        Map<String, Object> candidate = perf.candidate(versionId, actor.traceId());
        if (!canSee(actor, candidate)) throw ApiError.denied();
        Map<String, Object> review = store.optional("SELECT * FROM workflow_review WHERE version_id=?", versionId);
        Map<String, List<Map<String, Object>>> pre = new HashMap<>();
        for (Map<String, Object> row : store.rows(
                "SELECT * FROM workflow_pre_review WHERE version_id=? ORDER BY round_no,team_id", versionId)) {
            pre.computeIfAbsent(versionId + "#" + integer(row, "round_no"), k -> new ArrayList<>()).add(row);
        }
        List<Map<String, Object>> pubs = store.rows(
                "SELECT * FROM publications WHERE version_id=? ORDER BY start_at DESC,publication_id DESC", versionId);
        List<Map<String, Object>> history = store.rows(
                "SELECT * FROM workflow_review_action WHERE version_id=? ORDER BY occurred_at,action_id", versionId);
        return buildState(actor, candidate, review, pre, pubs, history);
    }

    public Map<String, Object> preReview(Actor actor, String key, String versionId, Map<String, Object> body) {
        requireTeamLeader(actor);
        String decision = choice(body, "decision", "APPROVE", "REJECT");
        String comment = comment(body, decision);
        int expected = integer(body, "expected_version");
        String operation = "review-pre:" + versionId;
        Map<String, Object> replay = store.replay(actor, operation, key, body);
        if (replay != null) return replay;
        Map<String, Object> candidate = perf.candidate(versionId, actor.traceId());
        List<String> teams = teams(candidate);
        if (!teams.contains(actor.scopeId())) throw ApiError.denied();
        if (teams.isEmpty()) throw ApiError.conflict("NO_TEAMS", "该结果没有可预审的乘务队");
        perf.verify(versionId, actor.traceId());
        return store.write(actor, operation, key, body, () -> {
            Map<String, Object> review = ensureReview(candidate);
            int current = integer(review, "version");
            if (expected != current) throw ApiError.conflict("VERSION_CONFLICT", "结果审核状态已变化，请刷新后重试");
            if (!"CALCULATED".equals(text(review, "status"))) {
                throw ApiError.conflict("INVALID_STATE", "当前状态不允许队级预审");
            }
            int round = integer(review, "round_no");
            if (store.optional("SELECT * FROM workflow_pre_review WHERE version_id=? AND round_no=? AND team_id=?",
                    versionId, round, actor.scopeId()) != null) {
                throw ApiError.conflict("ALREADY_REVIEWED", "本队本轮已经提交预审意见");
            }
            String now = store.now();
            store.db.update("""
                    INSERT INTO workflow_pre_review(version_id,round_no,team_id,reviewer_id,decision,comment,
                        decided_at,trace_id) VALUES(?,?,?,?,?,?,?,?)
                    """, versionId, round, actor.scopeId(), actor.id(), decision, comment, now, actor.traceId());
            int after = current + 1;
            String nextStatus = "CALCULATED";
            int nextRound = round;
            if ("REJECT".equals(decision)) {
                nextRound = round + 1;
                store.db.update("""
                        UPDATE workflow_review SET status='CALCULATED',version=?,round_no=?,submitted_by=NULL,
                            final_reviewer_id=NULL,final_comment=NULL,final_decided_at=NULL,updated_at=?
                        WHERE version_id=? AND version=?
                        """, after, nextRound, now, versionId, current);
            } else {
                Integer approved = store.db.queryForObject("""
                        SELECT COUNT(*) FROM workflow_pre_review
                        WHERE version_id=? AND round_no=? AND decision='APPROVE'
                        """, Integer.class, versionId, round);
                boolean complete = approved != null && approved >= teams.size();
                nextStatus = complete ? "PRE_REVIEWED" : "CALCULATED";
                store.db.update("""
                        UPDATE workflow_review SET status=?,version=?,submitted_by=?,updated_at=?
                        WHERE version_id=? AND version=?
                        """, nextStatus, after, complete ? actor.id() : null, now, versionId, current);
            }
            recordAction(versionId, round, "PRE_REVIEW", actor.scopeId(), actor, decision, comment,
                    "CALCULATED", nextStatus, current, after, actor.traceId(), now);
            store.audit(actor, "REVIEW", versionId, "PRE_REVIEW_" + decision, current, after, person(actor));
            return map("resource_id", versionId, "status", nextStatus, "version", after,
                    "round_no", nextRound, "team_id", actor.scopeId(), "decision", decision);
        });
    }

    public Map<String, Object> finalReview(Actor actor, String key, String versionId, Map<String, Object> body) {
        requireDept(actor);
        String decision = choice(body, "decision", "APPROVE", "REJECT");
        String comment = comment(body, decision);
        int expected = integer(body, "expected_version");
        String operation = "review-final:" + versionId;
        Map<String, Object> replay = store.replay(actor, operation, key, body);
        if (replay != null) return replay;
        Map<String, Object> candidate = perf.candidate(versionId, actor.traceId());
        if (actor.id().equals(text(candidate, "operator_id"))) {
            throw new ApiError(403, "SEPARATION_OF_DUTIES", "终审主体不得是提交核算的人员");
        }
        perf.verify(versionId, actor.traceId());
        return store.write(actor, operation, key, body, () -> {
            Map<String, Object> review = store.optional("SELECT * FROM workflow_review WHERE version_id=?", versionId);
            if (review == null) throw ApiError.conflict("INVALID_STATE", "结果尚未完成队级预审");
            int current = integer(review, "version");
            if (expected != current) throw ApiError.conflict("VERSION_CONFLICT", "结果审核状态已变化，请刷新后重试");
            if (!"PRE_REVIEWED".equals(text(review, "status"))) {
                throw ApiError.conflict("INVALID_STATE", "仅全部相关乘务队预审通过后才能进行部门终审");
            }
            int round = integer(review, "round_no");
            boolean priorActor = actor.id().equals(text(review, "submitted_by"));
            if (!priorActor) {
                priorActor = store.rows("""
                        SELECT reviewer_id FROM workflow_pre_review
                        WHERE version_id=? AND round_no=? AND decision='APPROVE'
                        """, versionId, round).stream().anyMatch(r -> actor.id().equals(text(r, "reviewer_id")));
            }
            if (priorActor) {
                throw new ApiError(403, "SEPARATION_OF_DUTIES", "终审主体不得是提交或预审该结果的人员");
            }
            String now = store.now();
            int after = current + 1;
            String nextStatus = "APPROVED";
            int nextRound = round;
            if ("REJECT".equals(decision)) {
                nextStatus = "CALCULATED";
                nextRound = round + 1;
                store.db.update("""
                        UPDATE workflow_review SET status='CALCULATED',version=?,round_no=?,submitted_by=NULL,
                            final_reviewer_id=NULL,final_comment=NULL,final_decided_at=NULL,updated_at=?
                        WHERE version_id=? AND version=?
                        """, after, nextRound, now, versionId, current);
            } else {
                store.db.update("""
                        UPDATE workflow_review SET status='APPROVED',version=?,final_reviewer_id=?,
                            final_comment=?,final_decided_at=?,updated_at=? WHERE version_id=? AND version=?
                        """, after, actor.id(), comment, now, now, versionId, current);
            }
            recordAction(versionId, round, "FINAL_REVIEW", null, actor, decision, comment,
                    "PRE_REVIEWED", nextStatus, current, after, actor.traceId(), now);
            store.audit(actor, "REVIEW", versionId, "FINAL_REVIEW_" + decision, current, after, Map.of());
            return map("resource_id", versionId, "status", nextStatus, "version", after,
                    "round_no", nextRound, "decision", decision);
        });
    }

    private Map<String, Object> ensureReview(Map<String, Object> candidate) {
        String versionId = text(candidate, "version_id");
        Map<String, Object> review = store.optional("SELECT * FROM workflow_review WHERE version_id=?", versionId);
        if (review != null) return review;
        String now = store.now();
        store.db.update("""
                INSERT INTO workflow_review(version_id,period_id,scope_type,scope_id,business_version,status,
                    version,round_no,created_at,updated_at) VALUES(?,?,?,?,?,'CALCULATED',1,1,?,?)
                """, versionId, text(candidate, "period_id"), text(candidate, "scope_type"), text(candidate, "scope_id"),
                integer(candidate, "business_version"), now, now);
        return store.one("SELECT * FROM workflow_review WHERE version_id=?", versionId);
    }

    private void recordAction(String versionId, int round, String step, String teamId, Actor actor,
                              String decision, String comment, String beforeStatus, String afterStatus,
                              int beforeVersion, int afterVersion, String trace, String now) {
        store.db.update("""
                INSERT INTO workflow_review_action(action_id,version_id,round_no,step,team_id,actor_id,actor_role,
                    decision,comment,before_status,after_status,before_version,after_version,occurred_at,trace_id)
                VALUES(?,?,?,?,?,?,?,?,?,?,?,?,?,?,?)
                """, id("RVA"), versionId, round, step, teamId, actor.id(), actor.role(), decision, comment,
                beforeStatus, afterStatus, beforeVersion, afterVersion, now, trace);
    }

    private static String comment(Map<String, Object> body, String decision) {
        String comment = text(body, "comment").strip();
        if (comment.length() > 1900) throw ApiError.invalid("INVALID_FIELD", "审核意见不能超过 1900 个字符");
        if ("REJECT".equals(decision) && comment.isEmpty()) {
            throw ApiError.invalid("REQUIRED_FIELD", "退回或驳回时必须填写原因");
        }
        return comment;
    }

    private static Map<String, Object> person(Actor actor) {
        return "TEAM".equals(actor.scopeType()) ? map("team_id", actor.scopeId()) : Map.of();
    }

    private Map<String, Object> buildState(Actor actor, Map<String, Object> candidate, Map<String, Object> review,
                                           Map<String, List<Map<String, Object>>> preGroup,
                                           List<Map<String, Object>> pubs, List<Map<String, Object>> history) {
        String versionId = text(candidate, "version_id");
        List<String> teams = teams(candidate);
        String status;
        int version;
        int round;
        boolean derived;
        Map<String, Object> currentPub = pubs.isEmpty() ? null : pubs.getFirst();
        if (review == null) {
            derived = true;
            status = currentPub == null ? ("CALCULATED".equals(text(candidate, "calc_status")) ? "CALCULATED" : "STALE")
                    : text(currentPub, "status");
            version = currentPub == null ? 1 : integer(currentPub, "version");
            round = 1;
        } else {
            derived = false;
            status = text(review, "status");
            version = integer(review, "version");
            round = integer(review, "round_no");
        }
        List<Map<String, Object>> pre = review == null ? List.of()
                : preGroup.getOrDefault(versionId + "#" + round, List.of());
        Set<String> approvedTeams = new HashSet<>();
        for (Map<String, Object> row : pre) {
            if ("APPROVE".equals(text(row, "decision"))) approvedTeams.add(text(row, "team_id"));
        }
        List<String> pending = new ArrayList<>();
        for (String team : teams) if (!approvedTeams.contains(team)) pending.add(team);
        Map<String, Object> state = new LinkedHashMap<>();
        state.put("version_id", versionId);
        state.put("period_id", text(candidate, "period_id"));
        state.put("scope_type", text(candidate, "scope_type"));
        state.put("scope_id", text(candidate, "scope_id"));
        state.put("business_version", integer(candidate, "business_version"));
        state.put("calc_status", text(candidate, "calc_status"));
        state.put("created_at", candidate.get("created_at"));
        state.put("status", status);
        state.put("version", version);
        state.put("round_no", round);
        state.put("teams", teams);
        state.put("pre_reviews", pre);
        state.put("approved_teams", new ArrayList<>(approvedTeams));
        state.put("pending_teams", pending);
        state.put("submitted_by", review == null ? null : review.get("submitted_by"));
        state.put("final_reviewer_id", review == null ? null : review.get("final_reviewer_id"));
        state.put("final_comment", review == null ? null : review.get("final_comment"));
        state.put("final_decided_at", review == null ? null : review.get("final_decided_at"));
        state.put("stale", !"CALCULATED".equals(text(candidate, "calc_status")));
        state.put("derived", derived);
        Map<String, Object> publication = currentPub == null ? null : PublicationService.view(currentPub, clock.instant());
        state.put("publication", publication);
        List<String> actions = new ArrayList<>();
        boolean active = "CALCULATED".equals(text(candidate, "calc_status"));
        if ("TEAM_LEADER".equals(actor.role()) && "TEAM".equals(actor.scopeType()) && active
                && "CALCULATED".equals(status) && teams.contains(actor.scopeId())
                && pre.stream().noneMatch(p -> actor.scopeId().equals(text(p, "team_id")))) {
            actions.add("PRE_REVIEW");
        }
        if ("DEPT_REVIEWER".equals(actor.role()) && "ALL".equals(actor.scopeType())) {
            if ("PRE_REVIEWED".equals(status)) actions.add("FINAL_REVIEW");
            if ("APPROVED".equals(status)) actions.add("PUBLISH");
            if (currentPub != null && "PUBLICIZED".equals(text(currentPub, "status"))) actions.add("FINALIZE");
        }
        state.put("available_actions", actions);
        if (history != null) state.put("history", history);
        return state;
    }

    private static boolean matches(Map<String, Object> state, Map<String, String> params) {
        for (String key : List.of("status", "period_id", "scope_type", "scope_id", "version_id")) {
            String wanted = params.get(key);
            if (wanted != null && !wanted.isBlank() && !wanted.equals(text(state, key))) return false;
        }
        return true;
    }

    private static boolean canSee(Actor actor, Map<String, Object> candidate) {
        if ("ALL".equals(actor.scopeType())) return true;
        if ("TEAM".equals(actor.scopeType())) return teams(candidate).contains(actor.scopeId());
        return false;
    }

    private static List<String> teams(Map<String, Object> candidate) {
        Object value = candidate.get("teams");
        if (!(value instanceof List<?> list)) return List.of();
        return list.stream().map(String::valueOf).toList();
    }

    private static void requireReader(Actor actor) {
        if (!actor.service().isBlank() || !READERS.contains(actor.role())) throw ApiError.denied();
    }

    private static void requireTeamLeader(Actor actor) {
        if (!actor.service().isBlank() || !"TEAM_LEADER".equals(actor.role())
                || !"TEAM".equals(actor.scopeType())) throw ApiError.denied();
    }

    private static void requireDept(Actor actor) {
        if (!actor.service().isBlank() || !"DEPT_REVIEWER".equals(actor.role())
                || !"ALL".equals(actor.scopeType())) throw ApiError.denied();
    }

    private static int number(String value, int defaultValue, String field) {
        if (value == null || value.isBlank()) return defaultValue;
        try {
            return Integer.parseInt(value.strip());
        } catch (NumberFormatException ex) {
            throw ApiError.invalid("INVALID_PAGE", field + " 须为整数");
        }
    }
}
