"""
Monitor SDK — Python
Lightweight client for sending heartbeats, events, and metrics.

Usage:
    1. Copy this file into your project
    2. Set env vars: MONITOR_API_URL, MONITOR_API_KEY, MONITOR_SERVICE_ID
    3. Call heartbeat(), event(), metric() at key points

    from monitor_client import heartbeat, event, metric

    heartbeat(status="up", message="processed 5 emails", latency_ms=230)
    event("warning", "Claude rate limited", detail="429 Too Many Requests")
    metric("emails_processed", 5)
"""
import os
import logging
import httpx

MONITOR_URL = os.environ.get("MONITOR_API_URL", "")
MONITOR_KEY = os.environ.get("MONITOR_API_KEY", "")
SERVICE_ID = os.environ.get("MONITOR_SERVICE_ID", "")

_log = logging.getLogger("monitor")

def _headers():
    return {
        "apikey": MONITOR_KEY,
        "Authorization": f"Bearer {MONITOR_KEY}",
        "Content-Type": "application/json",
        "Prefer": "return=minimal",
    }

def heartbeat(status="up", message="", latency_ms=0, metadata=None):
    """Send a heartbeat ping. Call after each cycle/request."""
    if not MONITOR_URL or not SERVICE_ID:
        return
    try:
        httpx.post(
            f"{MONITOR_URL}/rest/v1/heartbeats",
            headers=_headers(),
            timeout=5,
            json={
                "service_id": SERVICE_ID,
                "status": status,
                "message": str(message)[:500],
                "latency_ms": latency_ms,
                "metadata": metadata or {},
            },
        )
    except Exception as e:
        _log.warning(f"Monitor heartbeat failed: {e}")

def event(level, title, detail="", metadata=None):
    """Log a significant event. Levels: info, warning, error, critical."""
    if not MONITOR_URL or not SERVICE_ID:
        return
    try:
        httpx.post(
            f"{MONITOR_URL}/rest/v1/events",
            headers=_headers(),
            timeout=5,
            json={
                "service_id": SERVICE_ID,
                "level": level,
                "title": str(title)[:500],
                "detail": str(detail)[:2000] if detail else "",
                "metadata": metadata or {},
            },
        )
    except Exception as e:
        _log.warning(f"Monitor event failed: {e}")

def metric(name, value, tags=None):
    """Record a numeric metric. Tags are optional dimensions."""
    if not MONITOR_URL or not SERVICE_ID:
        return
    try:
        httpx.post(
            f"{MONITOR_URL}/rest/v1/metrics",
            headers=_headers(),
            timeout=5,
            json={
                "service_id": SERVICE_ID,
                "name": name,
                "value": value,
                "tags": tags or {},
            },
        )
    except Exception as e:
        _log.warning(f"Monitor metric failed: {e}")
