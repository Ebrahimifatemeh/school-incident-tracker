BEGIN;

CREATE TABLE staff (
    staff_id integer GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    full_name text NOT NULL,
    email text NOT NULL UNIQUE
);

CREATE TABLE devices (
    device_id integer GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    asset_tag text NOT NULL UNIQUE,
    device_type text NOT NULL,
    location text NOT NULL
);

CREATE TABLE incident_types (
    type_id integer GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    name text NOT NULL UNIQUE
);

CREATE TABLE incidents (
    incident_id integer GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    type_id integer NOT NULL REFERENCES incident_types,
    reported_by integer NOT NULL REFERENCES staff,
    assigned_to integer REFERENCES staff,
    title text NOT NULL CHECK (btrim(title) <> ''),
    severity smallint NOT NULL CHECK (severity BETWEEN 1 AND 4),
    reported_at timestamptz NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE incident_devices (
    incident_id integer REFERENCES incidents,
    device_id integer REFERENCES devices,
    PRIMARY KEY (incident_id, device_id)
);

CREATE TABLE incident_history (
    event_id bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    incident_id integer NOT NULL REFERENCES incidents,
    changed_by integer NOT NULL REFERENCES staff,
    status text NOT NULL CHECK (status IN ('open', 'investigating', 'resolved')),
    note text NOT NULL CHECK (btrim(note) <> ''),
    changed_at timestamptz NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE INDEX incident_history_latest_idx ON incident_history (incident_id, event_id DESC);

-- Status is derived from the latest event so there is only one source of truth.
-- An incident starts open at reporting time, even before its first history entry.
CREATE VIEW incident_current AS
SELECT i.*, COALESCE(h.status, 'open') AS status,
       CASE WHEN h.status = 'resolved' THEN h.changed_at END AS resolved_at
FROM incidents AS i
LEFT JOIN LATERAL (
    SELECT status, changed_at
    FROM incident_history AS h
    WHERE h.incident_id = i.incident_id
    ORDER BY h.event_id DESC
    LIMIT 1
) AS h ON true;

COMMIT;
