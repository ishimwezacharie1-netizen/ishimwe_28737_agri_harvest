-- Name: ISHIMWE Zacharie
-- Student ID: 28737
-- Group: I
-- Project: Agriculture and Harvesting Management System

-- Constraints are intentionally declared in 01_create_tables.sql.
-- This script validates and reports their status.
ALTER TABLE area ENABLE VALIDATE CONSTRAINT pk_area;
ALTER TABLE area ENABLE VALIDATE CONSTRAINT uq_area_name;
ALTER TABLE crop ENABLE VALIDATE CONSTRAINT pk_crop;
ALTER TABLE crop ENABLE VALIDATE CONSTRAINT uq_crop_name;
ALTER TABLE season ENABLE VALIDATE CONSTRAINT pk_season;
ALTER TABLE season ENABLE VALIDATE CONSTRAINT uq_season_year;
ALTER TABLE harvest_observation ENABLE VALIDATE CONSTRAINT pk_harvest_observation;
ALTER TABLE harvest_observation ENABLE VALIDATE CONSTRAINT uq_observation_key;

SELECT constraint_name, table_name, constraint_type, status, validated
FROM user_constraints
WHERE table_name IN ('AREA','CROP','SEASON','HARVEST_OBSERVATION')
ORDER BY table_name, constraint_name;

