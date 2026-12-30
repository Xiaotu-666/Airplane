"""Exercise the unified gateway against a freshly initialized CABIN-1.1 stack."""

import argparse
import csv
import io
import json
import math
import os
import subprocess
import time
import uuid
from concurrent.futures import ThreadPoolExecutor
from datetime import datetime, timedelta, timezone
from decimal import Decimal
from pathlib import Path
from threading import Barrier
from urllib.error import HTTPError
from urllib.parse import urlencode
from urllib.request import BaseHandler, ProxyHandler, Request, build_opener


REPO = Path(__file__).resolve().parents[2]
DATA = next(REPO.glob("*最终发放版")) / "02_数据包"
SEED = DATA / "01_业务数据"
BASELINES = DATA / "02_核对基准"
BOUNDARY = DATA / "03_异常与边界"
PERIOD = "2025-03"
TEAM = "TEAM-01-01"
EMPLOYEE = "SIM-E0001"
ALL = {"scope_type": "ALL", "scope_id": "CO-SIM"}
BASE = {"scope_type": "BASE", "scope_id": "BASE-01"}


def rows(path):
    with path.open(encoding="utf-8-sig", newline="") as stream:
        return list(csv.DictReader(stream))


class Gateway:
    def __init__(self, origin, password, trace=None):
        self.origin = origin.rstrip("/")
        self.password = password
        self.trace = trace or "team-acceptance-" + uuid.uuid4().hex
        self.http = build_opener(ProxyHandler({}))

    def call(self, path, token=None, body=None, status=200, *, method=None, content_type="application/json",
             key=None, headers=None):
        headers = {"X-Trace-Id": self.trace, **(headers or {})}
        if token:
            headers["Authorization"] = "Bearer " + token
        if body is not None:
            headers.update({"Content-Type": content_type, "Idempotency-Key": key or uuid.uuid4().hex})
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
            expected = status if isinstance(status, tuple) else (status,)
            if response.status not in expected:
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


def calculate(gateway, token, payload, evidence=None):
    started = time.monotonic()
    kind = "aggregate" if "cycle_id" in payload else "monthly"
    path = "/calculations/" + kind
    key = uuid.uuid4().hex
    task = gateway.api(path, token, payload, 202, key=key)
    result = wait_for(
        lambda: gateway.call(task["status_url"], token),
        lambda reply: reply["status"] in ("SUCCEEDED", "FAILED"),
        "calculation",
    )
    assert result["status"] == "SUCCEEDED", result
    if evidence is not None:
        replay = gateway.api(path, token, payload, 202, key=key)
        assert replay["task_id"] == task["task_id"]
        conflict = gateway.api(path, token, dict(payload, period_id="2025-04"), 409, key=key)
        assert conflict["code"] == "IDEMPOTENCY_CONFLICT", conflict
        evidence.update(task_id=task["task_id"], replay_task_id=replay["task_id"], conflict=conflict["code"])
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


def review_result(gateway, reviewer, version, leaders, *, race=False, applicant=None):
    review = gateway.api("/reviews/" + version, reviewer)
    remaining = list(review["teams"])
    race_evidence = []
    if race:
        assert len(remaining) >= 2
        gate = Barrier(2, timeout=15)
        expected = review["version"]

        def pre_review(team):
            gate.wait()
            reply = gateway.api(f"/reviews/{version}/pre-review", leaders[team],
                                {"expected_version": expected, "decision": "APPROVE", "comment": "并发预审"},
                                (200, 409))
            return team, reply

        with ThreadPoolExecutor(max_workers=2) as workers:
            outcomes = dict(workers.map(pre_review, remaining[:2]))
        winners = [team for team, reply in outcomes.items() if reply.get("decision") == "APPROVE"]
        losers = [team for team, reply in outcomes.items() if reply.get("code") == "VERSION_CONFLICT"]
        assert len(winners) == len(losers) == 1, outcomes
        assert outcomes[winners[0]]["version"] == expected + 1
        race_evidence = [{"team": winners[0], "expected_version": expected, "status": 200},
                         {"team": losers[0], "expected_version": expected, "status": 409,
                          "code": "VERSION_CONFLICT"}]
        remaining.remove(winners[0])
        review = gateway.api("/reviews/" + version, reviewer)
    for team in remaining:
        review = gateway.api(f"/reviews/{version}/pre-review", leaders[team],
                             {"expected_version": review["version"], "decision": "APPROVE", "comment": "验收预审"})
    final_body = {"expected_version": review["version"], "decision": "APPROVE", "comment": "验收终审"}
    if applicant:
        denied = gateway.api(f"/reviews/{version}/final-review", applicant, final_body, 403)
        assert denied["code"] == "SEPARATION_OF_DUTIES", denied
    gateway.api(f"/reviews/{version}/final-review", reviewer, final_body)
    return gateway.api("/reviews/" + version, reviewer), race_evidence


def publication_request(review, clock):
    return {
        "version_id": review["version_id"], "period_id": review["period_id"], "scope_type": review["scope_type"],
        "scope_id": review["scope_id"], "start_at": clock, "expected_version": review["version"]
    }


def approve(gateway, reviewer, version, leaders, clock):
    review, _ = review_result(gateway, reviewer, version, leaders)
    return gateway.api("/publications", reviewer, publication_request(review, clock), 201)


class DropPublicationReply(BaseHandler):
    def http_response(self, request, response):
        if request.get_method() == "POST" and request.selector == "/api/v1/publications" and response.status == 201:
            response.close()
            raise TimeoutError("simulated lost publication response")
        return response

    https_response = http_response


def publish_with_retry(gateway, reviewer, version, leaders, clock):
    review = gateway.api("/reviews/" + version, reviewer)
    payload = publication_request(review, clock)
    denied = gateway.api("/publications", reviewer, payload, 409)
    assert denied["code"] == "REVIEW_REQUIRED", denied
    review, race = review_result(gateway, reviewer, version, leaders, race=True)
    payload = publication_request(review, clock)
    key = uuid.uuid4().hex
    lossy = Gateway(gateway.origin, gateway.password, gateway.trace)
    lossy.http.add_handler(DropPublicationReply())
    try:
        lossy.api("/publications", reviewer, payload, 201, key=key)
    except TimeoutError as failure:
        assert failure.args == ("simulated lost publication response",)
    else:
        raise AssertionError("Publication response was delivered to the client")
    committed, = gateway.page("/publications", reviewer, version_id=version)
    replay = gateway.api("/publications", reviewer, payload, 201, key=key)
    assert committed == replay
    assert len(gateway.page("/publications", reviewer, version_id=version)) == 1
    repeat_key = uuid.uuid4().hex
    assert gateway.api("/publications", reviewer, payload, 201, key=repeat_key) == committed
    changed = dict(payload, expected_version=payload["expected_version"] + 1)
    for used_key in (key, repeat_key):
        conflict = gateway.api("/publications", reviewer, changed, 409, key=used_key)
        assert conflict["code"] == "IDEMPOTENCY_CONFLICT", conflict
    evidence = {"publication": committed, "request": payload, "retry_key": key, "concurrent_reviews": race,
                "unreviewed_publish": denied["code"], "response_lost": True, "duplicate_publications": 0}
    print("PASS unreviewed publication rejected, simultaneous review 200/409, lost response replayed", flush=True)
    return committed, evidence


def export(gateway, token, resource, filters=None):
    job = gateway.api("/exports/" + resource, token, {"format": "CSV", "filters": filters or {}}, 202)
    result = gateway.call(job["status_url"], token)
    file = gateway.call(result["download_url"], token)
    result_rows = list(csv.DictReader(io.StringIO(file.decode("utf-8-sig"))))
    assert result_rows, resource
    return result_rows


def upload(gateway, token, records, columns, mode, status=201):
    csv_file = io.StringIO(newline="")
    writer = csv.DictWriter(csv_file, fieldnames=columns)
    writer.writeheader()
    writer.writerows(records)
    boundary = "cabin-" + uuid.uuid4().hex
    prefix = (f"--{boundary}\r\nContent-Disposition: form-data; name=\"mode\"\r\n\r\n{mode}\r\n"
              f"--{boundary}\r\nContent-Disposition: form-data; name=\"file\"; filename=\"sample.csv\"\r\n"
              "Content-Type: text/csv\r\n\r\n").encode()
    payload = prefix + csv_file.getvalue().encode("utf-8-sig") + f"\r\n--{boundary}--\r\n".encode()
    return gateway.api("/imports/events", token, payload, status,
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
    assert committed["total_rows"] == 10000 and committed["status"] == "IMPORTED" and elapsed < 10, (committed, elapsed)
    return {"concurrency": 50, "query_samples_seconds": durations, "query_p95_seconds": p95,
            "query_failures": failures, "import_rows": 10000, "import_commit_seconds": elapsed}


def verify_baseline(gateway):
    assert b'/assets/' in gateway.call("/")
    assert b'standalone.js' in gateway.call("/performance/index.html")
    assert b'mountPerformance' in gateway.call("/performance/standalone.js")
    assert b'createPerformanceClient' in gateway.call("/performance/api/client.js")
    gateway.api("/results", status=401)
    reviewer = gateway.login("sim_dept_reviewer")
    reserved_rule = gateway.api("/rules", reviewer, {"rule_id": "TEAM-CI-FULL-ATTENDANCE",
        "rule_version": "1.0", "category": "ATTENDANCE", "rule_name": "全勤奖励", "points": "1.00",
        "effective_from": "2024-12-26", "effective_to": "2025-12-25"}, 422)
    assert reserved_rule["code"] == "FULL_ATTENDANCE_AUTOMATIC", reserved_rule
    idempotency = {}
    months = {}
    month_times = {}
    for period in rows(SEED / "periods.csv"):
        pid = period["period_id"]
        months[pid], month_times[pid] = calculate(gateway, reviewer,
            dict(ALL, period_id=pid, rule_set_version=period["rule_set_version"]),
            idempotency if pid == PERIOD else None)
    assert month_times[PERIOD] <= 10, month_times[PERIOD]
    ids = list(months.values())
    cycles = {cycle: calculate(gateway, reviewer, dict(ALL, cycle_id=cycle, monthly_version_ids=inputs))[0]
              for cycle, inputs in (("2025-H1", ids[:6]), ("2025-H2", ids[6:]), ("2025-Y", ids))}
    monthly_count = compare(gateway, reviewer, months, False)
    cycle_count = compare(gateway, reviewer, cycles, True)
    august, = gateway.page("/results", reviewer, version_id=months["2025-08"], employee_id=EMPLOYEE)
    attendance = {"rejected_rule": reserved_rule["code"], "version_id": months["2025-08"],
                  **{field: august[field] for field in ("employee_id", "event_points", "attendance_points", "total_score")}}
    print(f"PASS gateway baseline {monthly_count} monthly and {cycle_count} cycle results", flush=True)
    def git(*args):
        return subprocess.check_output(["git", *args], cwd=REPO, text=True).strip()

    provenance = {"commit": git("rev-parse", "HEAD"), "tree": git("rev-parse", "HEAD^{tree}"),
                  "worktree_clean": not git("status", "--porcelain"),
                  "baseline_verified_at": datetime.now(timezone.utc).isoformat()}
    return {"trace_id": gateway.trace, "baseline_months": months, "baseline_cycles": cycles, "provenance": provenance,
            "monthly_rows": monthly_count, "cycle_rows": cycle_count, "calculation_idempotency": idempotency,
            "full_attendance_guard": attendance,
            "metrics": {"monthly_240_seconds": month_times}}


def verify_history(gateway, state, reviewer, employee):
    observed = {}
    for name, key in (("publications", "publication_id"), ("appeals", "appeal_id")):
        actual = {row[key]: row for row in gateway.page("/" + name, reviewer)}
        seed = rows(SEED / f"{name}.csv")
        assert len(actual) == len(seed), name
        for record in seed:
            current = actual[record[key]]
            assert all(str(current[field] or "") == value for field, value in record.items()), current
            version_field = "version_id" if name == "publications" else "target_version_id"
            period = record["period_id"] if name == "publications" else actual_periods[record["publication_id"]]
            assert current[version_field] == state["baseline_months"][period], current
        if name == "publications":
            actual_periods = {record["publication_id"]: record["period_id"] for record in seed}
        observed[name] = len(actual)
    first = state["baseline_months"]["2025-01"]
    projected = wait_for(lambda: gateway.api("/result-versions", employee),
                         lambda versions: any(v["version_id"] == first and v["publication_id"] == "PUB-01"
                                              for v in versions), "history projection in employee results")
    assert any(v["version_id"] == first and v["publication_status"] == "FINALIZED" for v in projected)
    observed["employee_history_version"] = first
    print("PASS mapped and projected 12 historical publications and 12 appeals", flush=True)
    return observed


def verify_views(gateway, state, reviewer):
    comparisons = []
    for extra in ({"base_id": "BASE-01"}, {"team_id": TEAM}, {"team_id": TEAM, "cycle_id": "2025-H1"}):
        cycle = "cycle_id" in extra
        version = state["baseline_cycles"][extra["cycle_id"]] if cycle else state["baseline_months"][PERIOD]
        filters = dict(extra, version_id=version)
        route = "/results/aggregate" if cycle else "/results"
        board = gateway.api("/dashboard?" + urlencode(filters), reviewer)
        detail = gateway.page(route, reviewer, **filters)
        assert detail and all(item["version_id"] == version for item in detail)
        assert board["version_id"] == version
        participants = [item for item in detail if item["total_score"] is not None]
        assert board["participant_count"] == len(participants)
        assert board["excluded_count"] == len(detail) - len(participants)
        for grade, count in board["grade_counts"].items():
            assert count == sum(item["grade"] == grade for item in participants)
        whole = {item["employee_id"]: item for item in gateway.page(route, reviewer, version_id=version)}
        for item in detail:
            for field in ("rank_no", "group_code", "group_size", "grade", "flight_minutes"):
                assert item[field] == whole[item["employee_id"]][field], (field, item)
        sample = {"filters": filters, "version_id": version, "detail_rows": len(detail),
                  "participants": len(participants), "ranking_sample": {
                      field: detail[0][field] for field in ("employee_id", "rank_no", "group_code", "group_size", "grade")
                  }}
        exported = {item["employee_id"]: item for item in export(gateway, reviewer, "results", filters)}
        assert exported.keys() == {item["employee_id"] for item in detail}
        for item in detail:
            for field in ("version_id", "base_id", "team_id", "rank_no", "group_size", "grade", "total_score"):
                expected = "" if item[field] is None else str(item[field])
                assert exported[item["employee_id"]][field] == expected, (field, item)
        sample["csv_rows"] = len(exported)
        comparisons.append(sample)
    print("PASS dashboard, detail, original ranks and published CSV agree across scope and period", flush=True)
    return comparisons


def verify_csv_import(gateway, assistant, event_seed, template):
    count_path = "/events?employee_id=" + EMPLOYEE
    before = gateway.api(count_path, assistant)["total"]
    invalid = rows(BOUNDARY / "invalid_events.csv")
    rejected = upload(gateway, assistant, invalid, invalid[0].keys(), "COMMIT", 422)
    expected = [(int(row["row_number"]), row["expected_error"])
                for row in rows(BOUNDARY / "invalid_events_expected.csv")]
    assert [(row["row_number"], row["code"]) for row in rejected["errors"]] == expected, rejected
    assert rejected["traceId"] == gateway.trace and rejected["status"] == "REJECTED"
    assert gateway.api(count_path, assistant)["total"] == before

    prefixes = "=+-@"
    batch = [dict(template, event_id=f"TEAM-CI-TEXT-{idx}", source_no=f"TEAM-CI-CSV-{idx}",
                  description=prefix + "测试字段", status="DRAFT") for idx, prefix in enumerate(prefixes)]
    assert Decimal(template["points_snapshot"]) < 0
    columns = event_seed[0].keys()
    imported = upload(gateway, assistant, batch, columns, "COMMIT")
    assert imported["status"] == "IMPORTED" and imported["total_rows"] == len(prefixes), imported
    assert upload(gateway, assistant, batch, columns, "COMMIT") == imported
    repeated_source = dict(batch[0], source_no=batch[0]["source_no"].lower(),
                           event_id="TEAM-CI-REPEATED-SOURCE", description="重复来源测试")
    duplicate = upload(gateway, assistant, [repeated_source], columns, "COMMIT", 422)
    assert [row["code"] for row in duplicate["errors"]] == ["DUPLICATE_SOURCE"], duplicate
    assert gateway.api(count_path, assistant)["total"] == before + len(prefixes)
    exported = {row["source_no"]: row for row in export(gateway, assistant, "events", {"employee_id": EMPLOYEE})}
    for source in batch:
        row = exported[source["source_no"]]
        assert row["description"] == "'" + source["description"]
        assert Decimal(row["points_snapshot"]) == Decimal(template["points_snapshot"])
    print("PASS six import errors, atomic rejection, duplicate file and source, safe signed CSV", flush=True)
    return {"invalid": [{"row_number": number, "code": code} for number, code in expected],
            "valid_batch": imported["batch_id"], "duplicate_source": duplicate["errors"][0]["code"],
            "employee_events_before": before, "employee_events_after": before + len(prefixes),
            "csv_text_prefixes": list(prefixes), "numeric_sample": template["points_snapshot"]}


def appeal_for(gateway, employee, publication, reason):
    return gateway.api("/appeals", employee, {"publication_id": publication["publication_id"], "reason": reason,
                                             "expected_version": publication["version"]}, 201)


def await_calculations(gateway, reviewer, appeal_id, periods):
    return wait_for(lambda: gateway.api("/appeals/" + appeal_id, reviewer),
                    lambda appeal: {command["period_id"] for command in appeal["commands"]} == periods
                    and all(command["state"] == "CALCULATED" for command in appeal["commands"]),
                    "appeal recalculations for " + ", ".join(sorted(periods)))


def result_sources(gateway, token, version, employee=EMPLOYEE):
    result, = gateway.page("/results", token, version_id=version, employee_id=employee)
    return gateway.api(f"/results/{result['result_id']}/sources?page_size=100", token)


def verify_event_correction(gateway, state, reviewer, employee, assistant, leaders, second, template, clock):
    event_path = "/events/" + template["event_id"]
    original_event = gateway.api(event_path, assistant)
    original_versions = {PERIOD: second["version_id"], "2025-04": state["baseline_months"]["2025-04"]}
    original = {period: result_sources(gateway, reviewer, version) for period, version in original_versions.items()}
    original_line, = [line for line in original[PERIOD]["items"] if line["source_id"] == template["event_id"]]
    points = Decimal(original_line["points"])
    assert points == Decimal(template["points_snapshot"])
    assert all(line["source_id"] != template["event_id"] for line in original["2025-04"]["items"])

    appeal = appeal_for(gateway, employee, second, "核实事件的发文归期")
    path = "/appeals/" + appeal["appeal_id"]
    investigated = gateway.api(path + "/investigate", leaders[TEAM],
                               {"expected_version": appeal["version"], "comment": "核实发文日期"})
    accepted = gateway.api(path + "/decision", reviewer, {"expected_version": investigated["version"],
        "decision": "ACCEPT", "correction_kind": "EVENT", "reason": "发文日更正至四月绩效月"})
    assert accepted["status"] == "CORRECTION_PENDING"
    fields = ("employee_id", "rule_id", "rule_version", "source_type", "occurred_on",
              "source_no", "flight_no", "description")
    replacement = dict({field: template[field] for field in fields}, issued_on="2025-04-02", received_on="2025-04-03")
    revision = gateway.api(event_path + "/corrections", assistant, {"replacement": replacement,
        "reason": "发文日期录入更正", "appeal_id": appeal["appeal_id"], "expected_version": original_event["version"]}, 201)
    revision_path = event_path + "/corrections/" + revision["revision_id"]
    submitted = gateway.api(revision_path + "/submit", assistant, {"expected_version": revision["version"]})
    effective = gateway.api(revision_path + "/review", reviewer, {"expected_version": submitted["version"],
        "decision": "APPROVE", "comment": "沿用原来源号并确认归期"})
    assert effective["status"] == "APPROVED" and effective["period_id"] == "2025-04", effective
    assert effective["replaces_revision"] == original_line["source_revision"], effective

    calculated = await_calculations(gateway, reviewer, appeal["appeal_id"], set(original_versions))
    assert calculated["status"] == "RECALC_PENDING"
    commands = {command["period_id"]: command for command in calculated["commands"]}
    assert all((command["scope_type"], command["scope_id"]) == ("BASE", "BASE-01")
               for command in commands.values()), commands
    publications = {}
    evidence = {"appeal_id": appeal["appeal_id"], "event_id": template["event_id"],
                "old_revision_id": original_line["source_revision"], "new_revision_id": revision["revision_id"],
                "correction_review_version": [submitted["version"], effective["version"]], "periods": {}}
    for period, delta in ((PERIOD, -points), ("2025-04", points)):
        version = commands[period]["version_id"]
        before = original[period]
        after = result_sources(gateway, reviewer, version)
        old_score = Decimal(before["result"]["total_score"])
        assert Decimal(after["result"]["total_score"]) == old_score + delta
        assert after["event_snapshot_id"] != before["event_snapshot_id"]
        assert old_score == Decimal(result_sources(gateway, reviewer, original_versions[period])["result"]["total_score"])
        lines = [line for line in after["items"] if line["source_id"] == template["event_id"]]
        if period == PERIOD:
            assert not lines
        else:
            line, = lines
            assert line["source_revision"] == revision["revision_id"] and line["appeal_id"] == appeal["appeal_id"]
            assert line["scoring_date"] == "2025-04-02" and Decimal(line["points"]) == points
        publications[period] = approve(gateway, reviewer, version, leaders, clock)
        if period == PERIOD:
            pending = gateway.api(path, employee)
            assert pending["status"] == "RECALC_PENDING", pending
        evidence["periods"][period] = {"old_version_id": original_versions[period], "new_version_id": version,
                                       "before": str(old_score), "after": after["result"]["total_score"],
                                       "publication_id": publications[period]["publication_id"]}
    closed = wait_for(lambda: gateway.api(path, employee), lambda item: item["status"] == "CLOSED",
                      "event appeal closure after both publications")
    assert all(command["state"] == "PUBLICIZED" for command in closed["commands"])
    assert gateway.api("/publications/" + second["publication_id"], reviewer)["status"] == "SUPERSEDED"
    assert gateway.api("/publications/PUB-04", reviewer)["status"] == "FINALIZED"
    other_base = gateway.api("/results?period_id=2025-04&base_id=BASE-02&page_size=1", reviewer)
    assert other_base["version_id"] == original_versions["2025-04"]
    evidence["periods"][PERIOD]["old_publication_id"] = second["publication_id"]
    evidence["periods"]["2025-04"]["other_base_publication_id"] = "PUB-04"
    evidence["status"] = closed["status"]
    evidence["rebuilt_cycles"] = {}
    def rebuilt_april():
        return next((item["version_id"] for item in gateway.api("/result-versions?period_id=2025-04", reviewer)
                     if item["scope_type"] == "ALL" and item["version"] > 1
                     and item["calc_status"] == "CALCULATED"), None)

    revised_april = wait_for(rebuilt_april, bool, "refreshed company input for April cycles")
    company_april = result_sources(gateway, reviewer, revised_april)
    assert any(line["source_revision"] == revision["revision_id"] for line in company_april["items"])
    evidence["company_april_cycle_input"] = revised_april
    for cycle in ("2025-H1", "2025-Y"):
        route = "/result-versions?" + urlencode({"cycle_id": cycle})
        def rebuilt_version():
            return next((item["version_id"] for item in gateway.api(route, reviewer)
                         if item["scope_type"] == "ALL" and item["version"] > 1
                         and item["calc_status"] == "CALCULATED"), None)
        rebuilt = wait_for(rebuilt_version, bool, "cycle rebuild " + cycle)
        recalculated, = gateway.page("/results/aggregate", reviewer, version_id=rebuilt, employee_id=EMPLOYEE)
        details = gateway.api(f"/results/{recalculated['result_id']}/sources", reviewer)
        assert any(month["period_id"] == "2025-04" and month["version_id"] == revised_april
                   for month in details["months"]), details["months"]
        evidence["rebuilt_cycles"][cycle] = rebuilt
    print("PASS event correction moves score and source across two real months, re-reviews and closes", flush=True)
    return publications[PERIOD], evidence


def verify_stale_publication(gateway, reviewer, applicant, assistant, leaders, template, clock):
    period = "2025-05"
    candidate, _ = calculate(gateway, applicant, dict(BASE, period_id=period, rule_set_version="CABIN-1.1"))
    review, _ = review_result(gateway, reviewer, candidate, leaders)
    fields = ("employee_id", "rule_id", "rule_version", "source_type", "flight_no", "description")
    draft = dict({field: template[field] for field in fields}, source_no="TEAM-CI-STALE", occurred_on="2025-05-01",
                 issued_on="2025-05-02", received_on="2025-05-03")
    event = gateway.api("/events", assistant, draft, 201)
    path = "/events/" + event["event_id"]
    submitted = gateway.api(path + "/submit", assistant, {"expected_version": event["version"]})
    forbidden = gateway.api(path + "/review", assistant, {"expected_version": submitted["version"],
        "decision": "APPROVE", "comment": "提交者无审核权限"}, 403)
    assert forbidden["code"] == "FORBIDDEN", forbidden
    gateway.api(path + "/review", leaders[TEAM], {"expected_version": submitted["version"],
        "decision": "APPROVE", "comment": "已核实原始记录"})
    stale = gateway.api("/publications", reviewer, publication_request(review, clock), 409)
    assert stale["code"] == "SOURCE_STALE" and not gateway.page("/publications", reviewer, version_id=candidate), stale
    print("PASS independent source change invalidates a previously approved candidate", flush=True)
    return {"candidate": candidate, "new_event": event["event_id"], "self_review": 403, "publish": stale["code"]}


def schedule_base_replacement(gateway, state, reviewer, applicant, employee, leaders, clock):
    period = "2025-06"
    incumbent = state["baseline_months"][period]
    version, _ = calculate(gateway, applicant, dict(BASE, period_id=period, rule_set_version="CABIN-1.1"))
    review, _ = review_result(gateway, reviewer, version, leaders)
    future = (datetime.fromisoformat(clock) + timedelta(hours=24)).isoformat()
    publication = gateway.api("/publications", reviewer, publication_request(review, future), 201)
    assert publication["appeal_open"] is False
    filters = {"period_id": period}
    before = gateway.page("/results", reviewer, **filters)
    assert len(before) == 240 and all(row["version_id"] == incumbent for row in before)
    gateway.api("/results?" + urlencode({"version_id": version}), employee, status=404)
    task = gateway.api("/exports/results", reviewer, {"format": "CSV", "filters": filters}, 202)
    historical = gateway.api("/exports/results", reviewer, {"format": "CSV", "filters": {
        "version_id": state["publication_retry"]["request"]["version_id"]
    }}, 202)
    state["frozen_export"] = {"download_url": historical["download_url"], "status_url": historical["status_url"],
                              "version_id": historical["version_id"]}
    print("PASS future base publication leaves both bases on the incumbent", flush=True)
    return {"period_id": period, "effective_at": publication["start_at"], "old_version": incumbent,
            "new_version": version, "new_publication_id": publication["publication_id"],
            "old_publication_id": "PUB-06", "frozen_download_url": task["download_url"]}


def verify_effective_bases(gateway, reviewer, state):
    scope = state["scheduled_scope"]
    filters = {"period_id": scope["period_id"]}
    base_filter = dict(filters, base_id="BASE-01")
    wait_for(lambda: gateway.api("/results?" + urlencode(base_filter), reviewer),
             lambda result: result["version_id"] == scope["new_version"], "scheduled base publication")
    current = gateway.page("/results", reviewer, **filters)
    assert len(current) == 240 and len({row["employee_id"] for row in current}) == len(current)
    assert all(row["version_id"] == (scope["new_version"] if row["base_id"] == "BASE-01" else scope["old_version"])
               for row in current)
    assert gateway.api("/publications/" + scope["old_publication_id"], reviewer)["status"] == "FINALIZED"
    board = gateway.api("/dashboard?" + urlencode(filters), reviewer)
    assert sum(row["total_score"] is not None for row in current) == board["participant_count"]
    mapping = board["scope"]["base_versions"]
    assert mapping == {row["base_id"]: row["version_id"] for row in current}
    frozen_filters = dict(filters, base_versions=",".join(f"{base}:{version}" for base, version in sorted(mapping.items())))
    assert gateway.page("/results", reviewer, **frozen_filters) == current
    exported = export(gateway, reviewer, "results", frozen_filters)
    expected = {(row["employee_id"], row["version_id"], row["rank_no"], row["group_size"]) for row in current}
    assert {(row["employee_id"], row["version_id"], int(row["rank_no"]), int(row["group_size"]))
            for row in exported if row["rank_no"]} == {row for row in expected if row[2] is not None}
    old_export = gateway.call(scope["frozen_download_url"], reviewer)
    assert {row["version_id"] for row in csv.DictReader(io.StringIO(old_export.decode("utf-8-sig")))} == {scope["old_version"]}
    superseded = state["frozen_export"]
    historical = gateway.call(superseded["status_url"], reviewer)
    file = gateway.call(superseded["download_url"], reviewer)
    assert historical["version_id"] == superseded["version_id"]
    assert {row["version_id"] for row in csv.DictReader(io.StringIO(file.decode("utf-8-sig")))} == {historical["version_id"]}
    scope.update(base_versions=mapping, base_publications=board["scope"]["base_publications"],
                 current_rows=len(current), export_rows=len(exported), frozen_export_survived=True)
    print("PASS delayed base cutover, combined rankings and export pinned before supersession", flush=True)


def verify(gateway, clock, state):
    applicant = gateway.login("sim_dept_reviewer")
    assistant = gateway.login("sim_team_assistant_01_01")
    employee = gateway.login("sim_emp_0001")
    auditor = gateway.login("sim_auditor")
    admin = gateway.login("sim_system_admin")
    gateway.api("/users", admin, {"username": "sim_acceptance_reviewer", "role_code": "DEPT_REVIEWER",
        "scope_type": "ALL", "scope_id": "CO-SIM", "initial_password": gateway.password}, 201)
    reviewer = gateway.login("sim_acceptance_reviewer")
    leaders = {u["scope_id"]: gateway.login(u["username"]) for u in rows(SEED / "users.csv")
               if u["role_code"] == "TEAM_LEADER"}
    leader = leaders[TEAM]
    state["workflow_history"] = verify_history(gateway, state, reviewer, employee)
    cycle, _ = review_result(gateway, reviewer, state["baseline_cycles"]["2025-H1"], leaders, applicant=applicant)
    gateway.api("/publications", reviewer, publication_request(cycle, clock), 201)
    state["final_review_by_applicant"] = "SEPARATION_OF_DUTIES"
    state["views"] = verify_views(gateway, state, reviewer)

    v1, _ = calculate(gateway, assistant,
        {"period_id": PERIOD, "scope_type": "TEAM", "scope_id": TEAM, "rule_set_version": "CABIN-1.1"})
    first, state["publication_retry"] = publish_with_retry(gateway, reviewer, v1, leaders, clock)
    previous_board = gateway.api("/dashboard?" + urlencode({"version_id": v1}), employee)
    state["scheduled_scope"] = schedule_base_replacement(gateway, state, reviewer, applicant, employee, leaders, clock)
    result = gateway.page("/results", employee, version_id=v1)
    assert len(result) == 1 and result[0]["employee_id"] == EMPLOYEE
    assert any(version["version_id"] == v1 for version in gateway.api("/result-versions", employee))
    gateway.api("/results?" + urlencode({"version_id": v1, "employee_id": "SIM-E0002"}), employee, status=403)
    other, = gateway.page("/results", reviewer, version_id=v1, employee_id="SIM-E0002")
    gateway.api(f"/results/{other['result_id']}/sources", employee, status=403)
    foreign = {"version_id": v1, "team_id": "TEAM-01-02"}
    gateway.api("/employees?team_id=TEAM-01-02", assistant, status=403)
    gateway.api("/dashboard?" + urlencode(foreign), assistant, status=403)
    gateway.api("/exports/results", assistant, {"format": "CSV", "filters": foreign}, 403)
    gateway.api("/publications", admin, state["publication_retry"]["request"], 403,
                headers={"X-Role-Code": "DEPT_REVIEWER", "X-Scope-Type": "ALL", "X-Scope-Id": "CO-SIM"})
    assert gateway.page("/results", employee, version_id=v1) == result
    state["authorization"] = {"anonymous": 401, "cross_employee_sources": 403, "cross_team_directory": 403,
                              "cross_team_dashboard": 403, "cross_team_export": 403, "admin_publication": 403}
    original = Decimal(result[0]["total_score"])
    for resource in ("employees", "assignments", "events", "results"):
        export(gateway, reviewer, resource, {"version_id": v1} if resource == "results" else None)
    print("PASS four CSV exports through gateway", flush=True)

    event_seed = rows(SEED / "events.csv")
    template = next(e for e in event_seed if e["employee_id"] == EMPLOYEE and e["source_type"] == "DOCUMENT"
                    and e["status"] == "APPROVED" and Decimal(e["points_snapshot"]) < 0
                    and "2025-02-26" <= e["issued_on"] <= "2025-03-25")
    state["csv"] = verify_csv_import(gateway, assistant, event_seed, template)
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
        assert board[key] == previous_board[key] + 1, (key, previous_board[key], board[key])
    assert set(board["indicator_times"]) == {"personnel", "event", "workflow"}, board["indicator_times"]
    assert all(datetime.fromisoformat(stamp.replace("Z", "+00:00")) >=
               datetime.fromisoformat(previous_board["indicator_times"][peer].replace("Z", "+00:00"))
               for peer, stamp in board["indicator_times"].items())
    state["dashboard_indicators"] = {"before": {field: previous_board[field] for field in
        ("pending_events", "pending_appeals", "assigned_employee_count", "indicator_times")},
        "after": {field: board[field] for field in ("pending_events", "pending_appeals", "assigned_employee_count", "indicator_times")}}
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
    recalc = await_calculations(gateway, reviewer, appeal["appeal_id"], {PERIOD})
    v2 = recalc["commands"][0]["version_id"]
    second = approve(gateway, reviewer, v2, leaders, clock)
    wait_for(lambda: gateway.api(appeal_path, employee), lambda a: a["status"] == "CLOSED", "appeal closure")
    old_publication = gateway.api("/publications/" + first["publication_id"], reviewer)
    assert old_publication["status"] == "SUPERSEDED"
    updated = gateway.page("/results", employee, version_id=v2)
    assert len(updated) == 1 and Decimal(updated[0]["total_score"]) == original - 1
    state["attendance_correction"] = {"appeal_id": appeal["appeal_id"], "revision_id": correction["revision_id"],
                                     "before_version": v1, "after_version": v2, "before": str(original),
                                     "after": updated[0]["total_score"], "publication_id": second["publication_id"]}

    latest, event_correction = verify_event_correction(gateway, state, reviewer, employee, assistant, leaders,
                                                        second, template, clock)
    state["event_correction"] = event_correction
    state["stale_publication"] = verify_stale_publication(gateway, reviewer, applicant, assistant, leaders, template, clock)
    another = gateway.login("sim_emp_0002")
    open_appeal = appeal_for(gateway, another, latest, "请求复核本人的已公示得分")
    immune, = gateway.page("/results", another, version_id=latest["version_id"])
    state["archive_blocker"] = {"appeal_id": open_appeal["appeal_id"], "prior_score": immune["total_score"]}
    audit = gateway.page("/audits", auditor, traceId=gateway.trace)
    assert {row["service"] for row in audit} == {"identity", "personnel", "event", "performance", "workflow"}
    targets = {("EVENT_CORRECTION", event_correction["new_revision_id"], "REVIEW"),
               ("REVIEW", latest["version_id"], "FINAL_REVIEW_APPROVE"),
               ("PUBLICATION", latest["publication_id"], "PUBLISH")}
    audited = [row for row in audit if (row["object_type"], row["object_id"], row["action"]) in targets]
    assert len(audited) == len(targets), audited
    for row in audited:
        assert row["actor_id"] and row["occurred_at"] and row["traceId"] == gateway.trace
        assert row["after_version"] == (row["before_version"] or 0) + 1
    state["audit"] = {"services": sorted({row["service"] for row in audit}), "correction_chain": audited}
    dedicated = Gateway(gateway.origin, gateway.password)
    traced, _ = calculate(dedicated, applicant, dict(ALL, period_id="2025-11", rule_set_version="CABIN-1.1"))
    trail = gateway.page("/audits", auditor, traceId=dedicated.trace)
    required = {"personnel": "PERSONNEL_SNAPSHOT", "event": "EVENT_SNAPSHOT"}
    for peer, source in required.items():
        assert any(row["service"] == peer and row["object_type"] == source for row in trail), (peer, trail)
    assert any(row["service"] == "performance" for row in trail), trail
    assert all(row["traceId"] == dedicated.trace for row in trail)
    state["calculation_trace"] = {"trace_id": dedicated.trace, "version_id": traced,
                                  "services": sorted({row["service"] for row in trail})}
    print("PASS attendance corrections and actor, time, revisions and shared trace for five services", flush=True)

    metrics = performance_probe(gateway, reviewer, assistant, latest["version_id"], event_seed, template)
    state["metrics"].update(metrics)
    print(f"PASS load probe p95={metrics['query_p95_seconds']:.3f}s import={metrics['import_commit_seconds']:.3f}s", flush=True)
    state.update(publication_id=latest["publication_id"], publication_end=latest["end_at"],
                 base_version=v1, corrected_version=latest["version_id"])
    return state


def finalize(gateway, state):
    reviewer = gateway.login("sim_acceptance_reviewer")
    employee = gateway.login("sim_emp_0002")
    leader = gateway.login("sim_team_leader_01_01")
    retry = state["publication_retry"]
    replay = gateway.api("/publications", reviewer, retry["request"], 201, key=retry["retry_key"])
    assert replay == retry["publication"], replay
    retry["replayed_after_workflow_restart"] = True
    verify_effective_bases(gateway, reviewer, state)

    path = "/publications/" + state["publication_id"]
    publication = gateway.api(path, reviewer)
    assert not publication["appeal_open"]
    gateway.api("/appeals", employee, {"publication_id": publication["publication_id"],
        "reason": "时钟已超出窗口", "expected_version": publication["version"]}, 409)
    blocker = state["archive_blocker"]
    payload = {"expected_version": publication["version"], "comment": "公示到期，检查未结申诉"}
    still_open = gateway.api(path + "/finalize", reviewer, payload, 409)
    assert still_open["code"] == "OPEN_APPEALS" and blocker["appeal_id"] in str(still_open["details"]), still_open
    appeal_path = "/appeals/" + blocker["appeal_id"]
    submitted = gateway.api(appeal_path, employee)
    investigated = gateway.api(appeal_path + "/investigate", leader, {"expected_version": submitted["version"],
        "comment": "已核对原始记录与快照"})
    reason = "计分和证据一致，维持原结果"
    rejected = gateway.api(appeal_path + "/decision", reviewer, {"expected_version": investigated["version"],
        "decision": "REJECT", "reason": reason})
    assert rejected["status"] == "REJECTED" and rejected["resolution"] == reason and not rejected["commands"]
    assert gateway.api(appeal_path, employee)["resolution"] == reason
    scored, = gateway.page("/results", employee, version_id=state["corrected_version"])
    assert scored["total_score"] == blocker["prior_score"]
    finalized = gateway.api(path + "/finalize", reviewer,
                            {"expected_version": publication["version"], "comment": "申诉已结清，公示到期"})
    assert finalized["status"] == "FINALIZED", finalized
    blocker.update(blocked=still_open["code"], decision=rejected["status"], reason=reason,
                   final_score=scored["total_score"], final_publication=finalized["status"])
    state["finalized"] = True
    print("PASS restart keeps idempotency, open appeal blocks archival, rejection preserves score, archive succeeds", flush=True)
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
    parser.add_argument("--phase", choices=("baseline", "verify", "outage", "recover", "finalize"), default="baseline")
    args = parser.parse_args()
    state = {} if args.phase == "baseline" else json.loads(args.state.read_text(encoding="utf-8"))
    gateway = Gateway(os.environ["CABIN_TEST_URL"], os.environ["CABIN_ACCEPTANCE_PASSWORD"], state.get("trace_id"))
    if args.phase == "baseline":
        result = verify_baseline(gateway)
    elif args.phase == "verify":
        result = verify(gateway, os.environ["CABIN_FIXED_CLOCK"], state)
    else:
        result = {"outage": verify_outage, "recover": verify_recovery, "finalize": finalize}[args.phase](gateway, state)
    args.state.parent.mkdir(parents=True, exist_ok=True)
    args.state.write_text(json.dumps(result, indent=2) + "\n", encoding="utf-8")


if __name__ == "__main__":
    main()
