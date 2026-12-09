-- Run on the seeded project database. Roll back the benchmark rows and index.
-- Compare the scan types and buffers for the underlying assignee/date filter.
BEGIN;

INSERT INTO incidents (type_id, reported_by, assigned_to, title, severity, reported_at)
SELECT 1, 1, CASE WHEN g % 250 = 0 THEN 2 END, 'Benchmark incident ' || g,
       1, TIMESTAMPTZ '2026-01-01 00:00+00' + g * INTERVAL '1 minute'
FROM generate_series(1, 50000) AS series(g);

ANALYZE incidents;

EXPLAIN (ANALYZE, BUFFERS)
SELECT incident_id, title, reported_at
FROM incidents
WHERE assigned_to = 2 AND reported_at >= TIMESTAMPTZ '2026-01-15 00:00+00'
ORDER BY reported_at DESC;

CREATE INDEX incidents_assignee_reported_idx ON incidents (assigned_to, reported_at DESC);

EXPLAIN (ANALYZE, BUFFERS)
SELECT incident_id, title, reported_at
FROM incidents
WHERE assigned_to = 2 AND reported_at >= TIMESTAMPTZ '2026-01-15 00:00+00'
ORDER BY reported_at DESC;

ROLLBACK;
