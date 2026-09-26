-- E-Commerce Order Management & Business Analytics Data Platform
-- DML: Data Manipulation Examples

-- Most UPDATE/INSERT activity in this project was performed through:
--   1. The manual transaction (simulating Aman's T-shirt checkout) -
--      see the transaction example referenced in the project history.
--   2. The sp_place_order stored procedure - see 12_stored_procedures.sql.
--
-- Both demonstrate INSERT and UPDATE within a controlled, atomic flow
-- rather than as isolated standalone DML statements.

-- Simple standalone UPDATE example: mark a customer as Inactive
UPDATE Customer
SET Account_status = 'Inactive'
WHERE Customer_ID = 3;

-- Revert (undo the above, keep sample data consistent)
UPDATE Customer
SET Account_status = 'Active'
WHERE Customer_ID = 3;