# Additional lab workflows

These examples use the existing incident tracker schema and fictional sample data. Load the schema and sample data first.

| File | What it demonstrates |
|---|---|
| `07_correct_device_link.sql` | Removes an incorrect link between incident 1 and LT-102 while keeping both records. Run the DELETE through its RETURNING clause first to show the removed link. Run the SELECT to show `still_linked = false`, then run ROLLBACK to reset the sample. Use the same Query Tool tab for each step and run BEGIN before the DELETE. |
| `08_device_csv.psql` and `devices-import.csv` | Import two fictional devices through a staging table and export those rows in CSV format. Run from the project directory with `psql -X -d school_incidents -f 08_device_csv.psql`. The script prints the CSV and rolls back the imported rows. This example runs in psql because it uses the client-side copy command. |
| `09_safe_incident_search.sql` | A parameterized, case-insensitive literal search. Run the two EXECUTE statements one at a time in the same Query Tool tab after running PREPARE. Search for “missing” to find incidents 2 and 5, then search for “teacher’s laptop” to demonstrate that punctuation is treated as data. Run DEALLOCATE when done. |

To inspect the structure in `psql`, run `\d incident_devices` and `\d incident_history`. The first table shows the composite primary key and two foreign keys. The second table shows the status and nonblank-note checks.

## Security explanation for the defense

SQL injection occurs when a program constructs SQL text from raw input and the database interprets part of that input as SQL. In the incident search, the SQL statement is fixed and the search term is passed separately as a parameter. Use bound parameters through the database driver for all user input. In a deployed application, give its database role only the permissions it needs. The prepared search is the protection demonstration.
