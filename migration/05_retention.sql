-- ============================================================
-- Monitor PWA — Data retention (run manually or via pg_cron)
-- Keeps last 30 days of heartbeats/metrics, 90 days of events
-- ============================================================

-- To run periodically, enable pg_cron in Supabase and schedule:
--   SELECT cron.schedule('cleanup-heartbeats', '0 3 * * *', $$DELETE FROM heartbeats WHERE created_at < NOW() - INTERVAL '30 days'$$);
--   SELECT cron.schedule('cleanup-metrics',    '0 3 * * *', $$DELETE FROM metrics WHERE created_at < NOW() - INTERVAL '30 days'$$);
--   SELECT cron.schedule('cleanup-events',     '0 3 * * *', $$DELETE FROM events WHERE created_at < NOW() - INTERVAL '90 days'$$);

-- Manual cleanup:
DELETE FROM heartbeats WHERE created_at < NOW() - INTERVAL '30 days';
DELETE FROM metrics WHERE created_at < NOW() - INTERVAL '30 days';
DELETE FROM events WHERE created_at < NOW() - INTERVAL '90 days';
