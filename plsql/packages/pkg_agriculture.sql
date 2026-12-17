-- Name: ISHIMWE Zacharie
-- Student ID: 28737
-- Group: I
-- Project: Agriculture and Harvesting Management System

CREATE OR REPLACE PACKAGE pkg_agriculture AS
  PROCEDURE pr_register_area(p_area_name IN VARCHAR2, p_area_id OUT NUMBER);
  PROCEDURE pr_register_crop(p_crop_name IN VARCHAR2, p_crop_id OUT NUMBER);
  PROCEDURE pr_add_observation(
    p_area_name IN VARCHAR2,
    p_crop_name IN VARCHAR2,
    p_year IN NUMBER,
    p_yield IN NUMBER,
    p_rainfall IN NUMBER,
    p_pesticide IN NUMBER,
    p_temperature IN NUMBER,
    p_observation_id OUT NUMBER
  );
  FUNCTION fn_yield_category(p_yield harvest_observation.yield_hg_ha%TYPE)
    RETURN VARCHAR2;
  FUNCTION fn_average_yield(p_crop_id crop.crop_id%TYPE) RETURN NUMBER;
  FUNCTION fn_observation_count(p_area_id area.area_id%TYPE) RETURN NUMBER;
END pkg_agriculture;
/

CREATE OR REPLACE PACKAGE BODY pkg_agriculture AS
  e_invalid_observation EXCEPTION;

  PROCEDURE pr_register_area(p_area_name IN VARCHAR2, p_area_id OUT NUMBER) IS
  BEGIN
    IF TRIM(p_area_name) IS NULL THEN
      RAISE e_invalid_observation;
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
    WHEN e_invalid_observation THEN
      raise_application_error(-20941, 'Area name is required.');
  END;

  PROCEDURE pr_register_crop(p_crop_name IN VARCHAR2, p_crop_id OUT NUMBER) IS
  BEGIN
    IF TRIM(p_crop_name) IS NULL THEN
      RAISE e_invalid_observation;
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
    WHEN e_invalid_observation THEN
      raise_application_error(-20942, 'Crop name is required.');
  END;

  PROCEDURE pr_add_observation(
    p_area_name IN VARCHAR2,
    p_crop_name IN VARCHAR2,
    p_year IN NUMBER,
    p_yield IN NUMBER,
    p_rainfall IN NUMBER,
    p_pesticide IN NUMBER,
    p_temperature IN NUMBER,
    p_observation_id OUT NUMBER
  ) IS
  BEGIN
    zacharie_admin.pr_add_observation(
      p_area_name, p_crop_name, p_year, p_yield,
      p_rainfall, p_pesticide, p_temperature,
      p_observation_id
    );
  END;

  FUNCTION fn_yield_category(p_yield harvest_observation.yield_hg_ha%TYPE)
    RETURN VARCHAR2 IS
  BEGIN
    IF p_yield IS NULL THEN RETURN 'UNKNOWN';
    ELSIF p_yield < 20000 THEN RETURN 'LOW';
    ELSIF p_yield < 50000 THEN RETURN 'MEDIUM';
    ELSE RETURN 'HIGH';
    END IF;
  END;

  FUNCTION fn_average_yield(p_crop_id crop.crop_id%TYPE) RETURN NUMBER IS
    v_result NUMBER;
  BEGIN
    SELECT ROUND(AVG(yield_hg_ha), 2) INTO v_result
    FROM harvest_observation
    WHERE crop_id = p_crop_id;
    RETURN v_result;
  EXCEPTION
    WHEN NO_DATA_FOUND THEN RETURN 0;
  END;

  FUNCTION fn_observation_count(p_area_id area.area_id%TYPE) RETURN NUMBER IS
    v_result NUMBER;
  BEGIN
    SELECT COUNT(*) INTO v_result
    FROM harvest_observation
    WHERE area_id = p_area_id;
    RETURN v_result;
  END;
END pkg_agriculture;
/
