-- Name: ISHIMWE Zacharie
-- Student ID: 28737
-- Group: I
-- Project: Agriculture and Harvesting Management System

SET SERVEROUTPUT ON

-- This is a constraint test, so weekday/holiday write rules must not block
-- the disposable setup and rollback data used below.
ALTER TRIGGER zacharie_admin.trg_area_change_rule DISABLE;
ALTER TRIGGER zacharie_admin.trg_crop_change_rule DISABLE;
ALTER TRIGGER zacharie_admin.trg_season_change_rule DISABLE;
ALTER TRIGGER zacharie_admin.trg_harvest_compound DISABLE;

-- Remove only leftovers from an earlier run of this disposable test.
DELETE FROM zacharie_admin.harvest_observation h
WHERE h.area_id IN (
        SELECT area_id
        FROM zacharie_admin.area
        WHERE area_name = '__CASCADE_TEST_AREA__'
      )
   OR h.crop_id IN (
        SELECT crop_id
        FROM zacharie_admin.crop
        WHERE crop_name = '__CASCADE_TEST_CROP__'
      );

DELETE FROM zacharie_admin.area
WHERE area_name = '__CASCADE_TEST_AREA__';

DELETE FROM zacharie_admin.crop
WHERE crop_name = '__CASCADE_TEST_CROP__';

DELETE FROM zacharie_admin.season s
WHERE year_number = 2099
  AND NOT EXISTS (
    SELECT 1
    FROM zacharie_admin.harvest_observation h
    WHERE h.season_id = s.season_id
  );

COMMIT;

DECLARE
  v_area_id zacharie_admin.area.area_id%TYPE;
  v_crop_id zacharie_admin.crop.crop_id%TYPE;
  v_season_id zacharie_admin.season.season_id%TYPE;
  v_remaining_rows NUMBER;
BEGIN
  SAVEPOINT cascade_test_start;

  INSERT INTO zacharie_admin.area(area_name)
  VALUES ('__CASCADE_TEST_AREA__')
  RETURNING area_id INTO v_area_id;

  INSERT INTO zacharie_admin.crop(crop_name)
  VALUES ('__CASCADE_TEST_CROP__')
  RETURNING crop_id INTO v_crop_id;

  INSERT INTO zacharie_admin.season(year_number)
  VALUES (2099)
  RETURNING season_id INTO v_season_id;

  INSERT INTO zacharie_admin.harvest_observation(
    area_id, crop_id, season_id, yield_hg_ha,
    rainfall_mm_year, pesticide_tonnes, avg_temperature_c
  ) VALUES (
    v_area_id, v_crop_id, v_season_id, 10, 10, 10, 20
  );

  DELETE FROM zacharie_admin.crop
  WHERE crop_id = v_crop_id;

  SELECT COUNT(*)
  INTO v_remaining_rows
  FROM zacharie_admin.harvest_observation
  WHERE crop_id = v_crop_id;

  IF v_remaining_rows <> 0 THEN
    raise_application_error(-20981, 'Cascade test failed: child observation remains.');
  END IF;

  DBMS_OUTPUT.PUT_LINE('PASS: deleting the test crop removed its child observation.');
  ROLLBACK TO cascade_test_start;
EXCEPTION
  WHEN OTHERS THEN
    ROLLBACK TO cascade_test_start;
    EXECUTE IMMEDIATE 'ALTER TRIGGER zacharie_admin.trg_area_change_rule ENABLE';
    EXECUTE IMMEDIATE 'ALTER TRIGGER zacharie_admin.trg_crop_change_rule ENABLE';
    EXECUTE IMMEDIATE 'ALTER TRIGGER zacharie_admin.trg_season_change_rule ENABLE';
    EXECUTE IMMEDIATE 'ALTER TRIGGER zacharie_admin.trg_harvest_compound ENABLE';
    RAISE;
END;
/

ALTER TRIGGER zacharie_admin.trg_area_change_rule ENABLE;
ALTER TRIGGER zacharie_admin.trg_crop_change_rule ENABLE;
ALTER TRIGGER zacharie_admin.trg_season_change_rule ENABLE;
ALTER TRIGGER zacharie_admin.trg_harvest_compound ENABLE;

SELECT 'TEST AREA ROWS' AS check_name, COUNT(*) AS remaining_rows
FROM zacharie_admin.area
WHERE area_name = '__CASCADE_TEST_AREA__'
UNION ALL
SELECT 'TEST CROP ROWS', COUNT(*)
FROM zacharie_admin.crop
WHERE crop_name = '__CASCADE_TEST_CROP__'
UNION ALL
SELECT 'TEST SEASON ROWS', COUNT(*)
FROM zacharie_admin.season
WHERE year_number = 2099;
