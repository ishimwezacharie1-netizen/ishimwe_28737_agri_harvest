# Agriculture and Harvesting Management System

**Student:** ISHIMWE Zacharie  
**Student ID:** 28737  
**Group:** I  
**PDB:** `i_28737_zacharie_agri_harvest`
**Repository:** https://github.com/ishimwezacharie1-netizen/ishimwe_28737_agri_harvest

## Problem Statement

Agricultural managers need reliable information about crop production, rainfall, temperature, pesticide use and yield by country and year. Disconnected spreadsheets make it difficult to compare seasons, identify low-performing crops and support production planning.

## Main Objective

Build an Oracle database and PL/SQL application that organises real agricultural production data and provides accurate yield analysis, data-quality controls and auditing.

## Specific Objectives

- Organise the source dataset into at least 3NF and 5 related tables.
- Provide procedures for registering regions, crops and harvest observations.
- Calculate yield, rainfall impact and pesticide-use indicators through PL/SQL functions.
- Restrict weekday and holiday data changes and retain allowed and denied attempts in an audit log.
- Provide a live Streamlit dashboard connected to the Oracle PDB.

## Data Source

The raw dataset is the Kaggle **Crop Yield Prediction Dataset** by Rishi Patel. It contains 28,242 observations and has a World Bank Dataset Terms of Use licence:

- Dataset: https://www.kaggle.com/datasets/patelris/crop-yield-prediction-dataset
- Licence: World Bank Dataset Terms of Use
- Dataset card: [data/dataset_card.md](data/dataset_card.md)
- Raw file: [data/raw/yield_df.csv](data/raw/yield_df.csv)

## Innovation

**Streamlit live agriculture dashboard**: displays yield trends, crop rankings, rainfall and temperature comparisons, and pesticide use. It calls Oracle views and PL/SQL logic but does not bypass Oracle triggers.

## Repository Progress

- [x] Phase 0: research and proposal
- [x] Phase I: business process model
- [x] Phase II: normalization and logical design
- [x] Phase III: PDB and tablespaces
- [x] Phase IV: tables, loading and validation
- [x] Phase V: PL/SQL development
- [x] Phase VI: auditing and advanced programming
- [ ] Phase VII: final integration and presentation

## How to Run

1. Create the PDB with `database/setup/01_create_pdb.sql` as SYSDBA.
2. Create and grant the `zacharie_admin` user using `database/setup/02_create_user.sql`.
3. Create tablespaces using `database/setup/03_tablespaces.sql`.
4. Review archive-log guidance using `database/setup/04_archive_log.sql`.
5. Verify the PDB using `database/setup/05_verify.sql`.
6. Create tables with `database/ddl/01_create_tables.sql`.
7. Enable constraints with `database/ddl/02_constraints.sql`.
8. Create indexes and views with the remaining DDL scripts.
9. Import `data/raw/yield_df.csv` into `STAGING_YIELD`.
10. Run cleaning and loading scripts.
11. Create procedures, functions, package and analytics objects.
12. Create holiday/audit tables, audit procedure, date function, simple triggers and compound trigger in numbered order.
13. Run tests and view the audit log.
14. Start Streamlit with the commands in [innovation/README.md](innovation/README.md).

## Remaining Evidence

- Create the restricted application role with
  [database/security/01_create_restricted_user.sql](database/security/01_create_restricted_user.sql).
- Run [database/security/02_restricted_access_test.sql](database/security/02_restricted_access_test.sql)
  as `agri_app`.
- Run [queries/sql_injection_test.sql](queries/sql_injection_test.sql) and save
  the bound-value result.
- Run [database/performance/01_trace_setup.sql](database/performance/01_trace_setup.sql)
  and follow [database/performance/02_tkprof_guide.md](database/performance/02_tkprof_guide.md).
- Capture the live dashboard and final presentation evidence in
  [screenshoot/Phase 07 - Documentation and Presentation/](screenshoot/Phase%2007%20-%20Documentation%20and%20Presentation/).

## Security

- Oracle constraints reject negative measurements and invalid years.
- PL/SQL parameters use bind values and `%TYPE`.
- Restricted users receive only the privileges needed for their work.
- No password is stored in source files.
- Oracle triggers prevent weekday and holiday writes.
- An autonomous audit procedure preserves denied attempts independently of the rolled-back transaction.

## Data Pipeline

Raw Kaggle CSV -> quality checks -> UNF -> 1NF -> 2NF -> 3NF -> PDB -> staging -> cleaning -> Oracle tables -> procedures/functions/views -> audit and triggers -> Streamlit dashboard.

