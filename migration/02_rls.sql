-- ============================================================
-- Monitor PWA — RLS Policies
-- ============================================================

ALTER TABLE services ENABLE ROW LEVEL SECURITY;
ALTER TABLE heartbeats ENABLE ROW LEVEL SECURITY;
ALTER TABLE events ENABLE ROW LEVEL SECURITY;
ALTER TABLE metrics ENABLE ROW LEVEL SECURITY;

-- Read: anyone with anon key (dashboard)
CREATE POLICY "Allow public read" ON services FOR SELECT USING (true);
CREATE POLICY "Allow public read" ON heartbeats FOR SELECT USING (true);
CREATE POLICY "Allow public read" ON events FOR SELECT USING (true);
CREATE POLICY "Allow public read" ON metrics FOR SELECT USING (true);

-- Write: anyone with anon key (SDKs from services)
CREATE POLICY "Allow public insert" ON heartbeats FOR INSERT WITH CHECK (true);
CREATE POLICY "Allow public insert" ON events FOR INSERT WITH CHECK (true);
CREATE POLICY "Allow public insert" ON metrics FOR INSERT WITH CHECK (true);

-- Services managed manually or via service_role key
CREATE POLICY "Allow public insert" ON services FOR INSERT WITH CHECK (true);
CREATE POLICY "Allow public update" ON services FOR UPDATE USING (true) WITH CHECK (true);
