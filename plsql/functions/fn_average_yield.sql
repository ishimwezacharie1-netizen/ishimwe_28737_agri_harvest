-- Name: ISHIMWE Zacharie
-- Student ID: 28737
-- Group: I
-- Project: Agriculture and Harvesting Management System

CREATE OR REPLACE FUNCTION fn_average_yield(p_crop_id crop.crop_id%TYPE)
RETURN NUMBER IS
  v_average NUMBER;
BEGIN
  SELECT ROUND(AVG(yield_hg_ha), 2)
  INTO v_average
  FROM harvest_observation
  WHERE crop_id = p_crop_id;

  RETURN v_average;
EXCEPTION
  WHEN NO_DATA_FOUND THEN
    RETURN 0;
  WHEN OTHERS THEN
    raise_application_error(-20931, 'Unable to calculate crop average: ' || SQLERRM);
END;
/

