-- Name: ISHIMWE Zacharie
-- Student ID: 28737
-- Group: I
-- Project: Agriculture and Harvesting Management System

CREATE OR REPLACE FUNCTION fn_change_allowed(
  p_test_date IN DATE DEFAULT SYSDATE
) RETURN VARCHAR2 IS
  v_day_name VARCHAR2(3);
  v_holiday_count NUMBER;
  v_today DATE := TRUNC(NVL(p_test_date, SYSDATE));
BEGIN
  v_day_name := TO_CHAR(v_today, 'DY', 'NLS_DATE_LANGUAGE=ENGLISH');

  IF v_day_name IN ('MON', 'TUE', 'WED', 'THU', 'FRI') THEN
    RETURN 'N';
  END IF;

  SELECT COUNT(*)
  INTO v_holiday_count
  FROM holidays
  WHERE holiday_date = v_today;

  RETURN CASE WHEN v_holiday_count = 0 THEN 'Y' ELSE 'N' END;
END;
/
