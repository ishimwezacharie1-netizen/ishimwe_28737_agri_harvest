-- Name: ISHIMWE Zacharie
-- Student ID: 28737
-- Group: I
-- Project: Agriculture and Harvesting Management System

ALTER SESSION SET CURRENT_SCHEMA = zacharie_admin;

CREATE TABLE area (
  area_id   NUMBER GENERATED ALWAYS AS IDENTITY,
  area_name VARCHAR2(100) CONSTRAINT nn_area_name NOT NULL,
  CONSTRAINT pk_area PRIMARY KEY (area_id),
  CONSTRAINT uq_area_name UNIQUE (area_name)
) TABLESPACE agriharv_data;

CREATE TABLE crop (
  crop_id   NUMBER GENERATED ALWAYS AS IDENTITY,
  crop_name VARCHAR2(100) CONSTRAINT nn_crop_name NOT NULL,
  CONSTRAINT pk_crop PRIMARY KEY (crop_id),
  CONSTRAINT uq_crop_name UNIQUE (crop_name)
) TABLESPACE agriharv_data;

CREATE TABLE season (
  season_id  NUMBER GENERATED ALWAYS AS IDENTITY,
  year_number NUMBER(4) CONSTRAINT nn_season_year NOT NULL,
  CONSTRAINT pk_season PRIMARY KEY (season_id),
  CONSTRAINT uq_season_year UNIQUE (year_number),
  CONSTRAINT ck_season_year CHECK (year_number BETWEEN 1900 AND 2100)
) TABLESPACE agriharv_data;

CREATE TABLE harvest_observation (
  observation_id NUMBER GENERATED ALWAYS AS IDENTITY,
  area_id NUMBER CONSTRAINT nn_observation_area NOT NULL,
  crop_id NUMBER CONSTRAINT nn_observation_crop NOT NULL,
  season_id NUMBER CONSTRAINT nn_observation_season NOT NULL,
  yield_hg_ha NUMBER(12,2) CONSTRAINT nn_observation_yield NOT NULL,
  rainfall_mm_year NUMBER(10,2) CONSTRAINT nn_observation_rainfall NOT NULL,
  pesticide_tonnes NUMBER(12,2) CONSTRAINT nn_observation_pesticide NOT NULL,
  avg_temperature_c NUMBER(5,2) CONSTRAINT nn_observation_temperature NOT NULL,
  CONSTRAINT pk_harvest_observation PRIMARY KEY (observation_id),
  CONSTRAINT uq_observation_key UNIQUE (area_id, crop_id, season_id),
  CONSTRAINT ck_observation_yield CHECK (yield_hg_ha >= 0),
  CONSTRAINT ck_observation_rainfall CHECK (rainfall_mm_year >= 0),
  CONSTRAINT ck_observation_pesticide CHECK (pesticide_tonnes >= 0),
  CONSTRAINT ck_observation_temperature CHECK (avg_temperature_c BETWEEN -50 AND 60),
  CONSTRAINT fk_observation_area FOREIGN KEY (area_id)
    REFERENCES area(area_id),
  CONSTRAINT fk_observation_crop FOREIGN KEY (crop_id)
    REFERENCES crop(crop_id) ON DELETE CASCADE,
  CONSTRAINT fk_observation_season FOREIGN KEY (season_id)
    REFERENCES season(season_id) ON DELETE CASCADE
) TABLESPACE agriharv_data;

