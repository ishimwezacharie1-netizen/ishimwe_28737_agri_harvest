-- Name: ISHIMWE Zacharie
-- Student ID: 28737
-- Group: I
-- Project: Agriculture and Harvesting Management System

CREATE OR REPLACE FUNCTION fn_observation_count(p_area_id area.area_id%TYPE)
RETURN NUMBER IS
  v_count NUMBER;
BEGIN
  SELECT COUNT(*)
  INTO v_count
  FROM harvest_observation
  WHERE area_id = p_area_id;

  RETURN v_count;
EXCEPTION
  WHEN OTHERS THEN
    raise_application_error(-20932, 'Unable to count observations: ' || SQLERRM);
END;
/

