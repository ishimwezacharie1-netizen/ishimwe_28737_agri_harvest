-- Name: ISHIMWE Zacharie
-- Student ID: 28737
-- Group: I
-- Project: Agriculture and Harvesting Management System

CREATE OR REPLACE PROCEDURE pr_register_crop(
  p_crop_name IN VARCHAR2,
  p_crop_id OUT NUMBER
) IS
BEGIN
  IF TRIM(p_crop_name) IS NULL THEN
    raise_application_error(-20911, 'Crop name is required.');
  END IF;

  BEGIN
    SELECT crop_id INTO p_crop_id
    FROM crop
    WHERE UPPER(crop_name) = UPPER(TRIM(p_crop_name));
  EXCEPTION
    WHEN NO_DATA_FOUND THEN
      INSERT INTO crop(crop_name) VALUES(TRIM(p_crop_name))
      RETURNING crop_id INTO p_crop_id;
  END;
EXCEPTION
  WHEN DUP_VAL_ON_INDEX THEN
    raise_application_error(-20912, 'Crop name already exists.');
  WHEN OTHERS THEN
    raise_application_error(-20913, 'Unable to register crop: ' || SQLERRM);
END;
/

