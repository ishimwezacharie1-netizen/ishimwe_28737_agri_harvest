-- Name: ISHIMWE Zacharie
-- Student ID: 28737
-- Group: I
-- Project: Agriculture and Harvesting Management System

ALTER SESSION SET CURRENT_SCHEMA = zacharie_admin;

-- Run only after database/ddl/01_create_tables.sql succeeds in this PDB.
-- Expected result: ORA-02290 (CK_SEASON_YEAR violated).
INSERT INTO zacharie_admin.season(year_number) VALUES(1800);
