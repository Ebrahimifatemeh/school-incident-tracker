-- Run against a fresh seed. Claim incident 5 and record the status change atomically.
BEGIN;
UPDATE incidents SET assigned_to = 2 WHERE incident_id = 5;
INSERT INTO incident_history (incident_id, changed_by, status, note)
VALUES (5, 2, 'investigating', 'Assigned to Sam for follow-up.');
COMMIT;

SELECT incident_id, assigned_to, status FROM incident_current WHERE incident_id = 5;

-- Simulate a failed reassignment with an invalid audit note.
-- Catch only the expected CHECK violation. PostgreSQL rolls back both writes
-- in the exception block before entering the handler.
DO $$
BEGIN
    UPDATE incidents SET assigned_to = 3 WHERE incident_id = 5;
    INSERT INTO incident_history (incident_id, changed_by, status, note)
    VALUES (5, 3, 'investigating', '');
    RAISE EXCEPTION 'Expected the blank note to be rejected';
EXCEPTION
    WHEN check_violation THEN
        RAISE NOTICE 'Blank note rejected. Reassignment rolled back.';
END;
$$;

SELECT incident_id, assigned_to, status FROM incident_current WHERE incident_id = 5;

DO $$
BEGIN
    IF NOT EXISTS (
        SELECT 1 FROM incident_current
        WHERE incident_id = 5 AND assigned_to = 2 AND status = 'investigating'
    ) THEN
        RAISE EXCEPTION 'Transaction verification failed';
    END IF;
END;
$$;
