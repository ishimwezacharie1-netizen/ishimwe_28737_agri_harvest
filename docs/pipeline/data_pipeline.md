# Data Pipeline

## End-to-End Flow

1. **Data source:** The Kaggle Crop Yield Prediction Dataset contains 28,242 source rows. The original CSV in `data/raw/yield_df.csv` is preserved.
2. **Data quality:** The source was checked for missing values and duplicate natural keys (`Area`, `Item`, `Year`). There were 15,112 duplicate-key rows.
3. **Logical design:** The data was normalized from UNF through 3NF. See [normalization](../design/normalization.md) and the [data dictionary](../design/data_dictionary.md). Add the final ERD link here before submission.
4. **Oracle database:** The PDB is `I_28737_ZACHARIE_AGRI_HARVEST` (service: `i_28737_zacharie_agri_harvest`). Data and index tablespaces are `AGRIHARV_DATA` and `AGRIHARV_IDX`; the temporary tablespace is `AGRIHARV_TEMP`.
5. **Staging:** The import-ready copy `data/processed/yield_df_import.csv` uses explicit staging headers. The original CSV remains unchanged in `data/raw`.
6. **Cleaning:** Text values are standardized, measurements converted, and duplicate natural keys removed. The cleaned dataset contains 13,130 observations.
7. **Loading and validation:** Parent tables are loaded before `HARVEST_OBSERVATION`. Final counts are 101 areas, 10 crops, 23 seasons, and 13,130 observations. The validation screenshot shows zero observations without an area, crop, or season.
8. **Database logic:** Procedures, functions, a package, and analytic queries provide data entry and yield analysis.
9. **Controls and audit:** Constraints, weekday/holiday triggers, and audit logging are implemented in the database. Capture runtime test results before claiming these controls passed; restricted-user access and SQL Trace/TKPROF evidence are still to be completed.
10. **Dashboard:** `innovation/app.py` reads the Oracle view using a fixed query and applies user-selected filters in pandas. Verify the live PDB connection during the demonstration; the code alone is not evidence of a successful live demo.

## Challenges

- The source CSV includes an unnamed index column and many duplicate area/crop/year keys.
- The source contains historical country-level crop observations, not live farm transactions.
- Oracle has no `ON UPDATE CASCADE`; key updates require a separate transaction and dependent-row updates.
- Shared lab restrictions prevent changing the CDB archive mode.

## Evidence Still to Capture

- Final ERD and the student-created Phase I business-process diagram.
- A successful cascade-test `PASS` result and runtime tests for PL/SQL routines.
- Weekday/weekend/holiday results, trigger-denial audit rows, restricted-user access, and SQL Trace/TKPROF output.
- A live Streamlit connection to the Oracle PDB, final presentation (maximum 10 slides), and published repository link.

## Row-Count Requirement

The marking rubric image appears to specify 100–500 rows. Confirm with the instructor whether this is a required total or a sample size. Keep the full cleaned dataset until that is clarified; a smaller presentation sample can be shown without deleting database rows.

## Future Work

- Add farm, cooperative, and warehouse entities if the project scope is extended.
- Load region-level Rwanda data.
- Schedule dashboard refreshes.
- Add alerts for unusually low yield or rainfall.
- Add role-based application accounts.
