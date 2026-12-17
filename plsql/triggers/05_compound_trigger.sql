-- Name: ISHIMWE Zacharie
-- Student ID: 28737
-- Group: I
-- Project: Agriculture and Harvesting Management System

CREATE OR REPLACE TRIGGER trg_harvest_compound
FOR INSERT OR UPDATE OR DELETE ON harvest_observation
COMPOUND TRIGGER
  v_operation VARCHAR2(10);

  BEFORE STATEMENT IS
  BEGIN
    IF INSERTING THEN
      v_operation := 'INSERT';
    ELSIF UPDATING THEN
      v_operation := 'UPDATE';
    ELSE
      v_operation := 'DELETE';
    END IF;
  END BEFORE STATEMENT;

  BEFORE EACH ROW IS
  BEGIN
    IF fn_change_allowed(SYSDATE) = 'N' THEN
      pr_log_audit('HARVEST_OBSERVATION', v_operation, 'DENIED',
                   'Changes are prohibited on weekdays and recorded public holidays.');
      raise_application_error(-20964, v_operation || ' denied by the weekday/holiday rule.');
    END IF;

    pr_log_audit('HARVEST_OBSERVATION', v_operation, 'ALLOWED', 'Change allowed.');
  END BEFORE EACH ROW;
END trg_harvest_compound;
/
