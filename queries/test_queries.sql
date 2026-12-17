-- Name: ISHIMWE Zacharie
-- Student ID: 28737
-- Group: I
-- Project: Agriculture and Harvesting Management System

SELECT * FROM vw_harvest_detail WHERE year_number >= 2015;

SELECT * FROM vw_crop_summary ORDER BY average_yield DESC;

SELECT * FROM vw_area_harvest_readonly;

SELECT s.year_number, c.crop_name, ROUND(AVG(h.yield_hg_ha), 2) AS average_yield
FROM harvest_observation h
JOIN crop c ON c.crop_id = h.crop_id
JOIN season s ON s.season_id = h.season_id
GROUP BY s.year_number, c.crop_name
HAVING AVG(h.yield_hg_ha) >= 50000
ORDER BY s.year_number, average_yield DESC;
