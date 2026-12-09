#!/usr/bin/env bash
set -euo pipefail

source_db=${1:-school_incidents}
restore_db=${2:-school_incidents_restored}
backup_file=${3:-school_incidents.dump}

for db in "$source_db" "$restore_db"; do
    if [[ ! "$db" =~ ^[a-z_][a-z0-9_]*$ || ${#db} -gt 63 ]]; then
        echo "Use simple lowercase PostgreSQL database names." >&2
        exit 1
    fi
done

if [[ "$source_db" == "$restore_db" || -e "$backup_file" ]]; then
    echo "Use a separate restore database and a new backup filename." >&2
    exit 1
fi

pg_dump --format=custom --file="$backup_file" --dbname="$source_db"
createdb -- "$restore_db"
pg_restore --exit-on-error --single-transaction --no-owner --no-privileges \
    --dbname="$restore_db" -- "$backup_file"

# Compare the complete row contents of all six project tables.
snapshot() {
    local db=$1 table
    for table in staff devices incident_types incidents incident_devices incident_history; do
        psql -XAt -v ON_ERROR_STOP=1 --dbname="$db" \
            --command="SELECT to_jsonb(t) FROM public.$table AS t ORDER BY to_jsonb(t);"
    done
}

source_snapshot=$(snapshot "$source_db")
restore_snapshot=$(snapshot "$restore_db")
if [[ "$source_snapshot" != "$restore_snapshot" ]]; then
    echo "Verification failed. Table contents differ." >&2
    exit 1
fi
echo "Restore verified. All six tables match the source."
