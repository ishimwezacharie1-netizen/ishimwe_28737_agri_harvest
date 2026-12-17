-- Name: ISHIMWE Zacharie
-- Student ID: 28737
-- Group: I
-- Project: Agriculture and Harvesting Management System

ALTER SESSION SET CONTAINER = i_28737_zacharie_agri_harvest;

CREATE TABLESPACE agriharv_data
  DATAFILE 'agriharv_data01.dbf'
  SIZE 100M
  AUTOEXTEND ON NEXT 10M MAXSIZE 1G;

CREATE TABLESPACE agriharv_idx
  DATAFILE 'agriharv_idx01.dbf'
  SIZE 50M
  AUTOEXTEND ON NEXT 10M MAXSIZE 500M;

CREATE TEMPORARY TABLESPACE agriharv_temp
  TEMPFILE 'agriharv_temp01.dbf'
  SIZE 50M
  AUTOEXTEND ON NEXT 10M MAXSIZE 500M;

ALTER USER zacharie_admin
  DEFAULT TABLESPACE agriharv_data
  TEMPORARY TABLESPACE agriharv_temp
  QUOTA UNLIMITED ON agriharv_data
  QUOTA UNLIMITED ON agriharv_idx;

