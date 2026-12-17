-- Name: ISHIMWE Zacharie
-- Student ID: 28737
-- Group: I
-- Project: Agriculture and Harvesting Management System

SELECT 'AREA' AS table_name, COUNT(*) AS row_count FROM area
UNION ALL SELECT 'CROP', COUNT(*) FROM crop
UNION ALL SELECT 'SEASON', COUNT(*) FROM season
UNION ALL SELECT 'HARVEST_OBSERVATION', COUNT(*) FROM harvest_observation;

SELECT COUNT(*) AS observations_without_area
FROM harvest_observation h
WHERE NOT EXISTS (SELECT 1 FROM area a WHERE a.area_id=h.area_id);

SELECT COUNT(*) AS observations_without_crop
FROM harvest_observation h
WHERE NOT EXISTS (SELECT 1 FROM crop c WHERE c.crop_id=h.crop_id);

SELECT COUNT(*) AS observations_without_season
FROM harvest_observation h
WHERE NOT EXISTS (SELECT 1 FROM season s WHERE s.season_id=h.season_id);
