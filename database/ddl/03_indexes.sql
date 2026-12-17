-- Name: ISHIMWE Zacharie
-- Student ID: 28737
-- Group: I
-- Project: Agriculture and Harvesting Management System

CREATE INDEX idx_observation_area ON harvest_observation(area_id) TABLESPACE agriharv_idx;
CREATE INDEX idx_observation_crop ON harvest_observation(crop_id) TABLESPACE agriharv_idx;
CREATE INDEX idx_observation_season ON harvest_observation(season_id) TABLESPACE agriharv_idx;
CREATE INDEX idx_observation_yield ON harvest_observation(yield_hg_ha) TABLESPACE agriharv_idx;
CREATE INDEX idx_observation_area_crop ON harvest_observation(area_id, crop_id) TABLESPACE agriharv_idx;
CREATE UNIQUE INDEX uq_observation_key_u ON harvest_observation(area_id, crop_id, season_id) TABLESPACE agriharv_idx;
CREATE UNIQUE INDEX uq_area_name_upper ON area(UPPER(area_name)) TABLESPACE agriharv_idx;

