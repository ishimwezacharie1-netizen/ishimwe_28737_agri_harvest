-- Name: ISHIMWE Zacharie
-- Student ID: 28737
-- Group: I
-- Project: Agriculture and Harvesting Management System

CREATE OR REPLACE FUNCTION fn_yield_category(p_yield harvest_observation.yield_hg_ha%TYPE)
RETURN VARCHAR2 IS
BEGIN
  IF p_yield IS NULL THEN
    RETURN 'UNKNOWN';
  ELSIF p_yield < 20000 THEN
    RETURN 'LOW';
  ELSIF p_yield < 50000 THEN
    RETURN 'MEDIUM';
  ELSE
    RETURN 'HIGH';
  END IF;
EXCEPTION
  WHEN OTHERS THEN
    RETURN 'UNKNOWN';
END;
/

