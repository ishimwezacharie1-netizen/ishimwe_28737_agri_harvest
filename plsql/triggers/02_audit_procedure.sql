-- Name: ISHIMWE Zacharie
-- Student ID: 28737
-- Group: I
-- Project: Agriculture and Harvesting Management System

CREATE OR REPLACE PROCEDURE pr_log_audit(
  p_table_name IN VARCHAR2,
  p_operation IN VARCHAR2,
  p_result IN VARCHAR2,
  p_message IN VARCHAR2
) IS
  PRAGMA AUTONOMOUS_TRANSACTION;
BEGIN
  INSERT INTO audit_log(audit_user, table_name, operation, result, message)
  VALUES(SYS_CONTEXT('USERENV', 'SESSION_USER'), p_table_name, p_operation, p_result, p_message);
  COMMIT;
EXCEPTION
  WHEN OTHERS THEN
    ROLLBACK;
    raise_application_error(-20963, 'Unable to write audit record: ' || SQLERRM);
END;
/

