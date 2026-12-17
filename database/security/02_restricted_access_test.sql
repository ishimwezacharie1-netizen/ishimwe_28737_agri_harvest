-- Connect as AGRI_APP and run this script.

SET SERVEROUTPUT ON

DECLARE
  v_allowed NUMBER;
BEGIN
  BEGIN
    SELECT COUNT(*)
    INTO v_allowed
    FROM zacharie_admin.vw_harvest_detail;
    DBMS_OUTPUT.PUT_LINE('PASS: restricted user can read vw_harvest_detail.');
  EXCEPTION
    WHEN OTHERS THEN
      RAISE_APPLICATION_ERROR(-20990, 'View read failed: ' || SQLERRM);
  END;

  BEGIN
    INSERT INTO zacharie_admin.area(area_name)
    VALUES('__ACCESS_TEST_AREA__');
    RAISE_APPLICATION_ERROR(-20991, 'Restricted user unexpectedly inserted into AREA.');
  EXCEPTION
    WHEN OTHERS THEN
      IF SQLCODE = -20991 THEN
        RAISE;
      ELSE
        DBMS_OUTPUT.PUT_LINE('PASS: direct AREA insert denied with SQLCODE ' || SQLCODE);
      END IF;
  END;

  BEGIN
    DELETE FROM zacharie_admin.audit_log;
    RAISE_APPLICATION_ERROR(-20992, 'Restricted user unexpectedly deleted audit records.');
  EXCEPTION
    WHEN OTHERS THEN
      IF SQLCODE = -20992 THEN
        RAISE;
      ELSE
        DBMS_OUTPUT.PUT_LINE('PASS: direct AUDIT_LOG delete denied with SQLCODE ' || SQLCODE);
      END IF;
  END;

  ROLLBACK;
END;
/
