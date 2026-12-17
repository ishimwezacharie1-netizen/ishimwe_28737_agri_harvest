-- Name: ISHIMWE Zacharie
-- Student ID: 28737
-- Group: I
-- Project: Agriculture and Harvesting Management System

INSERT INTO holidays(holiday_date, holiday_name)
SELECT DATE '2027-01-02', '__PHASE6_TEST_HOLIDAY__'
FROM dual
WHERE NOT EXISTS (
  SELECT 1
  FROM holidays
  WHERE holiday_date = DATE '2027-01-02'
);

COMMIT;

SELECT SYS_CONTEXT('USERENV', 'CON_NAME') AS pdb,
       scenario,
       change_allowed
FROM (
  SELECT 'WEEKDAY 2026-12-18' AS scenario,
         fn_change_allowed(DATE '2026-12-18') AS change_allowed
  FROM dual
  UNION ALL
  SELECT 'WEEKEND 2026-12-19',
         fn_change_allowed(DATE '2026-12-19')
  FROM dual
  UNION ALL
  SELECT 'HOLIDAY 2027-01-02',
         fn_change_allowed(DATE '2027-01-02')
  FROM dual
)
ORDER BY scenario;

DELETE FROM holidays
WHERE holiday_date = DATE '2027-01-02'
  AND holiday_name = '__PHASE6_TEST_HOLIDAY__';

COMMIT;
