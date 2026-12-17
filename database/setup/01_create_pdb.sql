-- Name: ISHIMWE Zacharie
-- Student ID: 28737
-- Group: I
-- Project: Agriculture and Harvesting Management System

-- Run this script as SYSDBA in the container database.
-- The actual PDB path in this Oracle installation is:
-- C:\APP\3\PRODUCT\21C\ORADATA\XE\PDBSEED
-- Run this script only if the PDB does not already exist.
-- Check first:
-- SELECT con_id, name, open_mode FROM v$containers
-- WHERE name = 'I_28737_ZACHARIE_AGRI_HARVEST';

CREATE PLUGGABLE DATABASE i_28737_zacharie_agri_harvest
  ADMIN USER zacharie_admin IDENTIFIED BY zacharie
  FILE_NAME_CONVERT = (
    'C:\APP\3\PRODUCT\21C\ORADATA\XE\PDBSEED',
    'C:\APP\3\PRODUCT\21C\ORADATA\XE\I_28737_ZACHARIE_AGRI_HARVEST'
  );

ALTER PLUGGABLE DATABASE i_28737_zacharie_agri_harvest OPEN;
ALTER PLUGGABLE DATABASE i_28737_zacharie_agri_harvest SAVE STATE;

