"""Run the packaged performance, event and workflow services against an empty local test schema.

Only personnel and identity are simulated. See services/performance/README.md.
"""
import base64
import csv
import hashlib
import json
import os
import re
import secrets
import socket
import subprocess
import threading
import time
import uuid
from contextlib import ExitStack
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer
from pathlib import Path
from urllib.error import HTTPError, URLError
from urllib.parse import parse_qs, urlsplit
from urllib.request import ProxyHandler, Request, build_opener

CABIN = Path(__file__).resolve().parents[1]
DATA = next(CABIN.parent.glob("*最终发放版")) / "02_数据包"
SEED = DATA / "01_业务数据"
TARGET = CABIN / "services/performance/target"
PEERS = Path(os.getenv("PERFORMANCE_PEER_ROOT", CABIN)).resolve()
HTTP = build_opener(ProxyHandler({}))
SERVICES = ("performance", "event", "workflow")
TOKENS = {s: secrets.token_urlsafe(32) for s in (*SERVICES, "identity", "personnel")}
PASSWORD = secrets.token_urlsafe(20)
BASIC = "Basic " + base64.b64encode(("tester:" + PASSWORD).encode()).decode()
URLS = {}


def records(path):
    with path.open(encoding="utf-8-sig", newline="") as stream:
        return list(csv.DictReader(stream))


def sql(query):
    """Read back persisted results independently of HTTP. Never write to an existing database."""
    db = urlsplit(os.environ["PERFORMANCE_DB_URL"].removeprefix("jdbc:"))
    if db.hostname not in ("localhost", "127.0.0.1") or not re.fullmatch("/performance_[a-z0-9_]*test", db.path):
        raise ValueError("Use a fresh local performance_*test database")
    args = [os.getenv("MYSQL_CLIENT", "mysql"), "--no-defaults", "-B", "-N", "--get-server-public-key",
            "-u", os.environ["PERFORMANCE_DB_USER"], "-D", db.path[1:]]
    pipe = parse_qs(db.query).get("path")
    if pipe:
        args += ["--protocol=PIPE", "--socket=" + pipe[0].split("\\")[-1]]
    else:
        args += ["--protocol=TCP", "-h", db.hostname, "-P", str(db.port or 3306)]
    output = subprocess.check_output(args + ["-e", query], text=True,
                                     env=dict(os.environ, MYSQL_PWD=os.environ["PERFORMANCE_DB_PASSWORD"]))
    return [line.split("\t") for line in output.splitlines()]


def call(path, body=None, *, service="performance", actor=None, peer=None, status=200, key=None):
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
        response = HTTP.open(Request(URLS[service] + path, data, headers), timeout=15)
    except HTTPError as error:
        response = error
    with response:
        payload = response.read()
        assert response.code == status, (service, path, response.code, payload[:700].decode(errors="replace"))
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
            return self.reply({"items": self.people})
        if peer != "performance" or not self.headers.get("X-Trace-Id"):
            return self.reply({}, 403)
        query = parse_qs(url.query)
        if path == "input-versions":
            return self.reply({"period_id": query["period_id"][0],
                               "source_version": "v2" if self.fault == "changed" else "v1"})
        if path == "personnel-snapshots":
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
            return self.reply(dict(snapshot_id=sid, count=len(rows), source_version="v1", hash=digest), 201)
        if path.startswith("personnel-snapshots/"):
            rows = self.snapshots[path.split("/")[-1]]
            page, size = int(query["page"][0]), int(query["page_size"][0])
            Personnel.pages += 1
            return self.reply(dict(items=rows[(page - 1) * size:page * size], page=page, page_size=size,
                                   total=len(rows) + int(self.fault == "total")))
        self.reply({}, 404)

    do_POST = do_GET


def start(service, stack, port, scope="ALL:CO-SIM"):
    root = CABIN if service == "performance" else PEERS
    jar = root / f"services/{service}/target/{service}-0.1.0-SNAPSHOT.jar"
    if not jar.is_file():
        raise FileNotFoundError(jar)
    env = dict(os.environ, SERVER_PORT=str(port), CABIN_BIND="127.0.0.1", PERFORMANCE_BIND_ADDRESS="127.0.0.1",
               PERFORMANCE_REMOTE_SOURCES="true", PERFORMANCE_OPERATOR="tester", PERFORMANCE_OPERATOR_PASSWORD=PASSWORD,
               PERFORMANCE_OPERATOR_SCOPE=scope, CABIN_FIXED_CLOCK="2025-12-30T12:00:00+08:00", APPEALS_POLL_MS="500")
    env.update({s.upper() + "_URL": url for s, url in URLS.items()})
    env.update({"CABIN_TOKEN_" + s.upper(): value for s, value in TOKENS.items()})
    if service != "performance":
        for name in list(env):
            if name.startswith(("PERFORMANCE_DB_", "PERFORMANCE_MIGRATION_", "MYSQL_", "PERFORMANCE_OPERATOR")):
                del env[name]
        env.update({service.upper() + "_" + k: v for k, v in dict(
            PORT=str(port), SEED_DIR=str(SEED), DB_USER="sa", DB_PASSWORD="",
            DB_URL=f"jdbc:h2:mem:{service};MODE=MySQL;DATABASE_TO_LOWER=TRUE;DB_CLOSE_DELAY=-1").items()})
    java = str(Path(env["JAVA_HOME"]) / "bin/java") if "JAVA_HOME" in env else "java"
    log = TARGET / f"integration-{service}.log"
    with log.open("wb") as out:
        process = subprocess.Popen([java, "-jar", str(jar)], env=env, cwd=root, stdout=out,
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
                call("/api/v1/calculations/missing", status=404)
            else:
                call("/actuator/health/readiness", service=service)
            return True
        except (URLError, AssertionError):
            return False
    wait_for(ready, 90)
    print("READY", service, flush=True)
    return stop


def calculate(body, failure=None):
    kind = "monthly" if "period_id" in body else "aggregate"
    path = "/api/v1/calculations/" + kind
    key = uuid.uuid4().hex
    task = call(path, body, key=key, status=202)
    assert call(path, body, key=key, status=202)["task_id"] == task["task_id"]

    def finished():
        result = call(task["status_url"])
        return result if result["status"] in ("SUCCEEDED", "FAILED") else None
    result = wait_for(finished)
    assert result["failure_code"] == failure, result
    if failure:
        assert result["status"] == "FAILED" and not result["version_id"], result
    else:
        assert result["status"] == "SUCCEEDED" and result["version_id"], result
    return result["version_id"]


ALL = dict(scope_type="ALL", scope_id="CO-SIM")
MARCH = dict(ALL, period_id="2025-03", rule_set_version="CABIN-1.1")
TEAM = dict(MARCH, scope_type="TEAM", scope_id="TEAM-01-01")


def baseline():
    months = {p["period_id"]: calculate(dict(ALL, period_id=p["period_id"], rule_set_version=p["rule_set_version"]))
              for p in records(SEED / "periods.csv")}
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


def exercise(versions, stack, ports, stop):
    for fault, code in (("offline", "DEPENDENCY_UNAVAILABLE"), ("hash", "INVALID_SNAPSHOT"),
                        ("total", "INVALID_SNAPSHOT"), ("missing", "MISSING_ATTENDANCE"),
                        ("changed", "SOURCE_STALE")):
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
    stop()
    start("performance", stack, ports["performance"], scope="TEAM:TEAM-01-01")
    call(f"/api/v1/result-versions/{original}/employees/SIM-E0021", status=404)
    call(f"/api/v1/result-versions/{original}", status=404)
    call("/api/v1/calculations/monthly", MARCH, status=403)
    call("/api/v1/calculations/monthly", dict(TEAM, scope_id="TEAM-01-02"), status=403)
    team = calculate(TEAM)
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
    if not __debug__ or sql("SHOW TABLES"):
        raise RuntimeError("Use an empty local test schema and enable Python assertions")
    with ExitStack() as stack:
        server = stack.enter_context(ThreadingHTTPServer(("127.0.0.1", 0), Personnel))
        threading.Thread(target=server.serve_forever, daemon=True).start()
        stack.callback(server.shutdown)
        URLS["personnel"] = URLS["identity"] = f"http://127.0.0.1:{server.server_port}"
        ports = {}
        with ExitStack() as reserved:
            for name in SERVICES:
                sock = reserved.enter_context(socket.socket())
                sock.bind(("127.0.0.1", 0))
                ports[name] = sock.getsockname()[1]
                URLS[name] = f"http://127.0.0.1:{ports[name]}"
        stop = start("performance", stack, ports["performance"])
        start("event", stack, ports["event"])
        versions = baseline()
        start("workflow", stack, ports["workflow"])
        exercise(versions, stack, ports, stop)


if __name__ == "__main__":
    run()
