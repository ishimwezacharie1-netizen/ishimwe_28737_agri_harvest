-- Run as ZACHARIE_ADMIN or AGRI_APP against the PDB.

VAR p_crop_name VARCHAR2(100)
EXEC :p_crop_name := 'Wheat'' OR 1=1 --'

SELECT COUNT(*) AS matching_rows
FROM zacharie_admin.vw_harvest_detail
WHERE crop_name = :p_crop_name;

SELECT COUNT(*) AS all_rows
FROM zacharie_admin.vw_harvest_detail;
