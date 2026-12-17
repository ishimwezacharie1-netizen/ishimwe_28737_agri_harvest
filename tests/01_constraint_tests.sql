-- Name: ISHIMWE Zacharie
-- Student ID: 28737
-- Group: I
-- Project: Agriculture and Harvesting Management System

SET SERVEROUTPUT ON

ALTER TRIGGER zacharie_admin.trg_area_change_rule DISABLE;

DECLARE
  v_duplicate_name VARCHAR2(100) := '__CONSTRAINT_TEST_AREA__';
  v_error_raised BOOLEAN := FALSE;
BEGIN
  DELETE FROM area
  WHERE area_name = v_duplicate_name;

  BEGIN
    INSERT INTO area(area_name) VALUES(v_duplicate_name);
  EXCEPTION
    WHEN OTHERS THEN
      RAISE_APPLICATION_ERROR(-20990, 'Unexpected area insert failure: ' || SQLERRM);
  END;

  BEGIN
    INSERT INTO area(area_name) VALUES(v_duplicate_name);
  EXCEPTION
    WHEN DUP_VAL_ON_INDEX THEN
      v_error_raised := TRUE;
  END;

  IF NOT v_error_raised THEN
    RAISE_APPLICATION_ERROR(-20991, 'Unique area constraint did not reject a duplicate.');
  END IF;

  ROLLBACK;
  DBMS_OUTPUT.PUT_LINE('PASS: duplicate area name was rejected.');
EXCEPTION
  WHEN OTHERS THEN
    ROLLBACK;
    EXECUTE IMMEDIATE 'ALTER TRIGGER zacharie_admin.trg_area_change_rule ENABLE';
    RAISE;
END;
/

ALTER TRIGGER zacharie_admin.trg_area_change_rule ENABLE;

