BEGIN;

INSERT INTO staff (full_name, email) VALUES
    ('Jordan Lee', 'jordan@school.example'),
    ('Sam Rivera', 'sam@school.example'),
    ('Taylor Chen', 'taylor@school.example');

INSERT INTO devices (asset_tag, device_type, location) VALUES
    ('LT-101', 'Laptop', 'Room 101'),
    ('LT-102', 'Laptop', 'Room 101'),
    ('WS-201', 'Desktop', 'Library'),
    ('TAB-301', 'Tablet', 'Media room');

INSERT INTO incident_types (name) VALUES
    ('Reported phishing email'), ('Missing device'), ('Unexpected account activity');

INSERT INTO incidents (type_id, reported_by, assigned_to, title, severity, reported_at) VALUES
    (1, 1, 2, 'Suspicious email reported by two staff members', 3, '2026-11-02 09:00+00'),
    (2, 3, 2, 'School tablet reported missing', 4, '2026-11-03 13:30+00'),
    (3, 1, 3, 'Staff member reports unfamiliar sign-in notification', 2, '2026-11-04 12:00+00'),
    (1, 3, 2, 'Suspicious message sent to library mailbox', 2, '2026-11-05 15:00+00'),
    (2, 1, NULL, 'Classroom laptop missing at inventory check', 3, '2026-11-06 10:00+00');

INSERT INTO incident_devices (incident_id, device_id) VALUES
    (1, 1), (1, 2), (2, 4), (3, 1), (4, 3), (5, 2);

INSERT INTO incident_history (incident_id, changed_by, status, note, changed_at) VALUES
    (1, 2, 'investigating', 'Reviewed the staff reports.', '2026-11-02 10:00+00'),
    (2, 2, 'investigating', 'Checked equipment sign-out records.', '2026-11-03 14:00+00'),
    (3, 3, 'resolved', 'Confirmed the sign-in with the account owner.', '2026-11-04 14:00+00'),
    (4, 2, 'resolved', 'Reviewed the report and informed library staff.', '2026-11-05 16:00+00');

COMMIT;
