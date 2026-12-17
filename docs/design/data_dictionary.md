# Data Dictionary

## AREA

| Column | Logical meaning | Required | Unique |
|---|---|---|---|
| area_id | Surrogate identifier for a country or geographic area | Yes | Yes |
| area_name | Source area name | Yes | Yes |

**Purpose:** Stores distinct geographic areas once.

**3NF justification:** Area name is dependent on area and not on a crop or year.

## CROP

| Column | Logical meaning | Required | Unique |
|---|---|---|---|
| crop_id | Surrogate identifier for a crop | Yes | Yes |
| crop_name | Source crop name | Yes | Yes |

**Purpose:** Stores distinct crop types once.

**3NF justification:** Crop name is dependent on crop and not on area or year.

## SEASON

| Column | Logical meaning | Required | Unique |
|---|---|---|---|
| season_id | Surrogate identifier for a year | Yes | Yes |
| year_number | Calendar year of the observation | Yes | Yes |

**Purpose:** Represents the observation year.

## HARVEST_OBSERVATION

| Column | Logical meaning | Required | Unique |
|---|---|---|---|
| observation_id | Surrogate identifier for an observation | Yes | Yes |
| area_id | Area foreign key | Yes | Composite with crop and season |
| crop_id | Crop foreign key | Yes | Composite with area and season |
| season_id | Season foreign key | Yes | Composite with area and crop |
| yield_hg_ha | Crop yield in hectograms per hectare | Yes | No |
| rainfall_mm_year | Average rainfall in millimetres per year | Yes | No |
| pesticide_tonnes | Pesticide use in tonnes | Yes | No |
| avg_temperature_c | Average temperature in degrees Celsius | Yes | No |

**Purpose:** Stores the measurable crop observation for a single area, crop and year.

**3NF justification:** Each measured value depends on the complete observation key and on no other non-key column.

