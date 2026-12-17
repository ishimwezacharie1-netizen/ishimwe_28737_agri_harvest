-- Name: ISHIMWE Zacharie
-- Student ID: 28737
-- Group: I
-- Project: Agriculture and Harvesting Management System

CREATE OR REPLACE PROCEDURE pr_batch_observations IS
  TYPE t_observation_rec IS RECORD (
    area_name VARCHAR2(100),
    crop_name VARCHAR2(100),
    year_number NUMBER,
    yield_hg_ha NUMBER,
    rainfall_mm_year NUMBER,
    pesticide_tonnes NUMBER,
    avg_temperature_c NUMBER
  );
  TYPE t_observation_tab IS TABLE OF t_observation_rec;

  v_observations t_observation_tab;
  CURSOR c_observations IS
    SELECT a.area_name,
           c.crop_name,
           s.year_number,
           h.yield_hg_ha,
           h.rainfall_mm_year,
           h.pesticide_tonnes,
           h.avg_temperature_c
    FROM harvest_observation h
    JOIN area a ON a.area_id = h.area_id
    JOIN crop c ON c.crop_id = h.crop_id
    JOIN season s ON s.season_id = h.season_id
    WHERE h.yield_hg_ha >= 50000;
BEGIN
  OPEN c_observations;
  LOOP
    FETCH c_observations BULK COLLECT INTO v_observations LIMIT 500;
    EXIT WHEN v_observations.COUNT = 0;

    FORALL i IN 1 .. v_observations.COUNT
      UPDATE harvest_observation h
      SET h.yield_hg_ha = h.yield_hg_ha
      WHERE h.area_id = (
        SELECT area_id FROM area
        WHERE area_name = v_observations(i).area_name
      )
      AND h.crop_id = (
        SELECT crop_id FROM crop
        WHERE crop_name = v_observations(i).crop_name
      )
      AND h.season_id = (
        SELECT season_id FROM season
        WHERE year_number = v_observations(i).year_number
      );
  END LOOP;
  CLOSE c_observations;
EXCEPTION
  WHEN OTHERS THEN
    IF c_observations%ISOPEN THEN
      CLOSE c_observations;
    END IF;
    raise_application_error(-20951, 'Batch observation processing failed: ' || SQLERRM);
END;
/

