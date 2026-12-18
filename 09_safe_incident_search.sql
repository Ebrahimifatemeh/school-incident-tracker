-- The statement defines the SQL separately from the search value.
-- Use ordinary text with an apostrophe to demonstrate literal matching.
PREPARE school_incident_search (text) AS
SELECT incident_id, title, severity, status
FROM incident_current
WHERE strpos(lower(title), lower($1)) > 0
ORDER BY severity DESC, incident_id;

-- Expected on the sample data: incident IDs 2 and 5.
EXECUTE school_incident_search('missing');

-- Expected: zero rows. The apostrophe is part of the search text.
EXECUTE school_incident_search('teacher''s laptop');

DEALLOCATE school_incident_search;
