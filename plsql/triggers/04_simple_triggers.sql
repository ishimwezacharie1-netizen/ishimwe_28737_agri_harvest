-- Name: ISHIMWE Zacharie
-- Student ID: 28737
-- Group: I
-- Project: Agriculture and Harvesting Management System

CREATE OR REPLACE TRIGGER trg_area_change_rule
BEFORE INSERT OR UPDATE OR DELETE ON area
FOR EACH ROW
DECLARE
  v_operation VARCHAR2(10);
BEGIN
  IF INSERTING THEN
    v_operation := 'INSERT';
  ELSIF UPDATING THEN
    v_operation := 'UPDATE';
  ELSE
    v_operation := 'DELETE';
  END IF;

  IF fn_change_allowed(SYSDATE) = 'N' THEN
    pr_log_audit('AREA', v_operation, 'DENIED',
                 'Changes are prohibited on weekdays and recorded public holidays.');
    raise_application_error(-20961, v_operation || ' denied by the weekday/holiday rule.');
  END IF;

  pr_log_audit('AREA', v_operation, 'ALLOWED', 'Change allowed.');
END;
/

CREATE OR REPLACE TRIGGER trg_crop_change_rule
BEFORE INSERT OR UPDATE OR DELETE ON crop
FOR EACH ROW
DECLARE
  v_operation VARCHAR2(10);
BEGIN
  IF INSERTING THEN
    v_operation := 'INSERT';
  ELSIF UPDATING THEN
    v_operation := 'UPDATE';
  ELSE
    v_operation := 'DELETE';
  END IF;

  IF fn_change_allowed(SYSDATE) = 'N' THEN
    pr_log_audit('CROP', v_operation, 'DENIED',
                 'Changes are prohibited on weekdays and recorded public holidays.');
    raise_application_error(-20962, v_operation || ' denied by the weekday/holiday rule.');
  END IF;

  pr_log_audit('CROP', v_operation, 'ALLOWED', 'Change allowed.');
END;
/

CREATE OR REPLACE TRIGGER trg_season_change_rule
BEFORE INSERT OR UPDATE OR DELETE ON season
FOR EACH ROW
DECLARE
  v_operation VARCHAR2(10);
BEGIN
  IF INSERTING THEN
    v_operation := 'INSERT';
  ELSIF UPDATING THEN
    v_operation := 'UPDATE';
  ELSE
    v_operation := 'DELETE';
  END IF;

  IF fn_change_allowed(SYSDATE) = 'N' THEN
    pr_log_audit('SEASON', v_operation, 'DENIED',
                 'Changes are prohibited on weekdays and recorded public holidays.');
    raise_application_error(-20963, v_operation || ' denied by the weekday/holiday rule.');
  END IF;

  pr_log_audit('SEASON', v_operation, 'ALLOWED', 'Change allowed.');
END;
/
