"""Verify AC-31 and AC-32 through the gateway on a fresh stack with an adjustable workflow clock."""

import argparse
from datetime import datetime, timedelta
from decimal import Decimal
import json
import os
from pathlib import Path

from team_acceptance import ALL, BASE, SEED, Gateway, appeal_for, approve, await_calculations, calculate, rows, wait_for

PERIOD = "2025-07"
REVIEWER = "sim_cross_base_reviewer"


class CrossBaseAcceptance:
    def __init__(self, gateway, clock):
        self.gateway = gateway
        self.clock = clock
        self.now = datetime.fromisoformat(clock)
        users = rows(SEED / "users.csv")
        self.employee_names = {u["employee_id"]: u["username"] for u in users if u["role_code"] == "EMPLOYEE"}
        self.leader_names = {u["scope_id"]: u["username"] for u in users if u["role_code"] == "TEAM_LEADER"}
        self.sessions = {}

    def login(self, name):
        if name not in self.sessions:
            self.sessions[name] = self.gateway.login(name)
        return self.sessions[name]

    def employee(self, employee_id):
        return self.login(self.employee_names[employee_id])

    def leaders(self):
        return {team: self.login(name) for team, name in self.leader_names.items()}

    def own_result(self, employee_id, expected_version):
        token = self.employee(employee_id)

        def current():
            results = self.gateway.page("/results", token, period_id=PERIOD)
            assert len(results) <= 1
            return results[0] if results else {}

        return wait_for(current, lambda row: row.get("version_id") == expected_version, "effective " + employee_id)

    def correct_attendance(self, appeal):
        gateway = self.gateway
        reviewer = self.login(REVIEWER)
        assistant = self.login("sim_team_assistant_01_01")
        leader = self.login(self.leader_names[appeal["team_id"]])
        route = "/appeals/" + appeal["appeal_id"]
        investigation = gateway.api(route + "/investigate", leader,
                                    {"expected_version": appeal["version"], "comment": "核对原公示考勤"})
        accepted = gateway.api(route + "/decision", reviewer, {"expected_version": investigation["version"],
            "decision": "ACCEPT", "correction_kind": "ATTENDANCE", "reason": "核准考勤修订"})
        assert accepted["status"] == "CORRECTION_PENDING"
        attendance, = gateway.page("/attendance", assistant, period_id=PERIOD, employee_id=appeal["employee_id"])
        assert attendance["absence_days"] == 0
        work = {k: attendance[k] for k in ("duty_days", "absence_days", "flight_minutes", "flight_count")}
        work["absence_days"] = 1
        correction = gateway.api("/attendance-corrections", assistant,
            {"attendance_id": attendance["attendance_id"], "expected_version": attendance["version"], "work": work,
             "reason": "核对缺勤天数", "appeal_id": appeal["appeal_id"]}, 201)
        revision_route = "/attendance-corrections/" + correction["revision_id"]
        submitted = gateway.api(revision_route + "/submit", assistant, {"expected_version": correction["version"]})
        gateway.api(revision_route + "/review", reviewer,
                    {"expected_version": submitted["version"], "decision": "APPROVE", "comment": "确认考勤修订"})
        recalc = await_calculations(gateway, reviewer, appeal["appeal_id"], {PERIOD})
        assert recalc["publication_id"] == appeal["publication_id"]
        assert recalc["target_version_id"] == appeal["target_version_id"]
        command, = recalc["commands"]
        assert (command["scope_type"], command["scope_id"]) == (BASE["scope_type"], BASE["scope_id"]), command
        return command

    def prepare(self):
        gateway = self.gateway
        gateway.api("/users", self.login("sim_system_admin"),
                    {"username": REVIEWER, "role_code": "DEPT_REVIEWER", "scope_type": "ALL", "scope_id": "CO-SIM",
                     "initial_password": gateway.password}, 201)
        eligible = {r["employee_id"] for r in rows(SEED / "attendance.csv") if r["period_id"] == PERIOD
                    and 0 < int(r["duty_days"]) <= 28 and int(r["absence_days"]) == 0}
        employees = rows(SEED / "employees.csv")
        first_a, second_a = [e["employee_id"] for e in employees if e["team_id"] == "TEAM-01-01"
                             and e["employee_id"] in eligible][:2]
        employee_b = next(e["employee_id"] for e in employees if e["team_id"] == "TEAM-02-01"
                          and e["employee_id"] in eligible)
        user_ids = (first_a, second_a, employee_b)
        old_version, _ = calculate(gateway, self.login("sim_dept_reviewer"),
                                   dict(ALL, period_id=PERIOD, rule_set_version="CABIN-1.1"))
        reviewer = self.login(REVIEWER)
        old = approve(gateway, reviewer, old_version, self.leaders(), self.clock)
        assert old["appeal_open"] and old["result_version"] == 1
        old_scores = {user: self.own_result(user, old_version)["total_score"] for user in user_ids}
        appeals = [appeal_for(gateway, self.employee(user), old, "核对原全司公示考勤") for user in user_ids]
        assert all(appeal["target_version_id"] == old_version for appeal in appeals)
        correction = self.correct_attendance(appeals[0])

        cutover = (self.now + timedelta(hours=12)).isoformat()
        new = approve(gateway, reviewer, correction["version_id"], self.leaders(), cutover)
        assert new["result_version"] == 2 and not new["appeal_open"]
        before = {user: self.own_result(user, old_version)["version_id"] for user in user_ids}
        return {"original": old, "base_replacement": new, "cutover": cutover,
                "archive_at": (datetime.fromisoformat(old["end_at"]) + timedelta(seconds=1)).isoformat(),
                "appeals": appeals, "old_scores": old_scores, "before_cutover": before, "first_command": correction}

    def cutover(self, state):
        gateway = self.gateway
        reviewer = self.login(REVIEWER)
        old, new = state["original"], state["base_replacement"]
        first_a, second_a, employee_b = [appeal["employee_id"] for appeal in state["appeals"]]
        scores = {user: self.own_result(user, version) for user, version in
                  ((first_a, new["version_id"]), (second_a, new["version_id"]), (employee_b, old["version_id"]))}
        assert Decimal(scores[first_a]["total_score"]) == Decimal(state["old_scores"][first_a]) - 1
        assert scores[employee_b]["total_score"] == state["old_scores"][employee_b]
        old_b = gateway.api("/publications/" + old["publication_id"], self.employee(employee_b))
        assert old_b["appeal_open"] and old_b["end_at"] == old["end_at"]
        closed_window = gateway.api("/appeals", self.employee(first_a), {"publication_id": old["publication_id"],
                                    "reason": "验证旧全司公示入口", "expected_version": old["version"]}, 409)
        assert closed_window["code"] == "PUBLICATION_CLOSED"
        for appeal in state["appeals"][1:]:
            current = gateway.api("/appeals/" + appeal["appeal_id"], reviewer)
            assert current["status"] == "SUBMITTED"
            assert (current["publication_id"], current["target_version_id"]) == (old["publication_id"], old["version_id"])

        correction = self.correct_attendance(state["appeals"][1])
        third = approve(gateway, reviewer, correction["version_id"], self.leaders(), self.clock)
        assert third["result_version"] == 3 and third["appeal_open"]
        after = {user: self.own_result(user, version)["total_score"] for user, version in
                 ((first_a, third["version_id"]), (second_a, third["version_id"]), (employee_b, old["version_id"]))}
        assert after[first_a] == scores[first_a]["total_score"]
        assert Decimal(after[second_a]) == Decimal(scores[second_a]["total_score"]) - 1
        assert after[employee_b] == scores[employee_b]["total_score"]
        for appeal in state["appeals"][:2]:
            wait_for(lambda: gateway.api("/appeals/" + appeal["appeal_id"], reviewer),
                     lambda row: row["status"] == "CLOSED", "approved original appeal closed")
        state.update(after_cutover={user: row["version_id"] for user, row in scores.items()},
                     retained_original_window=old_b["end_at"], third_publication=third,
                     after_second_correction=after, second_command=correction)

    def archive(self, state):
        gateway = self.gateway
        reviewer = self.login(REVIEWER)
        old, third = state["original"], state["third_publication"]
        route = "/publications/" + old["publication_id"]
        current = gateway.api(route, reviewer)
        assert not current["appeal_open"]
        pending = state["appeals"][2]
        body = {"expected_version": current["version"], "comment": "原公示期满"}
        blocked = gateway.api(route + "/finalize", reviewer, body, 409)
        assert blocked["code"] == "OPEN_APPEALS" and pending["appeal_id"] in str(blocked["details"])
        appeal_route = "/appeals/" + pending["appeal_id"]
        investigation = gateway.api(appeal_route + "/investigate",
            self.login(self.leader_names[pending["team_id"]]), {"expected_version": pending["version"], "comment": "核对旧版来源"})
        decided = gateway.api(appeal_route + "/decision", reviewer,
            {"expected_version": investigation["version"], "decision": "REJECT", "reason": "原得分与来源一致"})
        assert decided["status"] == "REJECTED" and decided["target_version_id"] == old["version_id"]
        archived = gateway.api(route + "/finalize", reviewer, body)
        assert archived["status"] == "FINALIZED"
        visibility = {}
        for index, appeal in enumerate(state["appeals"]):
            version = third["version_id"] if index < 2 else old["version_id"]
            employee_id = appeal["employee_id"]
            visibility[employee_id] = self.own_result(employee_id, version)["version_id"]
        state.update(archive_before_resolution=blocked["code"], archive_after_resolution=archived["status"],
                     final_visibility=visibility)


def main():
    if not __debug__:
        raise RuntimeError("Run acceptance with assertions enabled")
    parser = argparse.ArgumentParser()
    parser.add_argument("--phase", choices=("prepare", "cutover", "archive"), required=True)
    parser.add_argument("--clock", required=True)
    parser.add_argument("--state", type=Path, default=Path("target/cross-base-acceptance.json"))
    args = parser.parse_args()
    gateway = Gateway(os.environ["CABIN_TEST_URL"], os.environ["CABIN_ACCEPTANCE_PASSWORD"], "team-cross-base-acceptance")
    test = CrossBaseAcceptance(gateway, args.clock)
    if args.phase == "prepare":
        state = test.prepare()
    else:
        state = json.loads(args.state.read_text(encoding="utf-8"))
        (test.cutover if args.phase == "cutover" else test.archive)(state)
    args.state.parent.mkdir(parents=True, exist_ok=True)
    args.state.write_text(json.dumps(state, indent=2) + "\n", encoding="utf-8")
    print("PASS cross-base appeal " + args.phase, flush=True)


if __name__ == "__main__":
    main()
