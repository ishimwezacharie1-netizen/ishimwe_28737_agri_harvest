# Normalization - Agriculture and Harvesting Management System

## UNF

The raw wide CSV contains area, crop, year, yield, rainfall, pesticide use and temperature in each observation. It also contains an unnamed source index. The raw row is a flat record, but area and crop dimensions are repeated across many rows.

## 1NF

Each record is split conceptually into one observation per row. All repeated measurement values become scalar columns. The composite key is `(area_name, crop_name, year)`.

Example dependency removed:

- Repeating measurement groups are removed into one observation row, so every value is atomic and one row represents one crop-year observation.

## 2NF

Area attributes and crop attributes depend on separate entities rather than on the whole observation:

- `AREA(area_id, area_name)`
- `CROP(crop_id, crop_name)`
- `SEASON(season_id, year_number)`
- `HARVEST_OBSERVATION(observation_id, area_id, crop_id, season_id, yield_hg_ha, rainfall_mm_year, pesticide_tonnes, avg_temperature_c)`

Partial dependency removed:

- Area name depends on area, crop name depends on crop and year depends on season; those names are moved out of the observation table.

## 3NF

No non-key column is functionally dependent on another non-key column in the observation table. Climate and pesticide values are measurements of the observation, not attributes of area or crop.

Transitive dependency removed:

- Area name is dependent on area and not on observation identifiers.
- Crop name is dependent on crop and not on observation identifiers.
- Year is dependent on season and not on observation identifiers.

## Planned Foreign-Key and Referential Rules

| Foreign key | Rule | Reason |
|---|---|---|
| `fk_observation_area` | NO ACTION | Preserve valid historical area references. |
| `fk_observation_crop` | ON DELETE CASCADE | Remove observations only when a temporary crop record is deliberately removed. |
| `fk_observation_season` | ON DELETE CASCADE | Remove observations for a season removed by an administrator. |

