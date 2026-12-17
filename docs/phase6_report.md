# Phase VI Report

## Holiday and Weekday Rule

`FN_CHANGE_ALLOWED` returns `N` for Monday through Friday and for a date stored in `HOLIDAYS`; it returns `Y` only for a non-holiday weekend. The database uses date values rather than formatted date strings, so month-end and year-end comparisons do not depend on string formatting. Keep the table populated with the upcoming public-holiday dates.

## Triggers

Simple row triggers protect `AREA`, `CROP` and `SEASON`. The compound trigger protects `HARVEST_OBSERVATION`; its statement section identifies the operation and its row section enforces the rule and audits each affected row. This avoids stacking simple and compound triggers on the same table.

## Auditing Denied Changes

`PR_LOG_AUDIT` uses `PRAGMA AUTONOMOUS_TRANSACTION`, so a denied attempt is committed to `AUDIT_LOG` independently of the user's transaction rollback. Audit every attempt with session user, timestamp, table, operation, result and message.

## Access Control

Use the PDB administrator only for setup. Create a restricted application account with only the required SELECT and EXECUTE privileges; do not grant DBA to the dashboard user. Capture the denied-access test after implementing that account.

## SQL Injection

The dashboard uses fixed SELECT statements and applies the selected crop and area filters in pandas; it does not concatenate user input into SQL. Test an injection-like filter value and verify it is handled as data, not executable SQL.

## Testing

Function test examples: `2026-12-18` is a weekday and should return `N`; `2026-12-19` is a non-holiday weekend and should return `Y`. Add a test holiday date and verify it returns `N`. Record actual trigger errors and corresponding audit rows; do not claim a test passed until its output is captured.

## Performance and Feedback

Run SQL Trace and TKPROF for two documented transactions, compare parse, execute and fetch statistics, and record a conclusion based on the actual output. Complete this section with screenshots and your own feedback after testing in the PDB.
