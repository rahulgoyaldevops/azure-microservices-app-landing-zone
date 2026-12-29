import importlib.util
from pathlib import Path
from fastapi.testclient import TestClient

_app_path = Path(__file__).resolve().parents[1] / "app" / "main.py"
_spec = importlib.util.spec_from_file_location("healthcheck_main", _app_path)
_mod = importlib.util.module_from_spec(_spec)
_spec.loader.exec_module(_mod)
client = TestClient(_mod.app)


def test_healthz():
    resp = client.get("/healthz")
    assert resp.status_code == 200
    assert resp.json()["status"] == "ok"


def test_readyz():
    resp = client.get("/readyz")
    assert resp.status_code == 200
    assert resp.json()["status"] == "ready"


def test_metrics():
    resp = client.get("/metrics")
    assert resp.status_code == 200
    assert "healthcheck_requests_total" in resp.text
