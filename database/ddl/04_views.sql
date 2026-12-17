-- Name: ISHIMWE Zacharie
-- Student ID: 28737
-- Group: I
-- Project: Agriculture and Harvesting Management System

CREATE OR REPLACE VIEW vw_harvest_detail AS
SELECT a.area_name,
       c.crop_name,
       s.year_number,
       h.yield_hg_ha,
       h.rainfall_mm_year,
       h.pesticide_tonnes,
       h.avg_temperature_c
FROM harvest_observation h
JOIN area a ON a.area_id = h.area_id
JOIN crop c ON c.crop_id = h.crop_id
JOIN season s ON s.season_id = h.season_id;

CREATE OR REPLACE VIEW vw_crop_summary AS
SELECT c.crop_name,
       COUNT(*) AS observation_count,
       ROUND(AVG(h.yield_hg_ha), 2) AS average_yield,
       MAX(h.yield_hg_ha) AS maximum_yield
FROM harvest_observation h
JOIN crop c ON c.crop_id = h.crop_id
GROUP BY c.crop_name;

CREATE OR REPLACE VIEW vw_area_harvest_readonly AS
SELECT area_name, crop_name, year_number, yield_hg_ha
FROM vw_harvest_detail
WITH READ ONLY;

