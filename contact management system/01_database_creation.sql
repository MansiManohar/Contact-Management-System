-- =============================================================================
-- ADBMS Project: Contact Management System
-- Script 01: Database Creation
-- DBMS: MySQL 8.x
-- =============================================================================

-- Drop database if it already exists to ensure a clean slate
DROP DATABASE IF EXISTS contact_management_system;

-- Create the database with proper character set and collation
CREATE DATABASE contact_management_system
    CHARACTER SET utf8mb4
    COLLATE utf8mb4_unicode_ci;

-- Select and activate the database
USE contact_management_system;

-- Verify database creation
SELECT DATABASE() AS current_database, VERSION() AS mysql_version;
