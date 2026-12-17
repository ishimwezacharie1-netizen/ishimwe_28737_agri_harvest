# SQL Trace and TKPROF Evidence

Run [01_trace_setup.sql](01_trace_setup.sql) in SQL Developer or SQL*Plus while
connected to the PDB.

Find the trace file:

```sql
SELECT value AS trace_directory
FROM v$diag_info
WHERE name = 'Diag Trace';
```

On Windows, convert the trace file with TKPROF:

```powershell
& "C:\app\3\product\21c\dbhomeXE\bin\tkprof.exe" "<trace-file.trc>" "<report.txt>" explain=zacharie_admin/zacharie@i_28737_zacharie_agri_harvest sort=(prscpu,fchela,exeela)
```

Capture screenshots of:

- the SQL Trace setup and traced query result;
- the trace directory query;
- the TKPROF summary;
- the most expensive traced query;
- a short written conclusion comparing CPU time, elapsed time, rows processed,
  fetches and parse/execute counts.
