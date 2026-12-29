import os
from fastapi import FastAPI
from fastapi.responses import PlainTextResponse

SERVICE_NAME = "alert-router"
DOMAIN = "platform-health-ops"
APP_VERSION = os.getenv("APP_VERSION", "1.0.0")
ENVIRONMENT = os.getenv("ENVIRONMENT", "dev")
REQUEST_COUNT = 0

app = FastAPI(title=f"{SERVICE_NAME} API", description="Severity-based alert routing to Email/Teams/Action Groups", version=APP_VERSION)


@app.get("/healthz")
def healthz():
    return {"status": "ok", "service": SERVICE_NAME, "domain": DOMAIN, "environment": ENVIRONMENT}


@app.get("/readyz")
def readyz():
    return {"status": "ready", "service": SERVICE_NAME, "version": APP_VERSION}


@app.get("/api/v1/info")
def info():
    global REQUEST_COUNT
    REQUEST_COUNT += 1
    return {
        "service": SERVICE_NAME,
        "domain": DOMAIN,
        "description": "Severity-based alert routing to Email/Teams/Action Groups",
        "version": APP_VERSION,
        "environment": ENVIRONMENT,
    }


@app.get("/metrics", response_class=PlainTextResponse)
def metrics():
    return (
        f'service_info{{service="{SERVICE_NAME}",domain="{DOMAIN}",version="{APP_VERSION}",env="{ENVIRONMENT}"}} 1\n'
        f'http_requests_total{{service="{SERVICE_NAME}"}} {REQUEST_COUNT}\n'
    )
