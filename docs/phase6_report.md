# Phase VI Report

## Holiday and Weekday Rule

`FN_CHANGE_ALLOWED` returns `N` for Monday through Friday and for a date stored in `HOLIDAYS`; it returns `Y` only for a non-holiday weekend. The database uses date values rather than formatted date strings, so month-end and year-end comparisons do not depend on string formatting. Keep the table populated with the upcoming public-holiday dates.

## Triggers

Simple row triggers protect `AREA`, `CROP` and `SEASON`. The compound trigger protects `HARVEST_OBSERVATION`; its statement section identifies the operation and its row section enforces the rule and audits each affected row. This avoids stacking simple and compound triggers on the same table.

## Auditing Denied Changes

`PR_LOG_AUDIT` uses `PRAGMA AUTONOMOUS_TRANSACTION`, so a denied attempt is committed to `AUDIT_LOG` independently of the user's transaction rollback. Audit every attempt with session user, timestamp, table, operation, result and message.

## Access Control

Use the PDB administrator only for setup. Create a restricted application account with only the required SELECT and EXECUTE privileges; do not grant DBA to the dashboard user. Capture the denied-access test after implementing that account.

Use [the restricted-role setup](../../database/security/01_create_restricted_user.sql)
and [the denied-access test](../../database/security/02_restricted_access_test.sql).
The setup grants `CREATE SESSION` and read access only to the three dashboard
views. Direct inserts or deletes outside those views must return `ORA-01031`.

## SQL Injection

The dashboard uses fixed SELECT statements and applies the selected crop and area filters in pandas; it does not concatenate user input into SQL. Test an injection-like filter value and verify it is handled as data, not executable SQL.

Run [the bind-variable injection test](../../queries/sql_injection_test.sql).
The malicious filter text must produce zero matches, while the separate
`all_rows` query proves the table is populated.

## Testing

Function test examples: `2026-12-18` is a weekday and should return `N`; `2026-12-19` is a non-holiday weekend and should return `Y`. Add a test holiday date and verify it returns `N`. Record actual trigger errors and corresponding audit rows; do not claim a test passed until its output is captured.

Runtime verification results:

- Restricted user `AGRI_APP` read `13,130` rows through
  `VW_HARVEST_DETAIL`.
- Direct `AREA` and `AUDIT_LOG` writes were denied.
- Bind-variable injection text returned `0` matching rows against `13,130`
  total rows.
- SQL Trace captured `AGRI_TEST_NORMAL` and `AGRI_TEST_FILTERED`.
- TKPROF recorded the filtered aggregation with 598 fetched rows, 83
  consistent reads, and 0.02 seconds total parse-plus-fetch elapsed time.

## Performance and Feedback

Run SQL Trace and TKPROF for two documented transactions, compare parse, execute and fetch statistics, and record a conclusion based on the actual output. Complete this section with screenshots and your own feedback after testing in the PDB.

Use [the trace setup](../../database/performance/01_trace_setup.sql) and
[the TKPROF guide](../../database/performance/02_tkprof_guide.md). Record the
trace directory, TKPROF report, two traced statements, and a short performance
conclusion.
