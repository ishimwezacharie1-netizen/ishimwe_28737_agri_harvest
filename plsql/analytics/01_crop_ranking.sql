-- Name: ISHIMWE Zacharie
-- Student ID: 28737
-- Group: I
-- Project: Agriculture and Harvesting Management System

-- Business question: Which crops rank highest by average yield?
SELECT crop_name,
       ROUND(AVG(yield_hg_ha), 2) AS average_yield,
       RANK() OVER (ORDER BY AVG(yield_hg_ha) DESC) AS yield_rank
FROM vw_harvest_detail
GROUP BY crop_name
ORDER BY yield_rank;

