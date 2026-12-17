-- Name: ISHIMWE Zacharie
-- Student ID: 28737
-- Group: I
-- Project: Agriculture and Harvesting Management System

-- Business question: How did average country yield change from the previous year?
WITH yearly AS (
  SELECT year_number, ROUND(AVG(yield_hg_ha), 2) AS average_yield
  FROM vw_harvest_detail
  GROUP BY year_number
)
SELECT year_number,
       average_yield,
       LAG(average_yield) OVER (ORDER BY year_number) AS previous_year_yield,
       ROUND(average_yield - LAG(average_yield) OVER (ORDER BY year_number), 2) AS change_hg_ha
FROM yearly
ORDER BY year_number;

