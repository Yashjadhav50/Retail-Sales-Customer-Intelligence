-- ============================================
-- PROJECT: Retail Sales & Customer Intelligence
-- PHASE 1: Database Setup
-- ============================================

-- Create the project database
CREATE DATABASE IF NOT EXISTS retail_intelligence
CHARACTER SET utf8mb4
COLLATE utf8mb4_unicode_ci;

-- Select the database
USE retail_intelligence;

-- Verify the selected database
SELECT DATABASE() AS current_database;

-- Check the MySQL server version
SELECT VERSION() AS mysql_version;

-- Check bulk CSV import configuration
SHOW VARIABLES LIKE 'local_infile';

-- Check file import directory restrictions
SHOW VARIABLES LIKE 'secure_file_priv';

-- Display existing tables
SHOW TABLES;