-- ============================================================
-- Monitor PWA — Seed: finanzas-pwa services
-- ============================================================

INSERT INTO services (id, app, label, type, expected_interval_s) VALUES
    ('finanzas-email-processor', 'finanzas-pwa', 'Email Processor', 'daemon', 120),
    ('finanzas-web', 'finanzas-pwa', 'Web App', 'web', NULL);
