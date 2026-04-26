-- ============================================================
-- Monitor PWA — Schema
-- Run this in your dedicated monitoring Supabase project
-- ============================================================

-- Services registry
CREATE TABLE services (
    id TEXT PRIMARY KEY,
    app TEXT NOT NULL,
    label TEXT NOT NULL,
    type TEXT NOT NULL CHECK (type IN ('daemon','web','cron','api','worker')),
    expected_interval_s INTEGER,
    uptime_kuma_push_url TEXT,
    created_at TIMESTAMPTZ DEFAULT NOW()
);

-- Heartbeats
CREATE TABLE heartbeats (
    id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    service_id TEXT NOT NULL REFERENCES services(id),
    status TEXT NOT NULL DEFAULT 'up' CHECK (status IN ('up','degraded','error')),
    message TEXT,
    latency_ms INTEGER,
    metadata JSONB DEFAULT '{}',
    created_at TIMESTAMPTZ DEFAULT NOW()
);
CREATE INDEX idx_hb_service_created ON heartbeats(service_id, created_at DESC);

-- Events
CREATE TABLE events (
    id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    service_id TEXT NOT NULL REFERENCES services(id),
    level TEXT NOT NULL CHECK (level IN ('info','warning','error','critical')),
    title TEXT NOT NULL,
    detail TEXT,
    metadata JSONB DEFAULT '{}',
    created_at TIMESTAMPTZ DEFAULT NOW()
);
CREATE INDEX idx_ev_service_created ON events(service_id, created_at DESC);
CREATE INDEX idx_ev_level ON events(level);

-- Metrics
CREATE TABLE metrics (
    id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    service_id TEXT NOT NULL REFERENCES services(id),
    name TEXT NOT NULL,
    value NUMERIC NOT NULL,
    tags JSONB DEFAULT '{}',
    created_at TIMESTAMPTZ DEFAULT NOW()
);
CREATE INDEX idx_met_service_name ON metrics(service_id, name, created_at DESC);

-- Derived status view
CREATE VIEW service_status AS
SELECT
    s.*,
    h.status AS last_status,
    h.message AS last_message,
    h.latency_ms AS last_latency_ms,
    h.created_at AS last_heartbeat_at,
    EXTRACT(EPOCH FROM (NOW() - h.created_at)) AS seconds_since_heartbeat,
    CASE
        WHEN h.created_at IS NULL THEN 'unknown'
        WHEN s.expected_interval_s IS NOT NULL
             AND EXTRACT(EPOCH FROM (NOW() - h.created_at)) > s.expected_interval_s * 2 THEN 'down'
        WHEN h.status = 'error' THEN 'error'
        WHEN h.status = 'degraded' THEN 'degraded'
        ELSE 'healthy'
    END AS computed_status
FROM services s
LEFT JOIN LATERAL (
    SELECT * FROM heartbeats
    WHERE service_id = s.id
    ORDER BY created_at DESC LIMIT 1
) h ON true;
