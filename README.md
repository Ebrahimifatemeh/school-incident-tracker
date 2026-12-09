# School Network Cybersecurity Incident Tracking System

This PostgreSQL project models how a school IT team records cybersecurity incidents, links them to school devices, assigns them to staff, and tracks their status. All sample records are fictional.

## Run the project

Use a PostgreSQL server and its command-line tools. The configured database role needs permission to create databases for the steps below. Run the commands from the project folder. If required, configure the connection using PostgreSQL's standard environment variables, such as `PGHOST`, `PGPORT`, and `PGUSER`.

```bash
createdb school_incidents
psql -X -v ON_ERROR_STOP=1 -d school_incidents -f 01_schema.sql
psql -X -v ON_ERROR_STOP=1 -d school_incidents -f 02_seed.sql
psql -X -v ON_ERROR_STOP=1 -d school_incidents -f 03_queries.sql
psql -X -v ON_ERROR_STOP=1 -d school_incidents -f 04_transactions.sql
psql -X -v ON_ERROR_STOP=1 -d school_incidents -f 05_indexes.sql
bash 06_backup_restore.sh
```

Run the schema, seed, and transaction demo once per fresh database. Use a new restore database name and backup filename for each repeat of the backup demo.

## ER diagram

```mermaid
erDiagram
    STAFF ||--o{ INCIDENTS : reports
    STAFF o|--o{ INCIDENTS : assigned_to
    STAFF ||--o{ INCIDENT_HISTORY : records
    INCIDENT_TYPES ||--o{ INCIDENTS : categorizes
    INCIDENTS ||--o{ INCIDENT_HISTORY : has
    INCIDENTS ||--o{ INCIDENT_DEVICES : affects
    DEVICES ||--o{ INCIDENT_DEVICES : linked_through

    STAFF {
        integer staff_id PK
        text full_name
        text email UK
    }
    DEVICES {
        integer device_id PK
        text asset_tag UK
        text device_type
        text location
    }
    INCIDENT_TYPES {
        integer type_id PK
        text name UK
    }
    INCIDENTS {
        integer incident_id PK
        integer type_id FK
        integer reported_by FK
        integer assigned_to FK
        text title
        smallint severity
        timestamptz reported_at
    }
    INCIDENT_DEVICES {
        integer incident_id PK, FK
        integer device_id PK, FK
    }
    INCIDENT_HISTORY {
        bigint event_id PK
        integer incident_id FK
        integer changed_by FK
        text status
        text note
        timestamptz changed_at
    }
```

## Normalization and business rules

The six tables are in third normal form under the project's business rules. Columns hold individual values and each table describes one entity, relationship, or event. Staff contact details, device details, and incident type names appear once in their own tables. The composite key in `incident_devices` prevents duplicate links without limiting how many devices can be linked to an incident. History stores individual status changes, and the `incident_current` view derives the current status from the last recorded event. Incidents with no status events start open.

Every incident has a category and a reporter. An assignee is optional. Severity ranges from 1 (low) to 4 (critical). Status can be open, investigating, or resolved.

## Demonstration

1. Run the report queries on the fresh seed. The active incident queue should contain incidents 2, 1, and 5 in that order. The resolution report should show one resolved phishing incident (1 hour) and one resolved account activity incident (2 hours).
2. Run the transaction script. Incident 5 should be assigned to staff member 2 and move to investigating. The second attempt should reject a blank history note and leave staff member 2 assigned.
3. Run the index benchmark. Compare scan type, buffer usage, and execution time for the same query before and after the index. Exact plans and timings depend on PostgreSQL and the machine. The script rolls back its temporary rows and index. PostgreSQL identity values can still have gaps after rollback.
4. Run the backup script while the source database is idle. It creates a PostgreSQL custom-format dump, restores it into a separate database, and compares all six tables. Verify that the restored reports also run with `psql -X -v ON_ERROR_STOP=1 -d school_incidents_restored -f 03_queries.sql`.

## Backup and recovery strategy

Keep dated custom-format dumps separate from the database server. In production, restrict access because incident records can contain sensitive information. Periodically restore a dump into an isolated database and verify that the tables and reporting queries return the expected data. For this project, keep the generated dump local and submit the source files, scripts, and README in the same GitHub or GitLab repository.

## Verification and defense materials

See [RESULTS.md](RESULTS.md) for the PostgreSQL 18.7 test results, [verified-output.txt](verified-output.txt) for the actual query plans and restore confirmation, and [DEFENSE.md](DEFENSE.md) for the timed pitch, presentation slide content, live demo, and Q&A.
