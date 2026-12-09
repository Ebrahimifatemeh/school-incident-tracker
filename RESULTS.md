# PostgreSQL verification results

The project was tested from scratch on PostgreSQL 18.7 in an isolated database with fictional records. The complete command output is in [verified-output.txt](verified-output.txt).

| Requirement | Observed result |
|---|---|
| Schema and sample data | All six tables, the current-status view, and the seed loaded successfully. |
| Basic reports | The active queue initially returned incidents 2, 1, and 5 in severity order. The device report returned LT-101 and LT-102 for incident 1. |
| Advanced reports | Resolved phishing and account-activity cases averaged 1 and 2 hours respectively. Sam ranked first with two active incidents before the transaction demo. |
| Transactions | Incident 5 was assigned to Sam and marked investigating. An attempted reassignment with a blank history note rolled back, preserving both the assignment and status. |
| Indexing | The sequential scan and sort took 1.202 ms. The index scan took 0.036 ms. Both returned 124 rows. |
| Backup and recovery | The custom-format backup restored into a new database. All six tables and all four reporting outputs matched the source. |

## Index benchmark

The same assignee and date filter ran twice against 50,005 incidents, including 50,000 benchmark records. The second run used the composite index on `(assigned_to, reported_at DESC)`. The first plan touched 468 shared buffers. The second recorded 121 shared buffer hits and 2 reads. These timings come from one controlled run on this Mac and will vary with the machine and cache state. The benchmark transaction was rolled back.
