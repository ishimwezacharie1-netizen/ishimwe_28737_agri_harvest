# Agriculture and Harvesting Management System

**Student:** ISHIMWE Zacharie  
**Student ID:** 28737  
**Group:** I  
**Course:** INSY 8311 - Database Development with PL/SQL

## Problem Statement

Agricultural organisations often manage yield history, rainfall, temperature and pesticide use in disconnected files. This prevents reliable comparisons across countries, crops and years and weakens harvest planning.

## Proposed Solution

This project will provide an Oracle PDB containing normalised agricultural entities and a PL/SQL layer for data entry and analysis. It will record crops, areas, observation years, rainfall, temperature, pesticide use and yield. Procedures and functions will enforce calculation and validation rules, while triggers will protect write operations.

## Data Source

The project uses the Kaggle Crop Yield Prediction Dataset by Rishi Patel. It contains 28,242 aggregate crop-year observations. The licence is World Bank Dataset Terms of Use. The raw file will remain unchanged in `data/raw/yield_df.csv`.

## Planned Tables

- AREA
- CROP
- SEASON_YEAR
- HARVEST_OBSERVATION
- HOLIDAY
- AUDIT_LOG
- Pesticide and climate dimensions may be separate only if justified during normalization.

## Planned PL/SQL Features

- Three to five procedures for creating observations, updating crops and rejecting invalid records.
- Three to five functions for yield calculation, validation and ranked lookup.
- A package grouping the public agricultural operations.
- An explicit cursor and BULK COLLECT/FORALL batch-processing operation.
- Window functions for ranking, year-over-year comparison and running totals.
- Predefined and project-specific exception handling.

## Innovation

A live Streamlit application will connect to Oracle views and procedures. It will provide crop yield trends and rankings. Oracle triggers and functions will remain responsible for data rules.

## References

- Crews, T. E., Carton, W., & Olsson, L. (2018). https://doi.org/10.1017/sus.2018.11
- Food and Agriculture Organization of the United Nations. (n.d.). https://www.fao.org/faostat/en/#data/QCL
- Oracle. (n.d.). https://docs.oracle.com/en/database/oracle/oracle-database/19/books.html
- Patel, R. (2021). *Crop Yield Prediction Dataset*. https://www.kaggle.com/datasets/patelris/crop-yield-prediction-dataset
- Pinto, P., De Haan, L., & Picasso, V. (2021). https://doi.org/10.3390/agronomy11030442
- World Bank. (n.d.). https://data.worldbank.org/indicator/AG.YLD.CREL.KG

