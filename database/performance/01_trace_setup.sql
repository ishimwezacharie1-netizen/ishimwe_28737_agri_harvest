ALTER SESSION SET STATISTICS_LEVEL = ALL;
ALTER SESSION SET SQL_TRACE = TRUE;
ALTER SESSION SET TRACEFILE_IDENTIFIER = 'AGRI_PHASE6';

SELECT /* AGRI_TEST_NORMAL */ COUNT(*)
FROM zacharie_admin.vw_harvest_detail;

SELECT /* AGRI_TEST_FILTERED */ a.area_name,
       c.crop_name,
       ROUND(AVG(h.yield_hg_ha), 2) AS average_yield
FROM zacharie_admin.harvest_observation h
JOIN zacharie_admin.area a ON a.area_id = h.area_id
JOIN zacharie_admin.crop c ON c.crop_id = h.crop_id
GROUP BY a.area_name, c.crop_name;

ALTER SESSION SET SQL_TRACE = FALSE;
