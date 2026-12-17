-- Run as ZACHARIE_ADMIN or another PDB administrator.

BEGIN
  EXECUTE IMMEDIATE 'DROP USER agri_app CASCADE';
EXCEPTION
  WHEN OTHERS THEN
    IF SQLCODE != -1918 THEN
      RAISE;
    END IF;
END;
/

BEGIN
  EXECUTE IMMEDIATE 'DROP ROLE agri_app_role';
EXCEPTION
  WHEN OTHERS THEN
    IF SQLCODE != -1919 THEN
      RAISE;
    END IF;
END;
/

CREATE ROLE agri_app_role;

CREATE USER agri_app
IDENTIFIED BY "&APP_PASSWORD"
DEFAULT TABLESPACE agriharv_data
TEMPORARY TABLESPACE agriharv_temp
QUOTA 0 ON agriharv_data;

GRANT CREATE SESSION TO agri_app_role;
GRANT SELECT ON vw_harvest_detail TO agri_app_role;
GRANT SELECT ON vw_crop_summary TO agri_app_role;
GRANT SELECT ON vw_area_harvest_readonly TO agri_app_role;

GRANT agri_app_role TO agri_app;

CREATE SYNONYM agri_app.vw_harvest_detail
FOR zacharie_admin.vw_harvest_detail;
CREATE SYNONYM agri_app.vw_crop_summary
FOR zacharie_admin.vw_crop_summary;
CREATE SYNONYM agri_app.vw_area_harvest_readonly
FOR zacharie_admin.vw_area_harvest_readonly;
