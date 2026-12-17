-- Name: ISHIMWE Zacharie
-- Student ID: 28737
-- Group: I
-- Project: Agriculture and Harvesting Management System

CREATE OR REPLACE PROCEDURE pr_add_observation(
  p_area_name IN VARCHAR2,
  p_crop_name IN VARCHAR2,
  p_year IN NUMBER,
  p_yield IN NUMBER,
  p_rainfall IN NUMBER,
  p_pesticide IN NUMBER,
  p_temperature IN NUMBER,
  p_observation_id OUT NUMBER
) IS
  v_area_id area.area_id%TYPE;
  v_crop_id crop.crop_id%TYPE;
  v_season_id season.season_id%TYPE;
BEGIN
  IF p_yield < 0 OR p_rainfall < 0 OR p_pesticide < 0 THEN
    raise_application_error(-20921, 'Yield, rainfall and pesticide values cannot be negative.');
  END IF;

  IF p_temperature < -50 OR p_temperature > 60 THEN
    raise_application_error(-20922, 'Temperature is outside the allowed range.');
  END IF;

  pr_register_area(p_area_name, v_area_id);
  pr_register_crop(p_crop_name, v_crop_id);

  BEGIN
    SELECT season_id INTO v_season_id
    FROM season
    WHERE year_number = p_year;
  EXCEPTION
    WHEN NO_DATA_FOUND THEN
      INSERT INTO season(year_number) VALUES(p_year)
      RETURNING season_id INTO v_season_id;
  END;

  INSERT INTO harvest_observation(
    area_id, crop_id, season_id, yield_hg_ha,
    rainfall_mm_year, pesticide_tonnes, avg_temperature_c
  ) VALUES (
    v_area_id, v_crop_id, v_season_id, p_yield,
    p_rainfall, p_pesticide, p_temperature
  ) RETURNING observation_id INTO p_observation_id;
EXCEPTION
  WHEN DUP_VAL_ON_INDEX THEN
    raise_application_error(-20923, 'An observation already exists for this area, crop and year.');
  WHEN OTHERS THEN
    raise_application_error(-20924, 'Unable to add observation: ' || SQLERRM);
END;
/

