"""Exercise a local Spring Boot deployment with a synthetic single-person base."""
import base64
import json
import os
import time
import uuid
from urllib.error import HTTPError
from urllib.request import ProxyHandler, Request, build_opener


def run():
    if not __debug__:
        raise RuntimeError("Enable Python assertions for the smoke test")
    root = "http://127.0.0.1:" + str(int(os.getenv("PERFORMANCE_HOST_PORT", "8084")))
    user = os.getenv("PERFORMANCE_OPERATOR", "performance-operator")
    credentials = base64.b64encode((user + ":" + os.environ["PERFORMANCE_OPERATOR_PASSWORD"]).encode()).decode()
    http = build_opener(ProxyHandler({}))

    def call(path, body=None, status=200, *, auth=True, key=None):
        headers = {"Authorization": "Basic " + credentials} if auth else {}
        data = None
        if body is not None:
            headers.update({"Content-Type": "application/json", "Idempotency-Key": key or uuid.uuid4().hex})
            data = json.dumps(body).encode()
        try:
            response = http.open(Request(root + path, data, headers), timeout=10)
        except HTTPError as ex:
            response = ex
        with response:
            assert response.status == status, (path, response.status, status)
            raw = response.read()
            content_type = response.headers.get_content_type()
            if raw and (content_type == "application/json" or content_type.endswith("+json")):
                return json.loads(raw)
            return raw

    for probe in ("liveness", "readiness"):
        assert call("/actuator/health/" + probe, auth=False)["status"] == "UP"
    call("/api/v1/performance/context", auth=False, status=401)
    ctx = call("/api/v1/performance/context")
    assert ctx["operator"] == user and not ctx["remote"] and ctx["scope_type"] == "ALL"
    assert b"app.js" in call("/performance/index.html")
    assert b"calculations/aggregate-inputs" in call("/performance/app.js")
    assert b"exportResults" in call("/performance/api/client.js")
    print("PASS readiness, authentication and packaged UI")

    key = uuid.uuid4().hex
    scope = dict(scope_type="BASE", scope_id="SMOKE-" + key, period_id="2025-03")
    snapshot = dict(scope, snapshot_id=key, personnel_version="P1", event_version="E1",
                    employees=[dict(employee_id="E1", base_id=scope["scope_id"], qualification="CREW")],
                    attendance=[dict(employee_id="E1", period=scope["period_id"], duty_days=20, absence_days=0,
                                     flight_minutes=3000)], events=[])
    call("/internal/v1/input-snapshots", snapshot, 201)
    request = dict(scope, rule_set_version="CABIN-1.1", expected_input_version=key)
    task = call("/api/v1/calculations/monthly", request, 202, key=key)
    assert call("/api/v1/calculations/monthly", request, 202, key=key)["task_id"] == task["task_id"]
    deadline = time.monotonic() + 45
    while time.monotonic() < deadline:
        result = call(task["status_url"])
        if result["status"] in ("SUCCEEDED", "FAILED"):
            break
        time.sleep(0.25)
    else:
        raise TimeoutError("Monthly calculation did not finish")
    assert result["status"] == "SUCCEEDED", result
    query = "?version_id=" + result["version_id"]
    page = call("/api/v1/results" + query)
    dashboard = call("/api/v1/dashboard" + query)
    assert page["total"] == dashboard["participant_count"] == 1
    assert page["items"][0]["total_score"] == dashboard["average_score"] == "101.00"
    assert page["scope"]["base_id"] == scope["scope_id"]
    denied = call("/api/v1/exports/results", dict(format="CSV", filters=dict(version_id=result["version_id"])), 409)
    assert denied["code"] == "RESULT_NOT_EXPORTABLE"
    print("PASS snapshot, task idempotency, full attendance, dashboard and draft export restriction")


if __name__ == "__main__":
    run()
