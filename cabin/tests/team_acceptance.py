"""Exercise the unified gateway against a freshly initialized CABIN-1.1 stack."""

import argparse
import csv
import io
import json
import math
import os
import time
import uuid
from concurrent.futures import ThreadPoolExecutor
from decimal import Decimal
from pathlib import Path
from urllib.error import HTTPError
from urllib.parse import urlencode
from urllib.request import ProxyHandler, Request, build_opener


DATA = next(Path(__file__).resolve().parents[2].glob("*最终发放版")) / "02_数据包"
SEED = DATA / "01_业务数据"
BASELINES = DATA / "02_核对基准"
PERIOD = "2025-03"
TEAM = "TEAM-01-01"
EMPLOYEE = "SIM-E0001"
ALL = {"scope_type": "ALL", "scope_id": "CO-SIM"}


def rows(path):
    with path.open(encoding="utf-8-sig", newline="") as stream:
        return list(csv.DictReader(stream))


class Gateway:
    def __init__(self, origin, password, trace=None):
        self.origin = origin.rstrip("/")
        self.password = password
        self.trace = trace or "team-acceptance-" + uuid.uuid4().hex
        self.http = build_opener(ProxyHandler({}))

    def call(self, path, token=None, body=None, status=200, *, method=None, content_type="application/json"):
        headers = {"X-Trace-Id": self.trace}
        if token:
            headers["Authorization"] = "Bearer " + token
        if body is not None:
            headers.update({"Content-Type": content_type, "Idempotency-Key": uuid.uuid4().hex})
            if not isinstance(body, bytes):
                body = json.dumps(body, ensure_ascii=False).encode()
        request = Request(self.origin + path, body, headers, method=method)
        try:
            response = self.http.open(request, timeout=90)
        except HTTPError as error:
            response = error
        with response:
            data = response.read()
            media = response.headers.get_content_type()
            if data and (media == "application/json" or media.endswith("+json")):
                data = json.loads(data)
            if response.status != status:
                raise AssertionError(f"{path}: expected {status}, got {response.status}: {str(data)[:500]}")
            return data

    def api(self, path, *args, **kwargs):
        return self.call("/api/v1" + path, *args, **kwargs)

    def login(self, name):
        return self.api("/auth/login", body={"username": name, "password": self.password})["access_token"]

    def page(self, path, token, **filters):
        result = []
        number = 1
        while True:
            page = self.api(path + "?" + urlencode(dict(filters, page=number, page_size=100)), token)
            result.extend(page["items"])
            if len(result) >= page["total"]:
                return result
            assert page["items"], path
            number += 1


def wait_for(read, ready, label):
    deadline = time.monotonic() + 70
    while time.monotonic() < deadline:
        value = read()
        if ready(value):
            return value
        time.sleep(0.15)
    raise AssertionError(f"Timed out waiting for {label}: {value}")


def calculate(gateway, token, payload):
    started = time.monotonic()
    kind = "aggregate" if "cycle_id" in payload else "monthly"
    task = gateway.api("/calculations/" + kind, token, payload, 202)
    result = wait_for(
        lambda: gateway.call(task["status_url"], token),
        lambda reply: reply["status"] in ("SUCCEEDED", "FAILED"),
        "calculation",
    )
    assert result["status"] == "SUCCEEDED", result
    return result["version_id"], time.monotonic() - started


def compare(gateway, reviewer, versions, cycle):
    period_name = "cycle_id" if cycle else "period_id"
    kind = "aggregate" if cycle else "monthly"
    expected = rows(BASELINES / f"{kind}_expected.csv")
    fields = set(expected[0]) - {"result_id", "version", period_name, "employee_id"}
    indexed = {(row[period_name], row["employee_id"]): row for row in expected}
    verified = set()
    for key, version in versions.items():
        result = gateway.page("/results/aggregate" if cycle else "/results", reviewer, version_id=version)
        for actual in result:
            business = (key, actual["employee_id"])
            assert business not in verified, business
            verified.add(business)
            for field in fields:
                value = actual[field]
                assert ("" if value is None else str(value)) == indexed[business][field], (business, field, value)
    assert verified == indexed.keys(), (kind, len(verified), len(indexed))
    return len(verified)


def approve(gateway, reviewer, version, leaders, clock):
    review = gateway.api("/reviews/" + version, reviewer)
    for team in review["teams"]:
        review = gateway.api(f"/reviews/{version}/pre-review", leaders[team],
                             {"expected_version": review["version"], "decision": "APPROVE", "comment": "验收预审"})
    gateway.api(f"/reviews/{version}/final-review", reviewer,
                {"expected_version": review["version"], "decision": "APPROVE", "comment": "验收终审"})
    review = gateway.api("/reviews/" + version, reviewer)
    return gateway.api("/publications", reviewer, {
        "version_id": version, "period_id": review["period_id"], "scope_type": review["scope_type"],
        "scope_id": review["scope_id"], "start_at": clock, "expected_version": review["version"]
    }, 201)


def export(gateway, token, resource, filters=None):
    job = gateway.api("/exports/" + resource, token, {"format": "CSV", "filters": filters or {}}, 202)
    result = gateway.call(job["status_url"], token)
    file = gateway.call(result["download_url"], token)
    assert list(csv.DictReader(io.StringIO(file.decode("utf-8-sig")))), resource


def upload(gateway, token, records, columns, mode):
    csv_file = io.StringIO(newline="")
    writer = csv.DictWriter(csv_file, fieldnames=columns)
    writer.writeheader()
    writer.writerows(records)
    boundary = "cabin-" + uuid.uuid4().hex
    prefix = (f"--{boundary}\r\nContent-Disposition: form-data; name=\"mode\"\r\n\r\n{mode}\r\n"
              f"--{boundary}\r\nContent-Disposition: form-data; name=\"file\"; filename=\"sample.csv\"\r\n"
              "Content-Type: text/csv\r\n\r\n").encode()
    payload = prefix + csv_file.getvalue().encode("utf-8-sig") + f"\r\n--{boundary}--\r\n".encode()
    return gateway.api("/imports/events", token, payload, 201,
                       content_type=f"multipart/form-data; boundary={boundary}")


def performance_probe(gateway, reviewer, assistant, version, event_seed, batch_template):
    query = "/results?" + urlencode({"version_id": version, "page_size": 20})

    def sample(_):
        started = time.monotonic()
        duration_failed = False
        try:
            result = gateway.api(query, reviewer)
            assert len(result["items"]) == 20
        except (AssertionError, OSError):
            duration_failed = True
        return time.monotonic() - started, duration_failed

    with ThreadPoolExecutor(max_workers=50) as executor:
        results = list(executor.map(sample, range(50)))
    durations = sorted(duration for duration, _ in results)
    p95 = durations[math.ceil(len(durations) * 0.95) - 1]
    failures = sum(failed for _, failed in results)
    assert failures == 0 and p95 <= 2, (failures, p95)

    batch = [dict(batch_template, event_id=f"TEAM-CI-EVENT-{i}", source_no=f"TEAM-CI-SOURCE-{i}", status="DRAFT")
             for i in range(10000)]
    preview = upload(gateway, assistant, batch, event_seed[0].keys(), "PREVIEW")
    assert preview["status"] == "VALIDATED", preview
    started = time.monotonic()
    committed = upload(gateway, assistant, batch, event_seed[0].keys(), "COMMIT")
    elapsed = time.monotonic() - started
    assert committed["total_rows"] == 10000 and committed["status"] == "IMPORTED" and elapsed <= 60, committed
    return {"concurrency": 50, "query_samples_seconds": durations, "query_p95_seconds": p95,
            "query_failures": failures, "import_rows": 10000, "import_commit_seconds": elapsed}


def verify(gateway, clock):
    assert b'/assets/' in gateway.call("/")
    assert b'app.js' in gateway.call("/performance/index.html")
    assert b'cabin.access_token' in gateway.call("/performance/api/client.js")
    gateway.api("/results", status=401)
    reviewer = gateway.login("sim_dept_reviewer")
    assistant = gateway.login("sim_team_assistant_01_01")
    employee = gateway.login("sim_emp_0001")
    auditor = gateway.login("sim_auditor")
    leaders = {u["scope_id"]: gateway.login(u["username"]) for u in rows(SEED / "users.csv")
               if u["role_code"] == "TEAM_LEADER" and u["scope_id"].startswith("TEAM-01-")}
    leader = leaders[TEAM]

    months = {}
    month_times = {}
    for period in rows(SEED / "periods.csv"):
        pid = period["period_id"]
        months[pid], month_times[pid] = calculate(gateway, reviewer,
            dict(ALL, period_id=pid, rule_set_version=period["rule_set_version"]))
    assert month_times[PERIOD] <= 10, month_times[PERIOD]
    ids = list(months.values())
    cycles = {cycle: calculate(gateway, reviewer, dict(ALL, cycle_id=cycle, monthly_version_ids=inputs))[0]
              for cycle, inputs in (("2025-H1", ids[:6]), ("2025-H2", ids[6:]), ("2025-Y", ids))}
    monthly_count = compare(gateway, reviewer, months, False)
    cycle_count = compare(gateway, reviewer, cycles, True)
    print(f"PASS gateway baseline {monthly_count} monthly and {cycle_count} cycle results", flush=True)

    v1, _ = calculate(gateway, assistant,
        {"period_id": PERIOD, "scope_type": "TEAM", "scope_id": TEAM, "rule_set_version": "CABIN-1.1"})
    first = approve(gateway, reviewer, v1, leaders, clock)
    result = gateway.page("/results", employee, version_id=v1)
    assert len(result) == 1 and result[0]["employee_id"] == EMPLOYEE
    assert any(version["version_id"] == v1 for version in gateway.api("/result-versions", employee))
    gateway.api("/results?" + urlencode({"version_id": v1, "employee_id": "SIM-E0002"}), employee, status=403)
    original = Decimal(result[0]["total_score"])
    for resource in ("employees", "assignments", "events", "results"):
        export(gateway, reviewer, resource, {"version_id": v1} if resource == "results" else None)
    print("PASS four CSV exports through gateway", flush=True)

    event_seed = rows(SEED / "events.csv")
    template = next(e for e in event_seed if e["employee_id"] == EMPLOYEE and e["source_type"] == "DOCUMENT"
                    and "2025-02-26" <= e["issued_on"] <= "2025-03-25")
    draft = {key: template[key] for key in ("employee_id", "rule_id", "rule_version", "source_type", "occurred_on",
                                           "issued_on", "received_on", "flight_no", "description")}
    draft["source_no"] = "TEAM-CI-REVIEW"
    event = gateway.api("/events", assistant, draft, 201)
    gateway.api(f"/events/{event['event_id']}/submit", assistant, {"expected_version": event["version"]})
    assignment = gateway.api("/assignments", assistant, {
        "employee_id": EMPLOYEE, "home_base_id": "BASE-01", "destination_base_id": "BASE-02",
        "position_code": "CREW", "start_at": clock, "end_at": "2026-01-02T12:00:00+08:00"
    }, 201)
    path = "/assignments/" + assignment["assignment_id"]
    submitted = gateway.api(path + "/submit", assistant, {"expected_version": assignment["version"]})
    gateway.api(path + "/review", leader, {"expected_version": submitted["version"], "decision": "APPROVE", "comment": "验收派驻"})

    appeal = gateway.api("/appeals", employee, {"publication_id": first["publication_id"],
        "reason": "验收考勤更正", "expected_version": first["version"]}, 201)
    board = gateway.api("/dashboard?" + urlencode({"version_id": v1}), employee)
    assert board["scope"]["employee_id"] == EMPLOYEE
    for key in ("pending_events", "pending_appeals", "assigned_employee_count"):
        assert board[key] == 1, (key, board[key])
    assert set(board["indicator_times"]) == {"personnel", "event", "workflow"}, board["indicator_times"]
    print("PASS live dashboard counts, user scope and observation times", flush=True)

    appeal_path = "/appeals/" + appeal["appeal_id"]
    investigation = gateway.api(appeal_path + "/investigate", leader, {"expected_version": appeal["version"], "comment": "核对考勤"})
    accepted = gateway.api(appeal_path + "/decision", reviewer, {"expected_version": investigation["version"],
        "decision": "ACCEPT", "correction_kind": "ATTENDANCE", "reason": "核准修订缺勤天数"})
    assert accepted["status"] == "CORRECTION_PENDING"
    attendance = gateway.page("/attendance", assistant, period_id=PERIOD, employee_id=EMPLOYEE)[0]
    assert attendance["duty_days"] > 0 and attendance["absence_days"] == 0
    work = {key: attendance[key] for key in ("duty_days", "absence_days", "flight_minutes", "flight_count")}
    work["absence_days"] += 1
    correction = gateway.api("/attendance-corrections", assistant, {"attendance_id": attendance["attendance_id"],
        "expected_version": attendance["version"], "work": work, "reason": "验收更正", "appeal_id": appeal["appeal_id"]}, 201)
    correction_path = "/attendance-corrections/" + correction["revision_id"]
    submitted = gateway.api(correction_path + "/submit", assistant, {"expected_version": correction["version"]})
    gateway.api(correction_path + "/review", reviewer, {"expected_version": submitted["version"],
        "decision": "APPROVE", "comment": "确认原公示的考勤修订"})
    recalc = wait_for(lambda: gateway.api(appeal_path, reviewer),
                      lambda a: a["commands"] and all(c["state"] == "CALCULATED" for c in a["commands"]),
                      "attendance correction recalculation")
    v2 = recalc["commands"][0]["version_id"]
    second = approve(gateway, reviewer, v2, leaders, clock)
    wait_for(lambda: gateway.api(appeal_path, employee), lambda a: a["status"] == "CLOSED", "appeal closure")
    old_publication = gateway.api("/publications/" + first["publication_id"], reviewer)
    assert old_publication["status"] == "SUPERSEDED"
    updated = gateway.page("/results", employee, version_id=v2)
    assert len(updated) == 1 and Decimal(updated[0]["total_score"]) == original - 1

    audit = gateway.page("/audits", auditor, traceId=gateway.trace)
    assert {row["service"] for row in audit} == {"identity", "personnel", "event", "performance", "workflow"}
    print("PASS attendance appeal v1→v2, re-review, re-publication, closure and five-domain audit", flush=True)

    metrics = performance_probe(gateway, reviewer, assistant, v2, event_seed, template)
    metrics["monthly_240_seconds"] = month_times
    print(f"PASS load probe p95={metrics['query_p95_seconds']:.3f}s import={metrics['import_commit_seconds']:.3f}s", flush=True)
    return {"trace_id": gateway.trace, "publication_id": second["publication_id"], "publication_end": second["end_at"],
            "base_version": v1, "corrected_version": v2, "monthly_rows": monthly_count, "cycle_rows": cycle_count,
            "metrics": metrics}


def finalize(gateway, state):
    reviewer = gateway.login("sim_dept_reviewer")
    path = "/publications/" + state["publication_id"]
    publication = gateway.api(path, reviewer)
    finalized = gateway.api(path + "/finalize", reviewer,
                            {"expected_version": publication["version"], "comment": "申诉已结清，公示到期"})
    assert finalized["status"] == "FINALIZED", finalized
    state["finalized"] = True
    print("PASS archived corrected publication after the new 48-hour window", flush=True)
    return state


def verify_outage(gateway, state):
    reviewer = gateway.login("sim_dept_reviewer")
    payload = dict(ALL, period_id="2025-04", rule_set_version="CABIN-1.1")
    task = gateway.api("/calculations/monthly", reviewer, payload, 202)
    result = wait_for(lambda: gateway.call(task["status_url"], reviewer),
                      lambda t: t["status"] in ("SUCCEEDED", "FAILED"), "source outage")
    assert result["status"] == "FAILED" and result["failure_code"] == "DEPENDENCY_UNAVAILABLE", result
    assert not result["version_id"]
    assert gateway.page("/results", reviewer, version_id=state["corrected_version"])
    state["source_outage"] = {"failed_task": task["task_id"], "payload": payload, "failure_code": result["failure_code"]}
    print("PASS event outage leaves the formal result readable and the failed task without a version", flush=True)
    return state


def verify_recovery(gateway, state):
    reviewer = gateway.login("sim_dept_reviewer")
    version, elapsed = calculate(gateway, reviewer, state["source_outage"]["payload"])
    state["source_outage"].update(recovered_version=version, recovered_seconds=elapsed)
    print("PASS calculation succeeds after restarting the event service", flush=True)
    return state


def main():
    if not __debug__:
        raise RuntimeError("Run acceptance with assertions enabled")
    parser = argparse.ArgumentParser()
    parser.add_argument("--state", type=Path, default=Path("target/team-acceptance.json"))
    parser.add_argument("--phase", choices=("verify", "outage", "recover", "finalize"), default="verify")
    args = parser.parse_args()
    state = {} if args.phase == "verify" else json.loads(args.state.read_text(encoding="utf-8"))
    gateway = Gateway(os.environ["CABIN_TEST_URL"], os.environ["CABIN_ACCEPTANCE_PASSWORD"], state.get("trace_id"))
    if args.phase == "verify":
        result = verify(gateway, os.environ["CABIN_FIXED_CLOCK"])
    else:
        result = {"outage": verify_outage, "recover": verify_recovery, "finalize": finalize}[args.phase](gateway, state)
    args.state.parent.mkdir(parents=True, exist_ok=True)
    args.state.write_text(json.dumps(result, indent=2) + "\n", encoding="utf-8")


if __name__ == "__main__":
    main()
