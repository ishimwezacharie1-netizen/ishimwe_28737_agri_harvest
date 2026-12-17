-- Name: ISHIMWE Zacharie
-- Student ID: 28737
-- Group: I
-- Project: Agriculture and Harvesting Management System

SELECT pdb_name, status
FROM cdb_pdbs
WHERE pdb_name = 'I_28737_ZACHARIE_AGRI_HARVEST';

SELECT con_id, name, open_mode
FROM v$containers
WHERE name = 'I_28737_ZACHARIE_AGRI_HARVEST';

SELECT username, default_tablespace, temporary_tablespace
FROM dba_users
WHERE username = 'ZACHARIE_ADMIN';

SELECT tablespace_name, contents, status,
       initial_extent, next_extent, max_size,
       allocation_type, extent_management
FROM dba_tablespaces
WHERE tablespace_name LIKE 'AGRIHARV_%';

