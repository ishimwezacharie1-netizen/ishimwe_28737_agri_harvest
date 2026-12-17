-- Name: ISHIMWE Zacharie
-- Student ID: 28737
-- Group: I
-- Project: Agriculture and Harvesting Management System

-- ARCHIVELOG is controlled by the CDB, not by an individual PDB.
-- It applies to database-wide redo and requires SYSDBA and a CDB restart.
-- Do not enable or disable it on a shared lab server.

SELECT name, open_mode, log_mode
FROM v$database;

-- On a local Oracle installation only, run the following as SYSDBA:
-- SHUTDOWN IMMEDIATE;
-- STARTUP MOUNT;
-- ALTER DATABASE ARCHIVELOG;
-- ALTER DATABASE OPEN;

