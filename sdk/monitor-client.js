/**
 * Monitor SDK — JavaScript
 * Lightweight client for sending heartbeats, events, and metrics.
 *
 * Usage (browser or Node.js):
 *   1. Copy this file into your project
 *   2. Configure MONITOR_URL, MONITOR_KEY, SERVICE_ID below (or use env vars in Node)
 *   3. Call monitorHeartbeat(), monitorEvent(), monitorMetric()
 *
 *   monitorHeartbeat({ status: 'up', message: 'page loaded', latencyMs: 120 });
 *   monitorEvent('warning', 'API timeout', { detail: 'supabase took 15s' });
 *   monitorMetric('page_load_ms', 340);
 */

// Configure these — or override via globalThis / env vars
const MONITOR_URL = (typeof process !== 'undefined' && process.env?.MONITOR_API_URL) || '';
const MONITOR_KEY = (typeof process !== 'undefined' && process.env?.MONITOR_API_KEY) || '';
const SERVICE_ID = (typeof process !== 'undefined' && process.env?.MONITOR_SERVICE_ID) || '';

function _monitorPost(table, body) {
  if (!MONITOR_URL || !SERVICE_ID) return Promise.resolve();
  return fetch(`${MONITOR_URL}/rest/v1/${table}`, {
    method: 'POST',
    headers: {
      'apikey': MONITOR_KEY,
      'Authorization': `Bearer ${MONITOR_KEY}`,
      'Content-Type': 'application/json',
      'Prefer': 'return=minimal',
    },
    body: JSON.stringify({ service_id: SERVICE_ID, ...body }),
  }).catch(e => console.warn('Monitor post failed:', e));
}

function monitorHeartbeat({ status = 'up', message = '', latencyMs = 0, metadata = {} } = {}) {
  return _monitorPost('heartbeats', {
    status,
    message: String(message).slice(0, 500),
    latency_ms: latencyMs,
    metadata,
  });
}

function monitorEvent(level, title, { detail = '', metadata = {} } = {}) {
  return _monitorPost('events', {
    level,
    title: String(title).slice(0, 500),
    detail: detail ? String(detail).slice(0, 2000) : '',
    metadata,
  });
}

function monitorMetric(name, value, { tags = {} } = {}) {
  return _monitorPost('metrics', { name, value, tags });
}

// Export for Node.js / ES modules
if (typeof module !== 'undefined' && module.exports) {
  module.exports = { monitorHeartbeat, monitorEvent, monitorMetric };
}
