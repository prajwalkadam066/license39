-- =================================================
-- ADD MISSING COLUMNS TO CLIENTS AND VENDORS TABLES
-- Fix for: "Unknown column 'mode_of_payment' in 'INSERT INTO'" error
-- Date: October 16, 2025
-- =================================================

-- Use your database
USE cybaemtechnet_LMS_Project;

-- =================================================
-- ADD COLUMNS TO CLIENTS TABLE
-- =================================================
ALTER TABLE clients 
ADD COLUMN IF NOT EXISTS mode_of_payment VARCHAR(100) AFTER currency_id,
ADD COLUMN IF NOT EXISTS amount DECIMAL(15,2) AFTER mode_of_payment,
ADD COLUMN IF NOT EXISTS quantity INT AFTER amount;

-- =================================================
-- ADD COLUMNS TO VENDORS TABLE
-- =================================================
ALTER TABLE vendors 
ADD COLUMN IF NOT EXISTS mode_of_payment VARCHAR(100) AFTER currency_id,
ADD COLUMN IF NOT EXISTS amount DECIMAL(15,2) AFTER mode_of_payment,
ADD COLUMN IF NOT EXISTS quantity INT AFTER amount;

-- =================================================
-- VERIFY THE CHANGES
-- =================================================
SELECT 'Clients Table Columns:' as Info;
DESCRIBE clients;

SELECT 'Vendors Table Columns:' as Info;
DESCRIBE vendors;

-- =================================================
-- COMPLETED!
-- The 'mode_of_payment', 'amount', and 'quantity' columns
-- have been added to both clients and vendors tables.
-- You can now add vendors and clients without errors.
-- =================================================
