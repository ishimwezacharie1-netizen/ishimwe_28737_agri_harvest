-- Name: ISHIMWE Zacharie
-- Student ID: 28737
-- Group: I
-- Project: Agriculture and Harvesting Management System

INSERT INTO area(area_name)
SELECT DISTINCT area_name
FROM staging_yield
WHERE area_name IS NOT NULL
MINUS
SELECT area_name FROM area;

INSERT INTO crop(crop_name)
SELECT DISTINCT crop_name
FROM staging_yield
WHERE crop_name IS NOT NULL
MINUS
SELECT crop_name FROM crop;

INSERT INTO season(year_number)
SELECT DISTINCT TO_NUMBER(observation_year)
FROM staging_yield
WHERE REGEXP_LIKE(TRIM(observation_year), '^[0-9]{4}$')
MINUS
SELECT year_number FROM season;

INSERT INTO harvest_observation(
  area_id, crop_id, season_id, yield_hg_ha,
  rainfall_mm_year, pesticide_tonnes, avg_temperature_c
)
SELECT a.area_id, c.crop_id, s.season_id,
       TO_NUMBER(sy.yield_hg_ha_text),
       TO_NUMBER(sy.rainfall_text),
       TO_NUMBER(sy.pesticide_text),
       TO_NUMBER(sy.temperature_text)
FROM staging_yield sy
JOIN area a ON a.area_name = sy.area_name
JOIN crop c ON c.crop_name = sy.crop_name
JOIN season s ON s.year_number = TO_NUMBER(sy.observation_year);

COMMIT;
