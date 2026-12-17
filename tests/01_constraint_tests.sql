-- Name: ISHIMWE Zacharie
-- Student ID: 28737
-- Group: I
-- Project: Agriculture and Harvesting Management System

-- Run in a disposable transaction.
SAVEPOINT constraint_tests;

-- Rejected primary/unique test
INSERT INTO area(area_name) VALUES('Test duplicate area');
INSERT INTO area(area_name) VALUES('Test duplicate area');
ROLLBACK TO constraint_tests;

