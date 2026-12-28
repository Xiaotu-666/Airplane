"""Run the packaged performance, event and workflow services against an empty local test schema.

Set PERFORMANCE_REAL_PERSONNEL=true to run the personnel service on its own test schema.
Identity remains simulated. See services/performance/README.md.
"""
import base64
import csv
import hashlib
import io
import json
import math
import os
import platform
import re
import secrets
import socket
import subprocess
import threading
import time
import uuid
from contextlib import ExitStack
from concurrent.futures import ThreadPoolExecutor
from decimal import Decimal, ROUND_HALF_UP
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer
from pathlib import Path
from urllib.error import HTTPError, URLError
from urllib.parse import parse_qs, urlsplit
from urllib.request import ProxyHandler, Request, build_opener
from performance_container import tomcat_command

CABIN = Path(__file__).resolve().parents[1]
DATA = next(CABIN.parent.glob("*最终发放版")) / "02_数据包"
SEED = DATA / "01_业务数据"
TARGET = CABIN / "services/performance/target"
PEERS = Path(os.getenv("PERFORMANCE_PEER_ROOT", CABIN)).resolve()
REAL_PERSONNEL = os.getenv("PERFORMANCE_REAL_PERSONNEL") == "true"
EVENT_ROSTER_FIXTURE = os.getenv("PERFORMANCE_EVENT_ROSTER_FIXTURE") == "true"
HTTP = build_opener(ProxyHandler({}))
SERVICES = ("performance", "event", "workflow")
TOKENS = {s: secrets.token_urlsafe(32) for s in (*SERVICES, "identity", "personnel")}
PASSWORD = secrets.token_urlsafe(20)
TIMINGS = []
BASIC = None
URLS = {}


def records(path):
    with path.open(encoding="utf-8-sig", newline="") as stream:
        return list(csv.DictReader(stream))


def sql(query, service="performance"):
    """Read back persisted results independently of HTTP. Never write to an existing database."""
    if service not in ("performance", "personnel"):
        raise ValueError("Unexpected service schema")
    prefix = service.upper() + "_DB_"
    db = urlsplit(os.environ[prefix + "URL"].removeprefix("jdbc:"))
    if db.hostname not in ("localhost", "127.0.0.1") or not re.fullmatch(f"/{service}_[a-z0-9_]*test", db.path):
        raise ValueError(f"Use a fresh local {service}_*test database")
    args = [os.getenv("MYSQL_CLIENT", "mysql"), "--no-defaults", "-B", "-N", "--get-server-public-key",
            "-u", os.environ[prefix + "USER"], "-D", db.path[1:]]
    pipe = parse_qs(db.query).get("path")
    if pipe:
        args += ["--protocol=PIPE", "--socket=" + pipe[0].split("\\")[-1]]
    else:
        args += ["--protocol=TCP", "-h", db.hostname, "-P", str(db.port or 3306)]
    output = subprocess.check_output(args + ["-e", query], text=True,
                                     env=dict(os.environ, MYSQL_PWD=os.environ[prefix + "PASSWORD"]))
    return [line.split("\t") for line in output.splitlines()]


def call(path, body=None, *, service="performance", actor=None, peer=None, status=200, key=None, method=None):
    headers = {"X-Trace-Id": "test-" + uuid.uuid4().hex}
    if peer:
        headers.update({"X-Service-Name": peer, "Authorization": "Bearer " + TOKENS[peer]})
    elif actor:
        headers["Authorization"] = "Bearer " + actor
    elif service == "performance":
        headers["Authorization"] = BASIC
    data = None
    if body is not None:
        data = json.dumps(body).encode()
        headers.update({"Content-Type": "application/json", "Idempotency-Key": key or uuid.uuid4().hex})
    try:
        response = HTTP.open(Request(URLS[service] + path, data, headers, method=method), timeout=15)
    except HTTPError as error:
        response = error
    with response:
        payload = response.read()
        assert response.code == status, (service, path, response.code, payload[:700].decode(errors="replace"))
        if response.headers.get_content_type() == "text/csv":
            return list(csv.DictReader(io.StringIO(payload.decode("utf-8-sig"))))
        return json.loads(payload) if payload and status < 400 else None


def wait_for(check, timeout=60):
    end = time.monotonic() + timeout
    while time.monotonic() < end:
        result = check()
        if result:
            return result
        time.sleep(0.2)
    raise TimeoutError(check.__name__)


class Personnel(BaseHTTPRequestHandler):
    people = records(SEED / "employees.csv")
    users = {r["username"]: dict(r, active=True) for r in records(SEED / "users.csv")}
    attendance = {(r["period_id"], r["employee_id"]): {
        k: int(v) if k in ("duty_days", "absence_days", "flight_count", "flight_minutes") else v
        for k, v in r.items()} for r in records(SEED / "attendance.csv")}
    snapshots = {}
    versions = {}
    fault = None
    pages = 0

    def log_message(self, *args):
        pass

    def reply(self, value, code=200):
        payload = json.dumps(value, ensure_ascii=False).encode()
        self.send_response(code)
        self.send_header("Content-Type", "application/json")
        self.send_header("Content-Length", str(len(payload)))
        self.end_headers()
        self.wfile.write(payload)

    def body(self):
        if self.headers.get("Transfer-Encoding") == "chunked":
            data = bytearray()
            while size := int(self.rfile.readline(), 16):
                data.extend(self.rfile.read(size))
                self.rfile.read(2)
            return json.loads(data)
        return json.loads(self.rfile.read(int(self.headers["Content-Length"])))

    def do_GET(self):
        url = urlsplit(self.path)
        path = url.path.removeprefix("/internal/v1/")
        peer = self.headers.get("X-Service-Name")
        if peer not in SERVICES or self.headers.get("Authorization") != "Bearer " + TOKENS[peer]:
            return self.reply({}, 403)
        if path == "auth/introspect" and peer in ("event", "workflow"):
            return self.reply(self.users.get(self.body()["token"], {"active": False}))
        if path == "employee-references":
            if peer == "performance" and self.fault == "period-roster" and parse_qs(url.query).get("period_id") != ["2025-03"]:
                return self.reply({}, 422)
            return self.reply({"items": self.people})
        if peer != "performance" or not self.headers.get("X-Trace-Id"):
            return self.reply({}, 403)
        query = parse_qs(url.query)
        if path == "input-versions":
            if self.fault == "version-offline":
                return self.reply({}, 503)
            if self.fault == "wrong-period":
                return self.reply({"period_id": "1900-01", "source_version": "unrelated"})
            period = query["period_id"][0]
            version = "v2" if self.fault == "changed" else self.versions.get(period, "v1")
            return self.reply({"period_id": period, "source_version": version})
        if path == "personnel-snapshots":
            if self.fault == "missing-response":
                return self.reply(dict(code="MISSING_ATTENDANCE", details=["RESTRICTED_EMPLOYEE"]), 422)
            if self.fault == "offline":
                return self.reply({}, 503)
            request = self.body()
            task, period = request["task_id"], request["period_id"]
            assert self.headers["Idempotency-Key"] == task + "-personnel"
            auth = call(f"/internal/v1/calculation-tasks/{task}/authorization", peer="personnel")
            rows = [dict(p, attendance=self.attendance[period, p["employee_id"]]) for p in self.people
                    if request["scope_type"] == "ALL" or request["scope_id"] == p["base_id"]]
            assert auth == dict(authorized=True, operator_id=request["operator_id"], period_id=period,
                                base_ids=sorted({p["base_id"] for p in rows})), auth
            if self.fault == "missing":
                rows[0]["attendance"] = None
            sid = "personnel-" + task
            self.snapshots[sid] = rows
            data = json.dumps(rows, ensure_ascii=False, sort_keys=True, separators=(",", ":")).encode()
            digest = "0" * 64 if self.fault == "hash" else hashlib.sha256(data).hexdigest()
            return self.reply(dict(snapshot_id=sid, count=len(rows),
                                   source_version=self.versions.get(period, "v1"), hash=digest), 201)
        if path.startswith("personnel-snapshots/"):
            rows = self.snapshots[path.split("/")[-1]]
            page, size = int(query["page"][0]), int(query["page_size"][0])
            Personnel.pages += 1
            return self.reply(dict(items=rows[(page - 1) * size:page * size], page=page, page_size=size,
                                   total=len(rows) + int(self.fault == "total")))
        self.reply({}, 404)

    do_POST = do_GET


def start(service, stack, port, scope="ALL:CO-SIM", operator="tester"):
    global BASIC
    if service == "performance":
        BASIC = "Basic " + base64.b64encode((operator + ":" + PASSWORD).encode()).decode()
    root = CABIN if service == "performance" else PEERS
    jar = root / f"services/{service}/target/{service}-0.1.0-SNAPSHOT.jar"
    if service == "personnel":
        root = Path(os.getenv("PERFORMANCE_PERSONNEL_ROOT", CABIN)).resolve()
        jar = root / "services/personnel/target/personnel-service.jar"
    if service != "performance" and not jar.is_file():
        raise FileNotFoundError(jar)
    env = dict(os.environ, CABIN_BIND="127.0.0.1",
               PERFORMANCE_REMOTE_SOURCES="true", PERFORMANCE_OPERATOR=operator, PERFORMANCE_OPERATOR_PASSWORD=PASSWORD,
               PERFORMANCE_OPERATOR_SCOPE=scope, CABIN_FIXED_CLOCK="2025-12-30T12:00:00+08:00", APPEALS_POLL_MS="500")
    env.update({s.upper() + "_URL": url for s, url in URLS.items()})
    # The personnel contract on dadd7d7 authorizes performance, but not event, for employee references.
    # Keep the direct test available. Opt in to using only the event service's CSV roster for this pairing.
    if REAL_PERSONNEL and EVENT_ROSTER_FIXTURE and service == "event":
        env["PERSONNEL_URL"] = URLS["identity"]
        print("FIXTURE event -> employee-references uses the test roster", flush=True)
    env.update({"CABIN_TOKEN_" + s.upper(): value for s, value in TOKENS.items()})
    for name in list(env):
        if (name.startswith("MYSQL_")
                or (service != "performance" and name.startswith(("PERFORMANCE_DB_", "PERFORMANCE_MIGRATION_", "PERFORMANCE_OPERATOR")))
                or (service != "personnel" and name.startswith(("PERSONNEL_DB_", "PERSONNEL_MIGRATION_")))):
            del env[name]
    if service == "personnel":
        env.update(SERVER_ADDRESS="127.0.0.1", SERVER_PORT=str(port))
    elif service != "performance":
        env.update({service.upper() + "_" + k: v for k, v in dict(
            PORT=str(port), SEED_DIR=str(SEED), DB_USER="sa", DB_PASSWORD="",
            DB_URL=f"jdbc:h2:mem:{service};MODE=MySQL;DATABASE_TO_LOWER=TRUE;DB_CLOSE_DELAY=-1").items()})
    java = str(Path(env["JAVA_HOME"]) / "bin/java") if "JAVA_HOME" in env else "java"
    command = tomcat_command(java, TARGET, port, stack, env) if service == "performance" else [java, "-jar", str(jar)]
    log = TARGET / f"integration-{service}.log"
    with log.open("wb") as out:
        process = subprocess.Popen(command, env=env, cwd=root, stdout=out,
                                   stderr=subprocess.STDOUT, creationflags=getattr(subprocess, "CREATE_NO_WINDOW", 0))

    def stop():
        if process.poll() is None:
            process.terminate()
            process.wait(timeout=15)
    stack.callback(stop)

    def ready():
        if process.poll() is not None:
            raise RuntimeError(f"{service} exited, see {log}")
        try:
            if service == "performance":
                context = call("/api/v1/performance/context")
                assert context["scope_id"] == scope.split(":")[1] and context["operator"] == operator
            else:
                call("/actuator/health/readiness", service=service)
            return True
        # Tomcat may open the connector before the WAR has finished initializing.
        except (URLError, TimeoutError, AssertionError):
            return False
    wait_for(ready, 90)
    print("READY", service, flush=True)
    return stop


def calculate(body, failure=None):
    kind = "monthly" if "period_id" in body else "aggregate"
    path = "/api/v1/calculations/" + kind
    key = uuid.uuid4().hex
    started = time.perf_counter()
    task = call(path, body, key=key, status=202)
    assert call(path, body, key=key, status=202)["task_id"] == task["task_id"]

    def finished():
        result = call(task["status_url"])
        return result if result["status"] in ("SUCCEEDED", "FAILED") else None
    result = wait_for(finished)
    assert result["failure_code"] == failure, result
    if failure:
        assert result["status"] == "FAILED" and not result["version_id"], result
        assert "RESTRICTED_EMPLOYEE" not in str(result)
    else:
        assert result["status"] == "SUCCEEDED" and result["version_id"], result
        if body["scope_type"] == "ALL" and kind == "monthly":
            call("/api/v1/results?version_id=" + result["version_id"] + "&page_size=1")
            TIMINGS.append(dict(period_id=body["period_id"], trace_id=result["trace_id"], version_id=result["version_id"],
                                ms=round((time.perf_counter() - started)*1000, 2)))
    return result["version_id"]


def measure_queries(version):
    workers = 50
    barrier = threading.Barrier(workers, timeout=30)

    def measure(index):
        page = index % 12 + 1
        path = f"/api/v1/results?version_id={version}&page={page}&page_size=20"
        barrier.wait()
        start = time.perf_counter()
        error = None
        try:
            result = call(path)
            assert len(result["items"]) == 20 and result["page"] == page and result["version_id"] == version
        except Exception as exc:
            error = type(exc).__name__
        return dict(page=page, ms=round((time.perf_counter()-start)*1000, 2), error=error)

    with ThreadPoolExecutor(max_workers=workers) as pool:
        samples = list(pool.map(measure, range(workers * 3)))
    elapsed = sorted(s["ms"] for s in samples)
    report = dict(system=platform.system(), cpu=platform.processor(), logical_processors=os.cpu_count(),
                  mysql=sql("SELECT @@version")[0][0], version_id=version, concurrency=workers, page_size=20,
                  p95_ms=elapsed[math.ceil(0.95*len(samples))-1], errors=sum(bool(s["error"]) for s in samples),
                  monthly_max_ms=max(m["ms"] for m in TIMINGS), monthly=TIMINGS, queries=samples)
    (TARGET / "performance-timings.json").write_text(json.dumps(report, indent=2), encoding="utf-8")
    print(f"Measured {len(samples)} queries, {workers} concurrent, p95={report['p95_ms']} ms, "
          f"errors={report['errors']}, slowest complete month={report['monthly_max_ms']} ms", flush=True)
    assert not report["errors"]


ALL = dict(scope_type="ALL", scope_id="CO-SIM")
MARCH = dict(ALL, period_id="2025-03", rule_set_version="CABIN-1.1")
TEAM = dict(MARCH, scope_type="TEAM", scope_id="TEAM-01-01")


def baseline():
    months = {p["period_id"]: calculate(dict(ALL, period_id=p["period_id"], rule_set_version=p["rule_set_version"]))
              for p in records(SEED / "periods.csv")}
    if REAL_PERSONNEL:
        manifests = sql("SELECT personnel_snapshot_id,personnel_version,personnel_hash,personnel_count FROM input_manifest ORDER BY 1")
        snapshots = sql("SELECT snapshot_id,source_version,content_hash,item_count FROM source_snapshot ORDER BY 1", "personnel")
        assert len(snapshots) == 12 and manifests == snapshots and Personnel.pages == 0
        assert sql("SELECT COUNT(*) FROM snapshot_item WHERE attendance_revision_id IS NOT NULL", "personnel") == [["2880"]]
        call(f"/internal/v1/personnel-snapshots/{snapshots[0][0]}?page=1&page_size=100",
             service="personnel", peer="performance", status=403)
        print("PASS real personnel: 12 matching manifests, 2880 attendance revisions and expired lease denial", flush=True)
    else:
        assert Personnel.pages == 36
        print("PASS 12 months, 36 personnel pages, callback authorization", flush=True)
    ids = list(months.values())
    for cycle, selected in (("H1", ids[:6]), ("H2", ids[6:]), ("Y", ids)):
        months["2025-" + cycle] = calculate(dict(ALL, cycle_id="2025-" + cycle, monthly_version_ids=selected))
    for kind, period in (("monthly", "period_id"), ("aggregate", "cycle_id")):
        rows = records(DATA / "02_核对基准" / f"{kind}_expected.csv")
        fields = [k for k in rows[0] if k not in ("result_id", "version", period, "employee_id")]
        expected = {(r[period], r["employee_id"]): [r[k] for k in fields] for r in rows}
        actual = sql(f"""SELECT v.period_key,d.employee_id,{','.join('d.' + k for k in fields)}
            FROM result_detail d JOIN result_version v USING(version_id)
            WHERE v.scope_type='ALL' AND v.business_version=1 AND d.work_months IS {'NOT' if kind=='aggregate' else ''} NULL""")
        assert len(actual) == len(expected)
        for p, employee, *values in actual:
            assert values == expected[p, employee], (p, employee, values, expected[p, employee])
        print("PASS", kind, len(actual), "rows matched", flush=True)
    return months


def report_checks(versions):
    march = versions["2025-03"]
    params = "?version_id=" + march
    assert len(call("/api/v1/result-versions")) == 15
    assert call("/api/v1/calculations?page_size=2")["total"] == 15
    call("/api/v1/results" + params + "&page_size=101", status=422)
    call("/api/v1/results/aggregate" + params, status=422)
    rows = []
    for page in range(1, 4):
        part = call("/api/v1/results" + params + f"&page={page}&page_size=100")
        assert part["total"] == 240 and part["version_id"] == march
        rows += part["items"]
    assert len({r["result_id"] for r in rows}) == 240
    selected = [r for r in rows if r["team_id"] == "TEAM-01-01"]
    assert len(selected) == 20 and selected == call("/api/v1/results" + params + "&team_id=TEAM-01-01")["items"]
    dashboard = call("/api/v1/dashboard" + params + "&team_id=TEAM-01-01")
    scores = [Decimal(r["total_score"]) for r in selected if r["grade"]]
    assert dashboard["participant_count"] == sum(dashboard["grade_counts"].values()) == len(scores)
    assert Decimal(dashboard["average_score"]) == (sum(scores)/len(scores)).quantize(Decimal("0.01"), ROUND_HALF_UP)
    assert len(dashboard["trend"]) == 3 and dashboard["trend"][-1]["version_id"] == march
    assert sum(c["count"] for c in dashboard["categories"]) == sum(r["approved_event_count"] for r in selected if r["grade"])
    member = next(r for r in selected if r["employee_id"] == "SIM-E0001")
    source = f"/api/v1/results/{member['result_id']}/sources"
    evidence = call(source + params)
    assert evidence["result"] == member and evidence["rule_set_version"] == "CABIN-1.1"
    assert evidence["items"][0]["source_type"] == "ATTENDANCE"
    assert all(item["rule_id"] and item["scoring_date"] and item["source_revision"] for item in evidence["items"][1:])
    assert sum(Decimal(item["points"]) for item in evidence["items"]) == Decimal(member["raw_score"])
    call(source + "?version_id=" + versions["2025-04"], status=404)
    annual = versions["2025-Y"]
    year = call("/api/v1/results/aggregate?version_id=" + annual + "&employee_id=SIM-E0001")["items"][0]
    detail = call(f"/api/v1/results/{year['result_id']}/sources")
    assert len(detail["months"]) == 12 and detail["months"][2]["result_id"] == member["result_id"]
    assert len(call("/api/v1/dashboard?version_id=" + annual)["trend"]) == 12
    filters = dict(version_id=march, team_id="TEAM-01-01")
    export = dict(filters=filters, format="CSV")
    call("/api/v1/exports/results", export, key="report", status=409)
    path = f"/internal/v1/result-versions/{march}/publication"
    notice = dict(publication_id="PUB-03", status="FINALIZED", version=2)
    call(path, notice, method="PUT", status=403)
    for _ in range(2):
        call(path, notice, method="PUT", peer="workflow", status=204)
    call(path, dict(notice, version=1), method="PUT", peer="workflow", status=409)
    saved = call("/api/v1/exports/results", export, key="report", status=202)
    assert saved == call(saved["status_url"]) == call("/api/v1/exports/results", export, key="report", status=202)
    call("/api/v1/exports/results", dict(export, filters=dict(filters, grade="A")), key="report", status=409)
    downloaded = call(saved["download_url"])
    assert all(r["publication_id"] == "PUB-03" and r["publication_status"] == "FINALIZED" for r in downloaded)
    assert [(r["employee_id"], r["rank_no"]) for r in downloaded] == [(r["employee_id"], str(r["rank_no"])) for r in selected]
    print("PASS 240 distinct rows, group ranks, dashboard, event evidence, 12 month drilldown and CSV", flush=True)
    if os.getenv("PERFORMANCE_MEASURE") == "true":
        measure_queries(march)
    # Simulate the peer notifications separately from the real event and appeal APIs.
    endpoint = f"/internal/v1/result-versions/{march}/indicators"
    reading = dict(scope_type="TEAM", scope_id="TEAM-01-01", observed_at="2025-04-01T01:00:00Z")
    call(endpoint, dict(reading, count=5), method="PUT", status=403)
    for service, count in (("event", 5), ("workflow", 0), ("personnel", 2)):
        call(endpoint, dict(reading, count=count), method="PUT", peer=service, status=204)
    call(endpoint, dict(reading, count=99, observed_at="2025-03-31T01:00:00Z"), method="PUT", peer="event", status=204)
    board = "/api/v1/dashboard" + params
    team_data = call(board + "&team_id=TEAM-01-01")
    assert [team_data[k] for k in ("pending_events","pending_appeals","assigned_employee_count")] == [5,0,2]
    assert call(board)["pending_events"] is None
    assert call(board + "&team_id=TEAM-01-01&grade=A")["pending_events"] is None
    print("PASS per-provider counters, out-of-order notifications, explicit zero and missing data", flush=True)
    return saved["download_url"], next(r["result_id"] for r in rows if r["employee_id"] == "SIM-E0021")


def exercise(versions, stack, ports, stop):
    download, other = report_checks(versions)
    for fault, code in (("offline", "DEPENDENCY_UNAVAILABLE"), ("hash", "INVALID_SNAPSHOT"),
                        ("total", "INVALID_SNAPSHOT"), ("missing", "MISSING_ATTENDANCE"),
                        ("missing-response", "MISSING_ATTENDANCE"), ("changed", "SOURCE_STALE")):
        Personnel.fault = fault
        calculate(MARCH, code)
    Personnel.fault = None
    calculate(dict(TEAM, scope_id="UNKNOWN"), "INVALID_SCOPE")
    assert sql("SELECT COUNT(*) FROM result_version") == [["15"]]
    print("PASS dependency failure, hash, page count, missing attendance, changed source, invalid TEAM", flush=True)
    original = versions["2025-12"]
    check = f"/internal/v1/result-versions/{original}/verify"
    call(check, {}, peer="workflow")
    call(check, {}, peer="event", status=403)
    call(check, {}, status=403)
    corrections(versions)
    company_months, company_half = changed_inputs()
    assert aggregate_inputs("ALL", "CO-SIM") == company_months
    multiple_bases()
    months = [calculate(dict(MARCH, period_id=f"2025-{i:02d}", scope_type="BASE", scope_id="BASE-01"))
              for i in range(1, 7)]
    original_task = call("/api/v1/result-versions/" + months[0])["task_id"]
    assert aggregate_inputs("BASE", "BASE-01") == months
    assert not aggregate_inputs("TEAM", "TEAM-01-01")
    stop()
    stop_team = start("performance", stack, ports["performance"], scope="TEAM:TEAM-01-01")
    march = versions["2025-03"]
    assert call("/api/v1/results?period_id=2025-03")["total"] == 20
    assert call("/api/v1/dashboard?version_id=" + march)["scope"]["team_id"] == "TEAM-01-01"
    assert call("/api/v1/dashboard?version_id=" + march)["pending_events"] == 5
    for path in ("/api/v1/results", "/api/v1/dashboard"):
        call(path + "?version_id=" + march + "&team_id=TEAM-01-02", status=403)
    call(f"/api/v1/results/{other}/sources", status=403)
    call("/api/v1/exports/results", dict(format="CSV", filters=dict(version_id=march, team_id="TEAM-01-02")), status=403)
    call(f"/api/v1/result-versions/{original}/employees/SIM-E0021", status=404)
    call(f"/api/v1/result-versions/{original}", status=404)
    call("/api/v1/calculations/monthly", MARCH, status=403)
    call("/api/v1/calculations/monthly", dict(TEAM, scope_id="TEAM-01-02"), status=403)
    Personnel.fault = "period-roster"
    team = calculate(TEAM)
    Personnel.fault = None
    assert aggregate_inputs("TEAM", "TEAM-01-01") == [team]
    aggregate_inputs("BASE", "BASE-01", status=403)
    aggregate_inputs("TEAM", "TEAM-01-02", status=403)
    meta = call(f"/api/v1/result-versions/{team}")
    assert (meta["scope_type"], meta["scope_id"]) == ("BASE", "BASE-01")
    assert sql(f"SELECT COUNT(*) FROM result_detail WHERE version_id='{team}'") == [["60"]]
    prefix = f"/api/v1/result-versions/{team}/employees/"
    member = call(prefix + "SIM-E0001")
    call(prefix + "SIM-E0021", status=404)
    expected = next(r for r in records(DATA / "02_核对基准/monthly_expected.csv")
                    if r["period_id"] == "2025-03" and r["employee_id"] == "SIM-E0001")
    for key in ("group_size", "rank_no", "total_score", "grade"):
        assert str(member[key]) == expected[key], member
    auth = call("/internal/v1/calculation-tasks/" + meta["task_id"] + "/authorization", peer="event")
    assert not auth["authorized"]
    print("PASS TEAM access, BASE size 60, full-base rank and expired task authorization", flush=True)
    stop_team()
    stop_self = start("performance", stack, ports["performance"], scope="SELF:SIM-E0001")
    assert [v["version_id"] for v in call("/api/v1/result-versions")] == [march]
    assert call("/api/v1/dashboard?version_id=" + march)["participant_count"] == 1
    assert call("/api/v1/dashboard?version_id=" + march)["pending_events"] is None
    own = call("/api/v1/results?version_id=" + march)
    assert own["total"] == 1 and own["items"][0]["employee_id"] == "SIM-E0001"
    assert own["scope"] == call("/api/v1/dashboard?version_id=" + march)["scope"]
    assert own["scope"]["employee_id"] == "SIM-E0001"
    call(f"/api/v1/results/{other}/sources", status=403)
    call("/api/v1/results?version_id=" + march + "&employee_id=SIM-E0002", status=403)
    call("/api/v1/calculations/monthly", MARCH, status=403)
    aggregate_inputs("BASE", "BASE-01", status=403)
    call("/api/v1/calculations/aggregate", dict(ALL, cycle_id="2025-H1", monthly_version_ids=months), status=403)
    assert len(call(download)) == 1
    print("PASS publication sync, SELF-only results, denied cross-team sources and download reauthorization", flush=True)
    stop_self()
    handoff(stack, ports["performance"], months, original_task)
    company_handoff(stack, ports["performance"], company_months, company_half)
    dashboard_scopes()


def dashboard_scopes():
    """The originating team stays in version metadata when publication changes the visible roster."""
    team, other = "TEAM-01-01", "TEAM-01-02"
    july = calculate(dict(TEAM, period_id="2025-07", scope_id=other))
    call(f"/internal/v1/result-versions/{july}/publication",
         dict(publication_id="PUB-JULY-TEAM", status="FINALIZED", version=1), method="PUT", peer="workflow", status=204)
    august = calculate(dict(TEAM, period_id="2025-08"))
    for kind, scope, count in (("BASE", "BASE-01", 8), ("TEAM", team, 3), ("TEAM", other, 5)):
        call(f"/internal/v1/result-versions/{august}/indicators",
             dict(scope_type=kind, scope_id=scope, count=count, observed_at="2025-09-01T01:00:00Z"),
             method="PUT", peer="event", status=204)
    pinned = "?version_id=" + august

    def check(extra, effective_team, headcount, pending):
        board = call("/api/v1/dashboard" + pinned + extra)
        page = call("/api/v1/results" + pinned + extra + "&page_size=100")
        scope = board["scope"]
        assert scope == page["scope"] and scope["version"]["requested_team_id"] == team
        assert scope["base_id"] == "BASE-01" and scope["team_id"] == effective_team
        rows = page["items"]
        assert page["total"] == len(rows) == headcount
        assert board["pending_events"] == pending
        if effective_team:
            assert all(r["team_id"] == effective_team for r in rows)
        scores = [Decimal(r["total_score"]) for r in rows if r["total_score"] is not None]
        assert len(scores) == board["participant_count"] == sum(board["grade_counts"].values())
        assert len(scores) == sum(g["participant_count"] for g in board["groups"])
        assert headcount - len(scores) == board["excluded_count"]
        assert Decimal(board["average_score"]) == (sum(scores)/len(scores)).quantize(Decimal("0.01"), ROUND_HALF_UP)
        assert [t["version_id"] for t in board["trend"][-2:]] == [july, august]
        assert board["trend"][-1]["average_score"] == board["average_score"]
        assert board["trend"][-1]["participant_count"] == len(scores)
        return rows

    preview = check("", team, 20, 3)
    call("/api/v1/dashboard" + pinned + "&team_id=" + other, status=403)
    call(f"/internal/v1/result-versions/{august}/publication",
         dict(publication_id="PUB-AUGUST-TEAM", status="PUBLICIZED", version=1), method="PUT", peer="workflow", status=204)
    full = check("", None, 60, 8)
    assert check("&team_id=" + team, team, 20, 3) == preview
    assert check("&team_id=" + other, other, 20, 5) == [r for r in full if r["team_id"] == other]
    print("PASS TEAM preview 20, published BASE 60, second TEAM 20, unchanged ranks, trend and indicators", flush=True)


def aggregate_inputs(kind, scope, status=200):
    path = f"/api/v1/calculations/aggregate-inputs?cycle_id=2025-H1&scope_type={kind}&scope_id={scope}"
    return [v["version_id"] for v in call(path, status=status) or []]


def handoff(stack, port, months, original_task):
    """Switch configured accounts while retaining the same database and monthly calculations."""
    def publish(month):
        version = months[month - 1]
        notice = dict(publication_id=f"PUB-BASE01-{month}", status="FINALIZED" if month % 2 else "PUBLICIZED", version=1)
        call(f"/internal/v1/result-versions/{version}/publication", notice, method="PUT", peer="workflow", status=204)

    stop_base = start("performance", stack, port, scope="BASE:BASE-01", operator="successor")
    assert not aggregate_inputs("BASE", "BASE-01")
    aggregate_inputs("BASE", "BASE-02", status=403)
    aggregate_inputs("ALL", "CO-SIM", status=403)
    request = dict(cycle_id="2025-H1", scope_type="BASE", scope_id="BASE-01", monthly_version_ids=months)
    call("/api/v1/calculations/aggregate", dict(request, scope_id="BASE-02"), status=403)
    for month in range(2, 7):
        publish(month)
    assert aggregate_inputs("BASE", "BASE-01") == months[1:]
    calculate(request, "INVALID_MONTHLY_VERSION")
    publish(1)
    assert aggregate_inputs("BASE", "BASE-01") == months
    call("/api/v1/calculations/" + original_task, status=404)
    call("/api/v1/result-versions/" + months[0], status=404)
    result = calculate(request)
    assert call("/api/v1/results/aggregate?version_id=" + result)["total"] == 60
    assert sql(f"""SELECT monthly_version_id FROM aggregate_dependency
                   WHERE aggregate_version_id='{result}' ORDER BY period_id""") == [[v] for v in months]
    print("PASS cross-operator BASE handoff, mixed published states, pinned inputs, private and scope denials", flush=True)
    stop_base()

    stop_team = start("performance", stack, port, scope="TEAM:TEAM-01-01", operator="successor")
    assert aggregate_inputs("TEAM", "TEAM-01-01") == months
    call("/api/v1/calculations/aggregate", request, status=403)
    team_result = calculate(dict(request, scope_type="TEAM", scope_id="TEAM-01-01"))
    assert sql(f"SELECT COUNT(*) FROM result_detail WHERE version_id='{team_result}'") == [["60"]]
    visible = call("/api/v1/results/aggregate?version_id=" + team_result)
    assert visible["total"] == 20 and all(r["team_id"] == "TEAM-01-01" for r in visible["items"])
    board = call("/api/v1/dashboard?version_id=" + team_result)
    assert visible["scope"] == board["scope"] and board["scope"]["team_id"] == "TEAM-01-01"
    assert len(board["trend"]) == 6 and all(t["participant_count"] <= 20 for t in board["trend"])
    print("PASS TEAM handoff, full-base calculation and team-only result rows", flush=True)
    stop_team()


def company_handoff(stack, port, months, previous_half):
    start("performance", stack, port, operator="successor")
    # March is already finalized. June is a real workflow correction and must remain private until publication.
    assert aggregate_inputs("ALL", "CO-SIM") == [months[2]]
    request = dict(ALL, cycle_id="2025-H1", monthly_version_ids=months)
    for month in (1, 2, 4, 5, 6):
        if month == 6:
            assert aggregate_inputs("ALL", "CO-SIM") == months[:5]
            calculate(request, "INVALID_MONTHLY_VERSION")
        call(f"/internal/v1/result-versions/{months[month - 1]}/publication",
             dict(publication_id=f"PUB-ALL-{month}", status="PUBLICIZED", version=1),
             method="PUT", peer="workflow", status=204)
    assert aggregate_inputs("ALL", "CO-SIM") == months
    current = calculate(request)

    def scores(version):
        return sql(f"""SELECT employee_id,base_id,team_id,qualification,group_code,work_months,raw_sum,bonus,
                              total_score,flight_minutes,rank_no,group_size,grade
                       FROM result_detail WHERE version_id='{version}' ORDER BY employee_id""")
    rows = scores(current)
    assert len(rows) == 240 and rows == scores(previous_half)
    member = call(f"/api/v1/results/aggregate?version_id={current}&employee_id=SIM-E0001")["items"][0]
    evidence = call(f"/api/v1/results/{member['result_id']}/sources")
    assert [v["version_id"] for v in evidence["months"]] == months
    print("PASS ALL handoff, corrected month private until published, 240 identical H1 rows and six sources", flush=True)


def multiple_bases():
    period = "2025-08"
    published = []
    for base in ("BASE-02", "BASE-03"):
        v = calculate(dict(MARCH, period_id=period, scope_type="BASE", scope_id=base))
        call(f"/internal/v1/result-versions/{v}/publication",
             dict(publication_id="PUB-MULTI-" + base, status="PUBLICIZED", version=1),
             method="PUT", peer="workflow", status=204)
        published.append(v)
    first, second = published
    member = next(p for p in Personnel.people if p["base_id"] == "BASE-02")
    employee, team = member["employee_id"], member["team_id"]
    query = f"?period_id={period}&employee_id={employee}"
    result = call("/api/v1/results" + query)
    assert result["version_id"] == first and result["total"] == 1
    assert result["items"][0]["employee_id"] == employee
    assert call("/api/v1/dashboard" + query)["version_id"] == first
    assert call("/api/v1/results" + query + "&version_id=" + second)["total"] == 0
    assert call("/api/v1/results" + query + "&base_id=BASE-03")["version_id"] is None
    call("/api/v1/results?period_id=" + period, status=422)
    call("/api/v1/dashboard?period_id=" + period, status=422)
    by_team = call(f"/api/v1/results?period_id={period}&team_id={team}")
    assert by_team["version_id"] == first and by_team["total"] == 20
    assert result["items"][0] in by_team["items"]
    export = call("/api/v1/exports/results", dict(format="CSV", filters=dict(period_id=period, team_id=team)), status=202)
    assert export["version_id"] == first
    rows = call(export["download_url"])
    assert len(rows) == 20 and all(r["team_id"] == team and r["version_id"] == first for r in rows)
    print("PASS multiple bases, employee and team auto-selection, pinned version, dashboard and CSV", flush=True)


def changed_inputs():
    """Check changes both before a monthly recalculation and on a normal successful replacement."""
    def state(version):
        return call(f"/api/v1/result-versions/{version}")["calc_status"]

    def revise(period):
        key = (period, "SIM-E0001")
        old = Personnel.attendance[key]
        Personnel.attendance[key] = dict(old, flight_minutes=old["flight_minutes"] + 1)
        Personnel.versions[period] = "v2"

    current = dict(sql("SELECT period_key,version_id FROM result_version WHERE calc_status='CALCULATED'"))
    months = [current[f"2025-{n:02d}"] for n in range(1, 7)]
    request = dict(ALL, cycle_id="2025-H1", monthly_version_ids=months)
    for fault, error in (("version-offline", "DEPENDENCY_UNAVAILABLE"), ("wrong-period", "INVALID_SNAPSHOT")):
        Personnel.fault = fault
        try:
            calculate(request, error)
        finally:
            Personnel.fault = None
        assert state(months[0]) == state(current["2025-H1"]) == "CALCULATED"

    revise("2025-01")
    calculate(request, "SOURCE_STALE")
    assert state(months[0]) == state(current["2025-H1"]) == state(current["2025-Y"]) == "STALE"
    months[0] = calculate(dict(MARCH, period_id="2025-01"))
    half = calculate(request)
    revise("2025-02")
    february = calculate(dict(MARCH, period_id="2025-02"))
    assert state(months[1]) == state(half) == "STALE"
    assert state(months[0]) == state(current["2025-H2"]) == "CALCULATED"
    calculate(request, "SOURCE_STALE")
    months[1] = february
    updated = calculate(request)
    call(f"/internal/v1/result-versions/{updated}/verify", {}, peer="workflow")
    assert call("/api/v1/results/aggregate?version_id=" + half)["total"] == 240
    print("PASS source outage, changed inputs before and after monthly rerun, H1/Y expiry, H2 unchanged", flush=True)
    return months, updated


def corrections(versions):
    employee = "sim_emp_0001"
    assistant = "sim_team_assistant_01_01"
    reviewer = "sim_dept_reviewer"
    event_path = "/api/v1/events/EV-006610"
    original = versions["2025-12"]
    appeal = call("/api/v1/appeals", dict(publication_id="PUB-12", reason="核对归期", expected_version=1),
                  actor=employee, service="workflow", status=201)
    aid = appeal["appeal_id"]
    path = "/api/v1/appeals/" + aid
    investigation = call(path + "/investigate", dict(expected_version=appeal["version"], comment="已核对"),
                         actor="sim_team_leader_01_01", service="workflow")
    accepted = call(path + "/decision", dict(expected_version=investigation["version"], decision="ACCEPT",
                                            reason="更正事件归期"), actor=reviewer, service="workflow")
    assert accepted["status"] == "CORRECTION_PENDING"
    event = call(event_path, actor=assistant, service="event")
    replacement = dict(employee_id="SIM-E0001", rule_id="RULE-02", rule_version="1.0", source_type="NOTICE",
                       occurred_on="2025-06-23", received_on="2025-06-25", flight_no="SIM2345",
                       source_no="SIM-SRC-EV-006610", description="模拟服务表扬")
    revision = call(event_path + "/corrections", dict(expected_version=event["version"], appeal_id=aid,
                    reason="更正归期及规则", replacement=replacement), actor=assistant, service="event", status=201)
    rid = revision["revision_id"]
    rev_path = event_path + "/corrections/" + rid
    submitted = call(rev_path + "/submit", dict(expected_version=revision["version"]), actor=assistant, service="event")
    call(rev_path + "/review", dict(expected_version=submitted["version"], decision="APPROVE", comment="已核实"),
         actor=reviewer, service="event")

    def corrected():
        state = call(path, actor=employee, service="workflow")
        commands = state.get("commands", [])
        assert all(c["attempt"] < 3 for c in commands), state
        return commands if len(commands) == 2 and all(c["state"] == "CALCULATED" for c in commands) else None

    commands = wait_for(corrected)
    assert {c["period_id"] for c in commands} == {"2025-06", "2025-12"}
    for command in commands:
        month = command["period_id"]
        updated = command["version_id"]
        body = dict(ALL, appeal_id=aid, revision_id=rid, period_id=month,
                    rule_set_version="CABIN-1.1", original_version_id=original)
        key = f"{command['command_id']}-{command['attempt']}"
        endpoint = "/internal/v1/correction-calculations"
        task = call(endpoint, body, peer="workflow", status=202, key=key)
        assert task["task_id"] == command["task_id"] and task["version_id"] == updated
        call(endpoint, dict(body, appeal_id="CONFLICT"), peer="workflow", status=409, key=key)
        call(f"/internal/v1/result-versions/{updated}/verify", {}, peer="workflow")
        old = call(f"/api/v1/result-versions/{versions[month]}/employees/SIM-E0001")
        new = call(f"/internal/v1/result-versions/{updated}/employees/SIM-E0001", peer="workflow")
        assert float(new["total_score"]) - float(old["total_score"]) == (2 if month == "2025-06" else -1)
        revised = call("/api/v1/results?version_id=" + updated + "&employee_id=SIM-E0001")["items"][0]
        proof = call(f"/api/v1/results/{revised['result_id']}/sources")
        assert any(i["source_revision"] == rid and i["appeal_id"] == aid for i in proof["items"]) == (month == "2025-06")
        assert sql(f"SELECT COUNT(*) FROM result_detail WHERE version_id='{updated}'") == [["240"]]
    print("PASS appeal, approved correction, June +2 / December -1, idempotency and conflict", flush=True)

    wait_for(lambda: sql("SELECT COUNT(*) FROM calc_task WHERE status IN ('PENDING','RUNNING')") == [["0"]])
    failed = sql("SELECT period_key,failure_code FROM calc_task WHERE operation='AGGREGATE' AND status='FAILED'")
    assert not failed, failed
    for period in ("2025-06", "2025-12", "2025-H1", "2025-H2", "2025-Y"):
        old = versions[period]
        assert call(f"/api/v1/result-versions/{old}")["calc_status"] == "STALE"
        call(f"/internal/v1/result-versions/{old}/verify", {}, peer="workflow", status=409)
        current = sql(f"SELECT version_id FROM result_version WHERE period_key='{period}' AND calc_status='CALCULATED'")
        assert len(current) == 1, (period, current)
        if period.endswith(("H1", "H2", "Y")):
            new = current[0][0]
            assert sql(f"SELECT COUNT(*) FROM result_detail WHERE version_id='{new}'") == [["240"]]
            deps = sql(f"""SELECT DISTINCT d.period_id,m.business_version,m.calc_status FROM aggregate_dependency d
                JOIN result_version m ON d.monthly_version_id=m.version_id WHERE d.aggregate_version_id='{new}'""")
            assert len(deps) == (12 if period.endswith("Y") else 6)
            for p, version, state in deps:
                assert state == "CALCULATED" and version == ("2" if p in ("2025-06", "2025-12") else "1"), deps
    assert call(f"/api/v1/result-versions/{versions['2025-03']}")["calc_status"] == "CALCULATED"
    print("PASS H1, H2 and Y rebuilt on the correct months, old versions readable, March unchanged", flush=True)


def run():
    if not __debug__ or sql("SHOW TABLES") or (REAL_PERSONNEL and sql("SHOW TABLES", "personnel")):
        raise RuntimeError("Use an empty local test schema and enable Python assertions")
    with ExitStack() as stack:
        server = stack.enter_context(ThreadingHTTPServer(("127.0.0.1", 0), Personnel))
        threading.Thread(target=server.serve_forever, daemon=True).start()
        stack.callback(server.shutdown)
        URLS["personnel"] = URLS["identity"] = f"http://127.0.0.1:{server.server_port}"
        ports = {}
        with ExitStack() as reserved:
            for name in (*SERVICES, "personnel") if REAL_PERSONNEL else SERVICES:
                sock = reserved.enter_context(socket.socket())
                sock.bind(("127.0.0.1", 0))
                ports[name] = sock.getsockname()[1]
                URLS[name] = f"http://127.0.0.1:{ports[name]}"
        stop = start("performance", stack, ports["performance"])
        if REAL_PERSONNEL:
            start("personnel", stack, ports["personnel"])
            roster = call("/internal/v1/employee-references?period_id=2025-03", service="personnel", peer="performance")
            def references(rows):
                return sorted((p["employee_id"], p["base_id"], p["team_id"], p["qualification"]) for p in rows)
            assert references(roster["items"]) == references(Personnel.people)
            print("PASS real personnel roster matches 240 reference employees", flush=True)
        start("event", stack, ports["event"])
        versions = baseline()
        start("workflow", stack, ports["workflow"])
        if REAL_PERSONNEL:
            report_checks(versions)
            corrections(versions)
            team = calculate(TEAM)
            assert call("/api/v1/results?version_id=" + team)["total"] == 20
            assert sql(f"SELECT personnel_count FROM input_manifest WHERE version_id='{team}'") == [["60"]]
            print("PASS real personnel TEAM resolution, 60-person base and 20 visible members", flush=True)
        else:
            exercise(versions, stack, ports, stop)


if __name__ == "__main__":
    run()
