-- Name: ISHIMWE Zacharie
-- Student ID: 28737
-- Group: I
-- Project: Agriculture and Harvesting Management System

-- Business question: What is the running yield total for each crop by year?
SELECT crop_name,
       year_number,
       ROUND(AVG(yield_hg_ha), 2) AS average_yield,
       SUM(ROUND(AVG(yield_hg_ha), 2))
         OVER (PARTITION BY crop_name ORDER BY year_number
               ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW) AS running_yield
FROM vw_harvest_detail
GROUP BY crop_name, year_number
ORDER BY crop_name, year_number;

