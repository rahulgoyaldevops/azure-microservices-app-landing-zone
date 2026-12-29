import os
import time
from pathlib import Path
import urllib.request
import yaml
from fastapi import FastAPI
from fastapi.responses import PlainTextResponse

SERVICE_NAME = "healthcheck-aggregator"
APP_VERSION = os.getenv("APP_VERSION", "1.0.0")
ENVIRONMENT = os.getenv("ENVIRONMENT", "dev")
CATALOG_PATH = Path(os.getenv("CATALOG_PATH", "/app/services-catalog.yaml"))
REQUEST_COUNT = 0

app = FastAPI(title="Platform Healthcheck Aggregator", version=APP_VERSION)


def _load_targets():
    if not CATALOG_PATH.exists():
        return []
    data = yaml.safe_load(CATALOG_PATH.read_text(encoding="utf-8")) or {}
    return [s for s in data.get("services", []) if s.get("name") != SERVICE_NAME]


@app.get("/healthz")
def healthz():
    return {"status": "ok", "service": SERVICE_NAME, "environment": ENVIRONMENT}


@app.get("/readyz")
def readyz():
    return {"status": "ready", "service": SERVICE_NAME, "targets_loaded": len(_load_targets())}


@app.get("/api/v1/status")
def cluster_health_status():
    global REQUEST_COUNT
    REQUEST_COUNT += 1
    results = []
    healthy = 0
    for svc in _load_targets():
        svc_name = svc["name"]
        port = svc.get("port", 8080)
        url = f"http://{svc_name}.{ENVIRONMENT}.svc.cluster.local:{port}/healthz"
        started = time.perf_counter()
        try:
            with urllib.request.urlopen(url, timeout=2) as resp:
                ok = 200 <= resp.status < 300
                code = resp.status
        except Exception:
            ok = False
            code = 0
        latency_ms = round((time.perf_counter() - started) * 1000, 2)
        if ok:
            healthy += 1
        results.append({
            "service": svc_name,
            "domain": svc.get("domain"),
            "healthy": ok,
            "http_status": code,
            "latency_ms": latency_ms,
        })
    total = len(results)
    return {
        "environment": ENVIRONMENT,
        "total_services": total,
        "healthy_services": healthy,
        "unhealthy_services": total - healthy,
        "overall_status": "healthy" if total > 0 and healthy == total else "degraded",
        "services": results,
    }


@app.get("/metrics", response_class=PlainTextResponse)
def metrics():
    return (
        f'service_info{{service="{SERVICE_NAME}",version="{APP_VERSION}",env="{ENVIRONMENT}"}} 1\n'
        f'healthcheck_requests_total{{service="{SERVICE_NAME}"}} {REQUEST_COUNT}\n'
    )
