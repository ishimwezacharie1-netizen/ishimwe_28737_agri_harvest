-- Name: ISHIMWE Zacharie
-- Student ID: 28737
-- Group: I
-- Project: Agriculture and Harvesting Management System

UPDATE staging_yield
SET area_name = INITCAP(TRIM(area_name)),
    crop_name = INITCAP(TRIM(crop_name));

UPDATE staging_yield
SET area_name = 'P. R. China'
WHERE UPPER(TRIM(area_name)) IN ('CHINA', 'CHINA, MAIN');

DELETE FROM staging_yield s
WHERE ROWID > (
  SELECT MIN(ROWID)
  FROM staging_yield x
  WHERE TRIM(x.area_name) = TRIM(s.area_name)
    AND TRIM(x.crop_name) = TRIM(s.crop_name)
    AND TRIM(x.observation_year) = TRIM(s.observation_year)
);

COMMIT;
