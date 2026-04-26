-- ============================================================
-- Monitor PWA — Realtime
-- ============================================================

ALTER PUBLICATION supabase_realtime ADD TABLE services;
ALTER PUBLICATION supabase_realtime ADD TABLE heartbeats;
ALTER PUBLICATION supabase_realtime ADD TABLE events;

ALTER TABLE services REPLICA IDENTITY FULL;
ALTER TABLE heartbeats REPLICA IDENTITY FULL;
ALTER TABLE events REPLICA IDENTITY FULL;
