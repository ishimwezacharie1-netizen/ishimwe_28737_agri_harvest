# SQL Trace and TKPROF Summary

Trace identifier: `AGRI_PHASE6`

Trace file:
`C:\app\3\product\21c\diag\rdbms\xe\xe\trace\xe_ora_32220_AGRI_PHASE6.trc`

TKPROF report:
[tkprof_agri_phase6.txt](tkprof_agri_phase6.txt)

## Traced statements

### Normal view count

- User SQL: `SELECT /* AGRI_TEST_NORMAL */ COUNT(*) FROM vw_harvest_detail`
- Result: `13,130`
- Fetch: 1 row
- Query consistent reads: 40
- CPU and elapsed time: 0.00 seconds

### Filtered area/crop aggregation

- User SQL: `SELECT /* AGRI_TEST_FILTERED */ ... GROUP BY area_name,crop_name`
- Result: 598 grouped rows
- Parse CPU/elapsed: 0.02/0.02 seconds
- Fetch CPU/elapsed: 0.00/0.00 seconds
- Consistent reads: 83
- Physical reads: 0

## Conclusion

The trace shows no physical reads for either application query. The normal
count completes with 40 consistent reads, while the grouped query processes
13,130 observation rows and returns 598 area/crop groups with 83 consistent
reads. The very small elapsed times indicate the sample is CPU/index efficient
for this local lab data set.
