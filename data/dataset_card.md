# Dataset Card

## Identity

- **Dataset:** Crop Yield Prediction Dataset
- **Creator:** Rishi Patel
- **URL:** https://www.kaggle.com/datasets/patelris/crop-yield-prediction-dataset
- **Licence:** World Bank Dataset Terms of Use
- **Downloaded:** 17 December 2026
- **Format:** CSV
- **Raw file:** `data/raw/yield_df.csv`
- **Import copy:** `data/processed/yield_df_import.csv` (header names aligned to staging columns; raw values unchanged)
- **Record count:** 28,242
- **One record represents:** One crop-year observation for one country, including yield and environmental measurements.

## Raw Columns

| Raw column | Meaning |
|---|---|
| Area | Country or geographic area |
| Item | Crop name |
| Year | Observation year |
| hg/ha_yield | Crop yield in hectograms per hectare |
| average_rain_fall_mm_per_year | Annual average rainfall in millimetres |
| pesticides_tonnes | Pesticides used in tonnes |
| avg_temp | Average temperature in degrees Celsius |

## Initial Quality Checks
Generated from the unchanged `yield_df.csv` file:

| Check | Result |
|---|---:|
| Total records | 28,242 |
| Missing `Area` values | 0 |
| Missing `Item` values | 0 |
| Missing `Year` values | 0 |
| Missing yield values | 0 |
| Missing rainfall values | 0 |
| Missing pesticide values | 0 |
| Missing temperature values | 0 |
| Distinct areas | 101 |
| Distinct crops | 10 |
| Distinct years | 23 |
| Duplicate `(Area, Item, Year)` keys | 15,112 |

No personal information is present. The raw CSV uses text values and includes a leading source index column. Cleaning decisions must be made in Phase IV.

## Privacy

The source contains aggregate geographic observations and does not identify individual people. No names, addresses, phone numbers or personal IDs are present.

The import copy is generated locally by `data/prepare_import.js` because the raw file's first header is blank. The original raw CSV remains unchanged.

