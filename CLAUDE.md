# CLAUDE.md

## Project Overview

"Monitor" — a standalone observability PWA for monitoring the health of all personal apps and services. Receives heartbeats, events, and metrics from any integrated application via a lightweight SDK pattern.

## Architecture

**Single-file vanilla app** — the entire application lives in `index.html` (HTML + CSS + JS, no build step). Same stack as finanzas-pwa.

- `index.html` — all markup, styles, and application logic
- `sw.js` — service worker for offline caching
- `manifest.json` — PWA manifest
- `config.js` — Supabase URL/key (injected by Netlify at build time)
- `migration/` — SQL migrations for the monitoring Supabase project
- `sdk/` — integration SDKs (Python, JavaScript)

### Backend

Dedicated Supabase project (separate from any monitored app). Tables:

- `services` — registry of monitored services (grouped by `app`)
- `heartbeats` — push pings from services (status, message, latency)
- `events` — significant events (info/warning/error/critical)
- `metrics` — arbitrary numeric metrics with tags
- `service_status` — view that computes current health from latest heartbeat

### External

- Uptime Kuma on Railway for HTTP checks, push monitors, Telegram alerts, and status page

## Development

```bash
npx serve .
# or
python3 -m http.server 8000
```

Bump `CACHE_NAME` in `sw.js` on changes.

## SDK Integration Pattern

Any app integrates by:
1. Registering service in `services` table
2. Copying `sdk/monitor_client.py` (or `.js`) into the project
3. Setting 3 env vars: `MONITOR_API_URL`, `MONITOR_API_KEY`, `MONITOR_SERVICE_ID`
4. Calling `heartbeat()`, `event()`, `metric()` at key points

## Conventions

- Same CSS patterns as finanzas-pwa (dark theme, `.bc`, `.ti`, etc.)
- Mobile-first, max-width 430px
- Spanish UI
