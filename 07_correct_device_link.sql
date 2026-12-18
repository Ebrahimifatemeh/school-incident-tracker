-- In the fictional sample, LT-102 was linked to incident 1 in error.
-- Run the demo on a database loaded with 01_schema.sql and 02_seed.sql.
BEGIN;

DELETE FROM incident_devices AS link
USING devices AS device
WHERE link.incident_id = 1
  AND link.device_id = device.device_id
  AND device.asset_tag = 'LT-102'
RETURNING link.incident_id, device.asset_tag AS unlinked_device;

-- Show that the incident and device remain, but their link is gone.
SELECT incident.incident_id, device.asset_tag,
       EXISTS (
           SELECT 1 FROM incident_devices AS link
           WHERE link.incident_id = incident.incident_id
             AND link.device_id = device.device_id
       ) AS still_linked
FROM incidents AS incident
CROSS JOIN devices AS device
WHERE incident.incident_id = 1 AND device.asset_tag = 'LT-102';

-- Preserve the sample for repeat demonstrations.
ROLLBACK;
