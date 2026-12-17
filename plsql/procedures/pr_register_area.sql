-- Name: ISHIMWE Zacharie
-- Student ID: 28737
-- Group: I
-- Project: Agriculture and Harvesting Management System

CREATE OR REPLACE PROCEDURE pr_register_area(
  p_area_name IN VARCHAR2,
  p_area_id OUT NUMBER
) IS
  e_blank_name EXCEPTION;
BEGIN
  IF TRIM(p_area_name) IS NULL THEN
    RAISE e_blank_name;
  END IF;

  BEGIN
    SELECT area_id INTO p_area_id
    FROM area
    WHERE UPPER(area_name) = UPPER(TRIM(p_area_name));
  EXCEPTION
    WHEN NO_DATA_FOUND THEN
      INSERT INTO area(area_name) VALUES(TRIM(p_area_name))
      RETURNING area_id INTO p_area_id;
  END;
EXCEPTION
  WHEN e_blank_name THEN
    raise_application_error(-20901, 'Area name is required.');
  WHEN DUP_VAL_ON_INDEX THEN
    raise_application_error(-20902, 'Area name already exists.');
  WHEN OTHERS THEN
    raise_application_error(-20903, 'Unable to register area: ' || SQLERRM);
END;
/

