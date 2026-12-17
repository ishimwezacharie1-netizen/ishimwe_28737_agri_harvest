-- Name: ISHIMWE Zacharie
-- Student ID: 28737
-- Group: I
-- Project: Agriculture and Harvesting Management System

CREATE TABLE staging_yield (
  source_index       VARCHAR2(50),
  area_name          VARCHAR2(100),
  crop_name          VARCHAR2(100),
  observation_year   VARCHAR2(20),
  yield_hg_ha_text   VARCHAR2(50),
  rainfall_text      VARCHAR2(50),
  pesticide_text     VARCHAR2(50),
  temperature_text   VARCHAR2(50)
) TABLESPACE agriharv_data;

