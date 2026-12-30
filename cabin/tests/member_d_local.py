"""Local, isolated HTTP fixture and review/test runner for member D.

Identity, personnel and performance peers are explicit test doubles. The event
and workflow HTTP servers, database transactions, audit and retry logic are the
actual Java services. No benchmark results are loaded into either service.
"""
import argparse
from concurrent.futures import ThreadPoolExecutor
import csv
import io
import json
import mimetypes
import math
import os
import secrets
import socket
import subprocess
import sys
import threading
import time
import urllib.error
import urllib.parse
import urllib.request
import uuid
import zipfile
from collections import defaultdict
from decimal import Decimal
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer
from pathlib import Path

CABIN = Path(__file__).resolve().parents[1]
PACKAGE = next(CABIN.parent.glob("*最终发放版"))
DATA = PACKAGE / "02_数据包" / "01_业务数据"
BOUNDARY = DATA.parent / "03_异常与边界"
BASELINE = DATA.parent / "02_核对基准"


def records(path):
    with path.open(encoding="utf-8-sig", newline="") as stream:
        return list(csv.DictReader(stream))


def http(url, method="GET", body=None, token=None, key=None, service=None, content_type=None):
    headers = {"Accept": "text/csv" if url.endswith("/download") else "application/json"}
    if token:
        headers["Authorization"] = "Bearer " + token
    if service:
        headers["X-Service-Name"] = service
    if method != "GET":
        headers["Idempotency-Key"] = key or uuid.uuid4().hex
    if body is not None:
        headers["Content-Type"] = content_type or "application/json"
        body = body if isinstance(body, bytes) else json.dumps(body).encode()
    request = urllib.request.Request(url, data=body, headers=headers, method=method)
    try:
        response = urllib.request.urlopen(request, timeout=70 if content_type and content_type.startswith("multipart/") else 30)
    except urllib.error.HTTPError as error:
        response = error
    with response:
        raw = response.read()
        try:
            data = json.loads(raw) if raw else {}
        except ValueError:
            data = raw.decode("utf-8-sig")
        return response.status, data


def free_port():
    with socket.socket() as sock:
        sock.bind(("127.0.0.1", 0))
        return sock.getsockname()[1]


class Fixture:
    def __init__(self):
        self.users = {r["username"]: r for r in records(DATA / "users.csv")}
        self.employees = {r["employee_id"]: r for r in records(DATA / "employees.csv")}
        self.publications = records(DATA / "publications.csv")
        self.tokens = {name: secrets.token_urlsafe(24) for name in ("event", "workflow", "performance", "personnel", "identity")}
        self.sessions = {}
        self.task_auth = {}
        self.tasks = {}
        self.request_keys = {}
        self.publication_commands = {}
        self.fail_calculation = False
        self.recalc_calls = 0
        self.ports = {"event": free_port(), "workflow": free_port()}

    def address(self, name):
        return f"http://127.0.0.1:{self.ports[name]}"

    def authorized(self, handler, *allowed):
        service = handler.headers.get("X-Service-Name")
        return service in allowed and handler.headers.get("Authorization") == "Bearer " + self.tokens[service]

    def actor(self, handler):
        return self.sessions.get(handler.headers.get("Authorization", "").removeprefix("Bearer "))

    def handle(self, h):
        url = urllib.parse.urlsplit(h.path)
        path, query = url.path, urllib.parse.parse_qs(url.query)
        method = h.command
        incoming = h.rfile.read(int(h.headers.get("Content-Length", 0)))
        body = json.loads(incoming) if incoming and h.headers.get("Content-Type", "").startswith("application/json") else {}
        unauthorized = (403, {"code": "FORBIDDEN", "message": "fixture unauthorized"})
        if path == "/api/v1/auth/login":
            user = self.users.get(body.get("username"))
            if not user or body.get("password") != "demo":
                return 401, {"code": "UNAUTHENTICATED", "message": "模拟账号或密码错误"}
            token = secrets.token_urlsafe(24)
            self.sessions[token] = dict(user, active=True)
            return 200, {"access_token": token, "token_type": "Bearer", "expires_in": 3600, "user": user}
        if path == "/api/v1/auth/me":
            actor = self.actor(h)
            return (200, actor) if actor else unauthorized
        if path == "/api/v1/auth/logout":
            self.sessions.pop(h.headers.get("Authorization", "").removeprefix("Bearer "), None)
            return 204, {}
        if path == "/internal/v1/auth/introspect":
            if not self.authorized(h, "event", "workflow"):
                return unauthorized
            return 200, self.sessions.get(body.get("token"), {"active": False})
        if path == "/internal/v1/employee-references":
            if not self.authorized(h, "event", "workflow", "performance"):
                return unauthorized
            return 200, {"items": list(self.employees.values())}
        if path == "/internal/v1/result-versions/by-business-version":
            if not self.authorized(h, "workflow"):
                return unauthorized
            return 200, {"version_id": "TEST-V1-" + query["period_id"][0]}
        if path.startswith("/internal/v1/review-candidates/"):
            if not self.authorized(h, "workflow"):
                return unauthorized
            version = path.rsplit("/", 1)[-1]
            publication = next((p for p in self.publications if version == "TEST-V1-" + p["period_id"]), None)
            if not publication:
                publication = next((task for task in self.tasks.values() if task["version_id"] == version), None)
            if not publication:
                return 404, {"code": "NOT_FOUND"}
            bases = (sorted({p["base_id"] for p in self.employees.values()}) if publication["scope_type"] == "ALL"
                     else [publication["scope_id"]])
            return 200, {"version_id": version, "base_ids": bases}
        if path.startswith("/internal/v1/result-versions/") and path.endswith("/publication") and method == "PUT":
            return (204, {}) if self.authorized(h, "workflow") else unauthorized
        if path.startswith("/internal/v1/result-versions/") and "/employees/" in path:
            if not self.authorized(h, "workflow"):
                return unauthorized
            version, employee = path.split("/")[4], path.split("/")[-1]
            person = self.employees.get(employee)
            if not person or not version.startswith("TEST-V1-"):
                return 404, {"code": "NOT_FOUND"}
            return 200, dict(person, version_id=version, period_id=version.removeprefix("TEST-V1-"))
        if path.startswith("/internal/v1/calculation-tasks/"):
            if not self.authorized(h, "event", "workflow"):
                return unauthorized
            parts = path.split("/")
            task = parts[4]
            if path.endswith("/authorization"):
                return 200, self.task_auth.get(task, {"authorized": False})
            return (200, self.tasks[task]) if task in self.tasks else (404, {"code": "NOT_FOUND"})
        if path == "/internal/v1/correction-calculations":
            if not self.authorized(h, "workflow"):
                return unauthorized
            if self.fail_calculation==body["period_id"]:
                return 503, {"code": "DEPENDENCY_UNAVAILABLE"}
            key = h.headers["Idempotency-Key"]
            if key in self.request_keys:
                previous = self.request_keys[key]
                if previous[0] != body:
                    return 409, {"code": "IDEMPOTENCY_CONFLICT"}
                return 202, self.tasks[previous[1]]
            task = "TEST-TASK-" + uuid.uuid4().hex[:12]
            bases = sorted({p["base_id"] for p in self.employees.values()}) if body["scope_type"] == "ALL" else [body["scope_id"]]
            self.task_auth[task] = {"authorized": True, "operator_id": "workflow", "period_id": body["period_id"], "base_ids": bases}
            status, snap = http(self.address("event") + "/internal/v1/event-snapshots", "POST",
                {k: body[k] for k in ("period_id", "scope_type", "scope_id", "rule_set_version")} |
                {"operator_id": "workflow", "task_id": task}, self.tokens["performance"], service="performance")
            if status != 201:
                return 503, {"code": "DEPENDENCY_UNAVAILABLE"}
            result = {"task_id": task, "status": "SUCCEEDED", "version_id": "TEST-V2-" + body["period_id"],
                      "scope_type": body["scope_type"], "scope_id": body["scope_id"], "snapshot_id": snap["snapshot_id"]}
            self.tasks[task] = result
            self.request_keys[key] = (body, task)
            self.recalc_calls += 1
            return 202, result
        if path.startswith("/internal/v1/publication-commands/"):
            if not self.authorized(h, "event"):
                return unauthorized
            return 200, {"status": self.publication_commands.get(path.split("/")[-1], "PREPARING")}
        if path == "/api/v1/publications":
            if not self.actor(h):
                return unauthorized
            return 200, {"items": [dict(p, version=1, version_id="TEST-V1-"+p["period_id"]) for p in self.publications], "total": len(self.publications)}
        if path.startswith("/api/v1/") or path.startswith("/internal/v1/appeals/"):
            peer = "workflow" if path.startswith(("/api/v1/appeals", "/api/v1/appeal-audits", "/internal/v1/appeals/")) else "event"
            req = urllib.request.Request(self.address(peer)+h.path, data=incoming or None, method=method,
                headers={k: v for k, v in h.headers.items() if k.lower() not in ("host", "content-length", "connection")})
            try:
                response = urllib.request.urlopen(req, timeout=30)
            except urllib.error.HTTPError as error:
                response = error
            with response:
                return response.status, (response.read(), response.headers.get("Content-Type", "application/json"))
        if path.startswith("/internal/"):
            return 404, {"code": "NOT_FOUND"}
        dist = CABIN / "frontend" / "dist"
        file = (dist / path.lstrip("/")).resolve()
        if not file.is_relative_to(dist.resolve()) or not file.is_file():
            file = dist / "member-d.html"
        if file.is_file():
            return 200, (file.read_bytes(), mimetypes.guess_type(file)[0] or "application/octet-stream")
        return 503, {"message": "请先构建前端"}

    def start(self):
        fixture = self
        class Handler(BaseHTTPRequestHandler):
            protocol_version = "HTTP/1.1"
            def do_GET(self):
                self.respond()
            do_POST = do_GET
            do_PUT = do_GET
            def respond(self):
                try:
                    code, response = fixture.handle(self)
                except Exception as error:
                    code, response = 503, {"code": "FIXTURE_FAILURE", "message": type(error).__name__}
                if isinstance(response, tuple):
                    raw, mime = response
                else:
                    raw, mime = json.dumps(response, ensure_ascii=False).encode(), "application/json; charset=utf-8"
                if code == 204:
                    raw = b""
                self.send_response(code)
                self.send_header("Content-Type", mime)
                self.send_header("Content-Length", str(len(raw)))
                self.end_headers()
                self.wfile.write(raw)
            def log_message(self, *_):
                pass
        class FixtureServer(ThreadingHTTPServer):
            request_queue_size = 128
            def handle_error(self, request, client_address):
                # The isolated JVMs can reset idle keep-alive sockets during shutdown.
                if isinstance(sys.exc_info()[1], (ConnectionResetError, BrokenPipeError)):
                    return
                super().handle_error(request, client_address)
        self.server = FixtureServer(("127.0.0.1", 0), Handler)
        self.url = "http://127.0.0.1:" + str(self.server.server_address[1])
        threading.Thread(target=self.server.serve_forever, daemon=True).start()


class Runner:
    def __init__(self):
        self.fixture = Fixture()
        self.folder = CABIN / ".demo" / uuid.uuid4().hex[:10]
        self.folder.mkdir(parents=True)
        self.processes = {}
        self.fixture.start()

    def db_url(self, service):
        return "jdbc:h2:file:" + (self.folder / service).as_posix() + ";MODE=MySQL;DATABASE_TO_LOWER=TRUE"

    def jar(self, service):
        return CABIN / "services" / service / "target" / (service+"-0.1.0-SNAPSHOT.jar")

    def start(self, service):
        f = self.fixture
        env = os.environ.copy()
        env.update({f"{service.upper()}_PORT": str(f.ports[service]), f"{service.upper()}_DB_URL": self.db_url(service),
                    f"{service.upper()}_DB_USER": "sa", f"{service.upper()}_DB_PASSWORD": "",
                    f"{service.upper()}_SEED_DIR": str(DATA), "CABIN_FIXED_CLOCK": "2025-12-30T12:00:00+08:00",
                    "IDENTITY_URL": f.url, "PERSONNEL_URL": f.url, "PERFORMANCE_URL": f.url,
                    "WORKFLOW_URL": f.url, "EVENT_URL": f.address("event"),
                    "APPEALS_POLL_MS": "600", "CABIN_BIND": "127.0.0.1"})
        env.update({"CABIN_TOKEN_"+name.upper(): value for name,value in f.tokens.items()})
        log = (self.folder / (service+".log")).open("ab")
        p = subprocess.Popen(["java", "-jar", str(self.jar(service))], cwd=CABIN, env=env, stdout=log,
                             stderr=subprocess.STDOUT, creationflags=getattr(subprocess,"CREATE_NO_WINDOW",0))
        log.close()
        self.processes[service] = p
        wait(lambda: self.ready(service), f"{service} startup", timeout=100)

    def ready(self, service):
        if self.processes[service].poll() is not None:
            raise RuntimeError(f"{service} process exited, see {self.folder / (service+'.log')}")
        try:
            return http(self.fixture.address(service)+"/actuator/health/readiness")[0]==200
        except OSError:
            return False

    def stop(self, service):
        p = self.processes.pop(service, None)
        if p:
            p.terminate()
            p.wait(timeout=20)

    def cleanup(self):
        for service in list(self.processes):
            self.stop(service)
        self.fixture.server.shutdown()

    def sql(self, service, sql):
        # Test fixture only. Stop the target service before touching its isolated H2 file.
        with zipfile.ZipFile(self.jar(service)) as archive:
            entry = next(name for name in archive.namelist() if name.startswith("BOOT-INF/lib/h2-") and name.endswith(".jar"))
            jar = self.folder / "h2.jar"
            jar.write_bytes(archive.read(entry))
        subprocess.run(["java","-cp",str(jar),"org.h2.tools.Shell","-url",self.db_url(service),"-user","sa","-password","","-sql",sql],
                       check=True, stdout=subprocess.PIPE, stderr=subprocess.PIPE)


def wait(predicate, label, timeout=25):
    deadline = time.monotonic() + timeout
    while time.monotonic() < deadline:
        value = predicate()
        if value:
            return value
        time.sleep(0.25)
    raise AssertionError("Timeout: " + label)


def run_tests(runner, perf=False):
    f = runner.fixture
    def login(username):
        status, data = http(f.url+"/api/v1/auth/login","POST",{"username":username,"password":"demo"})
        assert status==200, data
        return data["access_token"]
    assistant=login("sim_team_assistant_01_01")
    leader=login("sim_team_leader_01_01")
    department=login("sim_dept_reviewer")
    employee=login("sim_emp_0001")
    other=login("sim_team_assistant_02_01")
    admin=login("sim_system_admin")

    def call(service,path,token=None,method="GET",body=None,key=None,status=200,caller=None,kind=None):
        code,data=http(f.address(service)+path,method,body,token,key,caller,kind)
        assert code==status,(method,path,code,status,data)
        return data

    def internal(service,path,caller,method="GET",body=None,key=None,status=200):
        return call(service,"/internal/v1"+path,f.tokens[caller],method,body,key,status,caller)

    def api(service,path,token,method="GET",body=None,key=None,status=200):
        return call(service,"/api/v1"+path,token,method,body,key,status)

    def snapshot(period, scope="ALL", base="CO-SIM"):
        task=uuid.uuid4().hex
        bases=[base] if scope=="BASE" else sorted({p["base_id"] for p in f.employees.values()})
        f.task_auth[task]={"authorized": True,"period_id":period,"operator_id":"test","base_ids":bases}
        return internal("event","/event-snapshots","performance","POST",
            {"period_id":period,"scope_type":scope,"scope_id":base,"rule_set_version":"CABIN-1.1","operator_id":"test","task_id":task},status=201)

    def snapshot_rows(snapshot):
        items=[]
        for p in range(1,(snapshot["count"]+99)//100+1):
            items.extend(internal("event",f"/event-snapshots/{snapshot['snapshot_id']}?page={p}&page_size=100","performance")["items"])
        return items

    def points(rows, employee):
        event_list=next(row["events"] for row in rows if row["employee_id"]==employee)
        return len(event_list),sum((Decimal(e["points_snapshot"]) for e in event_list),Decimal("0"))

    api("event","/events",None,status=401)
    api("event","/events","expired-invalid",status=401)
    api("event","/events",employee,status=403)
    api("event","/events?employee_id=SIM-E0001",other,status=403)
    call("event","/internal/v1/event-snapshots/unknown",assistant,status=403)
    print("PASS auth and object scope",flush=True)

    expected=records(BASELINE/"monthly_expected.csv")
    snapshots={}
    compared=0
    for period in sorted({r["period_id"] for r in expected}):
        snapshots[period]=snapshot(period)
        result={row["employee_id"]:row["events"] for row in snapshot_rows(snapshots[period])}
        for row in (r for r in expected if r["period_id"]==period):
            events=result[row["employee_id"]]
            assert len(events)==int(row["approved_event_count"])
            assert sum((Decimal(e["points_snapshot"]) for e in events),Decimal("0"))==Decimal(row["event_points"])
            compared+=1
    assert compared==2880
    print("PASS 2880 monthly event counts and net points from actual service snapshots",flush=True)

    # One new hire after the 25th and one inactive employee are absent from this month's roster.
    person=f.employees["SIM-E0001"].copy()
    f.employees["SIM-NEW"]=dict(person,employee_id="SIM-NEW",hire_date="2025-12-26")
    f.employees["SIM-OFF"]=dict(person,employee_id="SIM-OFF",status="INACTIVE")
    test_task="TEST-LEASE"
    f.task_auth[test_task]={"authorized":True,"operator_id":"test","period_id":"2025-12","base_ids":[person["base_id"]]}
    payload={"task_id":test_task,"operator_id":"test","period_id":"2025-12","scope_type":"BASE",
             "scope_id":person["base_id"],"rule_set_version":"CABIN-1.1"}
    guarded=internal("event","/event-snapshots","performance","POST",payload,"same-lease",201)
    assert not {"SIM-NEW","SIM-OFF"}.intersection(row["employee_id"] for row in snapshot_rows(guarded))
    f.task_auth[test_task]["authorized"]=False
    internal("event","/event-snapshots","performance","POST",payload,"same-lease",403)
    internal("event","/event-snapshots/"+guarded["snapshot_id"],"performance",status=403)
    del f.employees["SIM-NEW"],f.employees["SIM-OFF"]
    print("PASS monthly roster eligibility and expired snapshot authorization on retry/read",flush=True)

    api("event","/rules",department,"POST",{"rule_id":"RULE-02","rule_version":"2.0","category":"SERVICE","rule_name":"模拟新版本",
        "points":"3.00","effective_from":"2025-12-26","effective_to":"2026-12-25"},status=201)
    api("event","/rules",department,"POST",{"rule_id":"RULE-02","rule_version":"3.0","category":"SERVICE","rule_name":"重叠",
        "points":"3.00","effective_from":"2025-12-25","effective_to":"2026-12-25"},status=409)
    baseline_snapshot=snapshots["2025-12"]
    before=points(snapshot_rows(baseline_snapshot),"SIM-E0001")

    def draft(source, date="2025-12-25",version="1.0",rule="RULE-02"):
        return {"source_no":source,"employee_id":"SIM-E0001","rule_id":rule,"rule_version":version,
                "source_type":"NOTICE","occurred_on":"2025-12-24","received_on":date,
                "flight_no":"SIM1000","description":"模拟测试事件"}
    create=draft("SIM-D-NEW")
    new=api("event","/events",assistant,"POST",create,"create-1",201)
    assert new["period_id"]=="2025-12" and new["status"]=="DRAFT"
    assert api("event","/events",assistant,"POST",create,"create-1",201)==new
    api("event","/events",assistant,"POST",create|{"description":"变化"},"create-1",409)
    api("event","/events",assistant,"POST",create|{"status":"APPROVED"},status=422)
    api("event","/events",assistant,"POST",create|{"points_snapshot":"90.00"},status=422)
    next_month=api("event","/events",assistant,"POST",draft("SIM-D-NEXT","2025-12-26","2.0"),status=201)
    assert next_month["period_id"]=="2026-01"
    event_id=new["event_id"]
    sub=api("event",f"/events/{event_id}/submit",assistant,"POST",{"expected_version":new["version"],"comment":"提交"})
    review={"expected_version":sub["version"],"decision":"APPROVE","comment":"检查来源"}
    api("event",f"/events/{event_id}/review",admin,"POST",review,status=403)
    same=secrets.token_urlsafe(24)
    f.sessions[same]=dict(f.sessions[assistant],role_code="TEAM_LEADER")
    api("event",f"/events/{event_id}/review",same,"POST",review,status=403)
    guard=internal("event","/source-guards","workflow","POST",
        {"command_id":"TEST-PUBLISH","period_id":"2025-12","scope_type":"BASE","scope_id":"BASE-01",
         "expected_watermarks":{"BASE-01":baseline_snapshot["watermarks"]["BASE-01"]}},status=201)
    api("event",f"/events/{event_id}/review",leader,"POST",review,status=409)
    internal("event",f"/source-guards/{guard['guard_id']}/release","workflow","POST",{},status=409)
    f.publication_commands["TEST-PUBLISH"]="COMMITTED"
    internal("event",f"/source-guards/{guard['guard_id']}/release","workflow","POST",{})
    approved=api("event",f"/events/{event_id}/review",leader,"POST",review)
    assert approved["status"]=="APPROVED"
    assert points(snapshot_rows(baseline_snapshot),"SIM-E0001")==before
    after_snapshot=snapshot("2025-12")
    assert points(snapshot_rows(after_snapshot),"SIM-E0001")== (before[0]+1,before[1]+Decimal("2"))
    assert after_snapshot["source_version"]!=baseline_snapshot["source_version"]
    print("PASS rule history, 25/26 boundary, idempotency,异人审核, guard and immutable snapshots",flush=True)

    def csv_upload(data,mode,key,status=201):
        boundary="----"+uuid.uuid4().hex
        body=(f"--{boundary}\r\nContent-Disposition: form-data; name=\"mode\"\r\n\r\n{mode}\r\n--{boundary}\r\n"
              'Content-Disposition: form-data; name="file"; filename="events.csv"\r\nContent-Type: text/csv\r\n\r\n').encode()+data+f"\r\n--{boundary}--\r\n".encode()
        return call("event","/api/v1/imports/events",assistant,"POST",body,key,status,kind="multipart/form-data; boundary="+boundary)
    invalid=csv_upload((BOUNDARY/"invalid_events.csv").read_bytes(),"COMMIT","invalid-seed",422)
    assert invalid["code"]=="IMPORT_REJECTED" and invalid["traceId"] and invalid["details"]==invalid["errors"]
    assert invalid["status"]=="REJECTED" and [e["code"] for e in invalid["errors"]]==[r["expected_error"] for r in records(BOUNDARY/"invalid_events_expected.csv")]
    output=io.StringIO()
    data=draft("SIM-D-CSV")
    writer=csv.DictWriter(output,list(data));writer.writeheader();writer.writerow(data)
    csvdata=output.getvalue().encode("utf-8-sig")
    assert csv_upload(csvdata,"PREVIEW","preview")["status"]=="VALIDATED"
    imported=csv_upload(csvdata,"COMMIT","commit")
    assert imported["status"]=="IMPORTED" and csv_upload(csvdata,"COMMIT","commit-2")==imported
    temporary=csvdata.replace(b"SIM-D-CSV",b"SIM-D-RETRY").replace(b"RULE-02",b"TEMP-RULE")
    rejected=csv_upload(temporary,"COMMIT","missing-rule",422)
    assert rejected["status"]=="REJECTED"
    api("event","/rules",department,"POST",{"rule_id":"TEMP-RULE","rule_version":"1.0","category":"SERVICE",
        "rule_name":"补录规则","points":"2.00","effective_from":"2025-01-01","effective_to":"2025-12-25"},status=201)
    assert csv_upload(temporary,"COMMIT","missing-rule",422)["batch_id"]==rejected["batch_id"]
    assert csv_upload(temporary,"COMMIT","fixed-rule")["status"]=="IMPORTED"
    print("PASS six error rows, atomic rejected batch and repeat file commit",flush=True)

    signed=api("event","/events",assistant,"POST",draft("SIM-D-FORMULA",rule="RULE-08")|{"description":"=SUM(1,2)"},status=201)
    export=api("event","/exports/events",assistant,"POST",{"filters":{"employee_id":"SIM-E0001"},"format":"CSV"},status=202)
    code,csv_text=http(f.address("event")+export["download_url"],token=assistant)
    assert code==200,(code,csv_text)
    csv_rows=list(csv.DictReader(io.StringIO(csv_text)))
    assert any(r["event_id"]==signed["event_id"] and r["description"].startswith("'=") and Decimal(r["points_snapshot"])<0 for r in csv_rows)
    assert http(f.address("event")+export["download_url"],token=other)[0]==403
    aud=api("event","/audits?object_type=EVENT&object_id="+event_id,department)
    assert len(aud["items"])>=3 and all(r["traceId"] for r in aud["items"])
    print("PASS CSV text injection protection, negative decimal and authenticated download/audit",flush=True)

    declined=api("workflow","/appeals",employee,"POST",{"publication_id":"PUB-12","reason":"核实原始记录","expected_version":1},status=201)
    declined_id=declined["appeal_id"]
    reviewed=api("workflow",f"/appeals/{declined_id}/investigate",leader,"POST",{"expected_version":1,"comment":"核对无误"})
    result=api("workflow",f"/appeals/{declined_id}/decision",department,"POST",{"expected_version":reviewed["version"],"decision":"REJECT","reason":"已核对原始事件与公示"})
    assert result["status"]=="REJECTED" and result["resolution"]=="已核对原始事件与公示" and not result["commands"]
    assert f.recalc_calls==0
    audits=api("workflow","/appeal-audits?object_id="+declined_id,department)["items"]
    assert {row["action_name"] for row in audits}=={"SUBMIT","INVESTIGATE","REJECT"}
    assert all(row["traceId"] for row in audits)
    print("PASS rejected appeal retains decision and audit trail without recalculation",flush=True)

    appeal=api("workflow","/appeals",employee,"POST",{"publication_id":"PUB-12","reason":"模拟核对事件","expected_version":1},"a1",201)
    aid=appeal["appeal_id"]
    duplicate=api("workflow","/appeals",employee,"POST",{"publication_id":"PUB-12","reason":"重复","expected_version":1},"a2",201)
    assert duplicate["appeal_id"]==aid
    api("workflow","/appeals",employee,"POST",{"publication_id":"PUB-01","reason":"已结束","expected_version":1},status=409)
    investigated=api("workflow",f"/appeals/{aid}/investigate",leader,"POST",{"expected_version":appeal["version"],"comment":"调查确认"})
    accepted=api("workflow",f"/appeals/{aid}/decision",department,"POST",{"expected_version":investigated["version"],"decision":"ACCEPT","reason":"需修订来源"})
    assert accepted["status"]=="CORRECTION_PENDING"
    assert f.recalc_calls==0
    replacement=draft("SIM-D-NEW",date="2025-11-25",rule="RULE-10")|{"occurred_on":"2025-11-24"}
    rev=api("event",f"/events/{event_id}/corrections",assistant,"POST",
        {"expected_version":approved["version"],"reason":"更正来源规则","appeal_id":aid,"replacement":replacement},status=201)
    rid=rev["revision_id"]
    subcor=api("event",f"/events/{event_id}/corrections/{rid}/submit",assistant,"POST",{"expected_version":rev["version"]})
    f.fail_calculation="2025-11"
    api("event",f"/events/{event_id}/corrections/{rid}/review",department,"POST",
        {"expected_version":subcor["version"],"decision":"APPROVE","comment":"来源更正生效"})
    failed=wait(lambda: (x if x["status"]=="RECALC_PENDING" and x["last_error"] else None)
        if (x:=api("workflow",f"/appeals/{aid}",employee)) else None,"dependency failure retained")
    assert failed["publication_id"]=="PUB-12"
    wait(lambda: any(c["period_id"]=="2025-12" and c["state"]=="CALCULATED" for c in
                     api("workflow",f"/appeals/{aid}",employee)["commands"]),"unaffected month makes progress")
    f.fail_calculation=False
    calculated=wait(lambda: (x if len(x["commands"])==2 and all(c["state"]=="CALCULATED" for c in x["commands"]) else None)
        if (x:=api("workflow",f"/appeals/{aid}",employee)) else None,"recalculation result")
    assert calculated["status"]=="RECALC_PENDING"
    assert all((c["scope_type"],c["scope_id"])==("BASE","BASE-01") for c in calculated["commands"])
    assert f.recalc_calls==2
    assert points(snapshot_rows(after_snapshot),"SIM-E0001")== (before[0]+1,before[1]+Decimal("2"))
    new_snap=snapshot("2025-12")
    assert points(snapshot_rows(new_snap),"SIM-E0001")==before
    november=points(snapshot_rows(snapshots["2025-11"]),"SIM-E0001")
    assert points(snapshot_rows(snapshot("2025-11")),"SIM-E0001")== (november[0]+1,november[1]+Decimal("1"))
    print("PASS accepted appeal, approved correction, dependency recovery, base scope and immutable earlier result",flush=True)

    # Publication is owned by a different member. Install a test publication
    # through the stopped service's isolated database to simulate its successful handoff.
    runner.stop("workflow")
    versions={c["period_id"]:c["version_id"] for c in calculated["commands"]}
    vid=versions["2025-12"]
    runner.sql("workflow",f"""
        INSERT INTO publications VALUES('TEST-PUB-V2','2025-12','BASE','BASE-01',2,'{vid}','PUBLICIZED',
          '2025-12-30T12:00:00+08:00','2026-01-01T12:00:00+08:00','U-REVIEW',1);
        """)
    runner.start("workflow")
    pending=wait(lambda: (x if any(c["state"]=="PUBLICIZED" for c in x["commands"]) else None)
        if (x:=api("workflow",f"/appeals/{aid}",employee)) else None,"first affected month republished")
    assert pending["status"]=="RECALC_PENDING"
    runner.stop("workflow")
    runner.sql("workflow",f"""
        INSERT INTO publications VALUES('TEST-PUB-NOV-V2','2025-11','BASE','BASE-01',2,'{versions["2025-11"]}','PUBLICIZED',
          '2025-12-30T12:00:00+08:00','2026-01-01T12:00:00+08:00','U-REVIEW',1);
        """)
    runner.start("workflow")
    closed=wait(lambda: (x if x["status"]=="CLOSED" else None)
        if (x:=api("workflow",f"/appeals/{aid}",employee)) else None,"close after real publication reference")
    assert closed["target_version_id"]=="TEST-V1-2025-12"
    blockers=internal("workflow","/publications/PUB-12/appeal-blockers","workflow")
    assert blockers["count"]==1 and blockers["items"][0]["appeal_id"]=="AP-0012"

    moved_event=next_month["event_id"]
    submitted=api("event",f"/events/{moved_event}/submit",assistant,"POST",{"expected_version":next_month["version"]})
    current=api("event",f"/events/{moved_event}/review",leader,"POST",
                {"expected_version":submitted["version"],"decision":"APPROVE","comment":"核对调动前记录"})
    def marks():
        return internal("event","/input-versions?period_id=2026-01&scope_type=ALL&scope_id=CO-SIM","workflow")["watermarks"]
    original=marks()
    guard=internal("event","/source-guards","workflow","POST",
        {"command_id":"TEST-OLD-BASE","period_id":"2026-01","scope_type":"BASE","scope_id":"BASE-01",
         "expected_watermarks":{"BASE-01":original["BASE-01"]}},status=201)
    f.employees["SIM-E0001"]=dict(person,base_id="BASE-02",team_id="TEAM-02-01")
    try:
        moved=api("event",f"/events/{moved_event}/corrections",other,"POST",
                  {"expected_version":current["version"],"reason":"更正调动前来源",
                   "replacement":draft("SIM-D-NEXT","2025-12-26","2.0")},status=201)
        endpoint=f"/events/{moved_event}/corrections/{moved['revision_id']}"
        submitted=api("event",endpoint+"/submit",other,"POST",{"expected_version":moved["version"]})
        review_body={"expected_version":submitted["version"],"decision":"APPROVE","comment":"核对两个基地"}
        api("event",endpoint+"/review",department,"POST",review_body,status=409)
        assert marks()==original
        f.publication_commands["TEST-OLD-BASE"]="COMMITTED"
        internal("event",f"/source-guards/{guard['guard_id']}/release","workflow","POST",{})
        api("event",endpoint+"/review",department,"POST",review_body)
        assert marks()=={b:v+int(b in ("BASE-01","BASE-02")) for b,v in original.items()}
    finally:
        f.employees["SIM-E0001"]=person
    print("PASS old-base publication guard, rollback and both watermarks on permanent transfer",flush=True)
    evidence={"compared_employee_months":compared,"invalid_row_codes":[e["code"] for e in invalid["errors"]],
              "snapshot_id":guarded["snapshot_id"],"rejected_appeal":declined_id,"audit_trace_ids":[r["traceId"] for r in audits],
              "accepted_appeal":aid,"revision_id":rid,"original_version":closed["target_version_id"],
              "recalculated_versions":versions,"after_first_publication":pending["status"],
              "after_all_publications":closed["status"],"unresolved_appeals":blockers["items"]}
    (runner.folder/"member-d-evidence.json").write_text(json.dumps(evidence,ensure_ascii=False,indent=2),encoding="utf-8")
    print("PASS persistent commands survived restart; old unresolved appeal remains and blocks archive",flush=True)
    if perf:
        # Isolated load probe in the same H2 fixture environment, after correctness checks.
        def measure(_):
            start=time.perf_counter()
            status,body=http(f.address("event")+"/api/v1/events?page=1&page_size=20",token=assistant)
            sample={"status":status,"seconds":time.perf_counter()-start}
            if status!=200:
                sample["error"]=body
            return sample
        measure(0)
        with ThreadPoolExecutor(max_workers=50) as pool:
            samples=list(pool.map(measure,range(50)))
        p95=sorted(x["seconds"] for x in samples)[math.ceil(len(samples)*.95)-1]
        buffer=io.StringIO()
        example=draft("SIM-D-LOAD-0")
        writer=csv.DictWriter(buffer,list(example));writer.writeheader()
        for i in range(10000):
            writer.writerow(example|{"source_no":"SIM-D-LOAD-"+str(i)})
        start=time.perf_counter()
        report=csv_upload(buffer.getvalue().encode("utf-8-sig"),"COMMIT","perf-batch")
        elapsed=time.perf_counter()-start
        evidence={"database":"H2 MySQL mode","fixture_peers":True,"concurrency":50,"samples":samples,
                  "p95_seconds":p95,"failures":sum(x["status"]!=200 for x in samples),
                  "import_rows":10000,"import_seconds":elapsed,"import_status":report["status"]}
        (runner.folder/"performance.json").write_text(json.dumps(evidence,indent=2),encoding="utf-8")
        print(f"Local H2 load probe: P95={p95:.3f}s failures={evidence['failures']} import={elapsed:.3f}s status={report['status']}",flush=True)
        assert report["status"]=="IMPORTED" and report["total_rows"]==10000
        assert evidence["failures"]==0 and p95<=2 and elapsed<=60


def main():
    parser=argparse.ArgumentParser()
    parser.add_argument("--test",action="store_true")
    parser.add_argument("--perf",action="store_true",help="also measure the local H2 query/import load probe")
    args=parser.parse_args()
    runner=Runner()
    try:
        runner.start("event")
        runner.start("workflow")
        if args.test:
            run_tests(runner,args.perf)
            print("ALL MEMBER D CONTRACT TESTS PASSED",flush=True)
        else:
            print("Member D isolated review:",runner.fixture.url+"/member-d.html",flush=True)
            print("Use sim_team_assistant_01_01 / sim_team_leader_01_01 / sim_dept_reviewer / sim_emp_0001, password demo",flush=True)
            print("Test-double peers; fixed clock 2025-12-30 12:00 +08:00. Ctrl+C to stop.",flush=True)
            while True:
                time.sleep(1)
    finally:
        runner.cleanup()


if __name__=="__main__":
    main()
