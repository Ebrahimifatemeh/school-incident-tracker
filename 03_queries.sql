-- Basic: incidents awaiting closure, ordered by severity and age.
SELECT i.incident_id, i.title, i.severity, i.status, s.full_name AS assignee
FROM incident_current AS i
LEFT JOIN staff AS s ON s.staff_id = i.assigned_to
WHERE i.status <> 'resolved'
ORDER BY i.severity DESC, i.reported_at, i.incident_id;

-- Basic: all assets linked to incident 1.
SELECT d.asset_tag, d.device_type, d.location
FROM incident_devices AS link
JOIN devices AS d USING (device_id)
WHERE link.incident_id = 1
ORDER BY d.asset_tag;

-- Advanced: incident counts and mean time to resolution by category.
SELECT t.name, COUNT(i.incident_id) AS total,
       COUNT(i.resolved_at) AS resolved,
       ROUND(AVG(EXTRACT(EPOCH FROM (i.resolved_at - i.reported_at)) / 3600), 2)
           AS mean_resolution_hours
FROM incident_types AS t
LEFT JOIN incident_current AS i USING (type_id)
GROUP BY t.type_id, t.name
ORDER BY total DESC, t.name;

-- Advanced: rank staff by active incident load, including staff with no active cases.
WITH workload AS (
    SELECT s.staff_id, s.full_name, COUNT(i.incident_id) AS active_incidents
    FROM staff AS s
    LEFT JOIN incident_current AS i
        ON i.assigned_to = s.staff_id AND i.status <> 'resolved'
    GROUP BY s.staff_id, s.full_name
)
SELECT full_name, active_incidents,
       DENSE_RANK() OVER (ORDER BY active_incidents DESC) AS workload_rank
FROM workload
ORDER BY workload_rank, full_name;
