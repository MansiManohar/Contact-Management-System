-- =============================================================================
-- ADBMS Project: Contact Management System
-- Script 06: Basic SQL Queries
-- DBMS: MySQL 8.x
-- =============================================================================

USE contact_management_system;

-- -----------------------------------------------------------------------------
-- Query 1: Find all contacts (full listing with primary demographic details)
-- Demonstrates: SELECT, FROM
-- -----------------------------------------------------------------------------
SELECT 
    contact_id, 
    first_name, 
    last_name, 
    gender, 
    job_title, 
    created_at 
FROM 
    contacts;

-- -----------------------------------------------------------------------------
-- Query 2: Find contacts residing in a particular city ('San Francisco')
-- Demonstrates: SELECT, WHERE, DISTINCT, subquery / join
-- -----------------------------------------------------------------------------
SELECT DISTINCT 
    c.contact_id, 
    c.first_name, 
    c.last_name, 
    a.city, 
    a.state
FROM 
    contacts c
JOIN 
    addresses a ON c.contact_id = a.contact_id
WHERE 
    a.city = 'San Francisco'
ORDER BY 
    c.last_name ASC;

-- -----------------------------------------------------------------------------
-- Query 3: Find contacts belonging to a specific organization (ID 1: Apex Cloud Technologies)
-- Demonstrates: WHERE with equality condition
-- -----------------------------------------------------------------------------
SELECT 
    contact_id, 
    first_name, 
    last_name, 
    job_title, 
    organization_id
FROM 
    contacts
WHERE 
    organization_id = 1
ORDER BY 
    last_name ASC;

-- -----------------------------------------------------------------------------
-- Query 4: Find contacts whose first name starts with the letter 'A' or 'M'
-- Demonstrates: LIKE with wildcard '%' and OR condition
-- -----------------------------------------------------------------------------
SELECT 
    contact_id, 
    first_name, 
    last_name, 
    job_title
FROM 
    contacts
WHERE 
    first_name LIKE 'A%' OR first_name LIKE 'M%'
ORDER BY 
    first_name ASC;

-- -----------------------------------------------------------------------------
-- Query 5: Find contacts who do NOT have an email address recorded
-- Demonstrates: LEFT JOIN with IS NULL check
-- -----------------------------------------------------------------------------
SELECT 
    c.contact_id, 
    c.first_name, 
    c.last_name, 
    c.job_title
FROM 
    contacts c
LEFT JOIN 
    emails e ON c.contact_id = e.contact_id
WHERE 
    e.email_id IS NULL;

-- -----------------------------------------------------------------------------
-- Query 6: Find contacts who do NOT have a phone number recorded
-- Demonstrates: LEFT JOIN with IS NULL check
-- -----------------------------------------------------------------------------
SELECT 
    c.contact_id, 
    c.first_name, 
    c.last_name, 
    c.job_title
FROM 
    contacts c
LEFT JOIN 
    phones p ON c.contact_id = p.contact_id
WHERE 
    p.phone_id IS NULL;

-- -----------------------------------------------------------------------------
-- Query 7: Sort contacts alphabetically by last name, then first name
-- Demonstrates: ORDER BY multiple columns with ASC
-- -----------------------------------------------------------------------------
SELECT 
    contact_id, 
    last_name, 
    first_name, 
    job_title
FROM 
    contacts
ORDER BY 
    last_name ASC, 
    first_name ASC;

-- -----------------------------------------------------------------------------
-- Query 8: Find contacts created within a specific date range
-- Demonstrates: BETWEEN operator on TIMESTAMP
-- -----------------------------------------------------------------------------
SELECT 
    contact_id, 
    first_name, 
    last_name, 
    job_title, 
    created_at
FROM 
    contacts
WHERE 
    created_at BETWEEN '2024-01-01 00:00:00' AND '2024-03-31 23:59:59'
ORDER BY 
    created_at ASC;

-- -----------------------------------------------------------------------------
-- Query 9: Find contacts belonging to select organizations using IN list
-- Demonstrates: IN operator
-- -----------------------------------------------------------------------------
SELECT 
    contact_id, 
    first_name, 
    last_name, 
    organization_id
FROM 
    contacts
WHERE 
    organization_id IN (1, 2, 3)
ORDER BY 
    organization_id, last_name;

-- -----------------------------------------------------------------------------
-- Query 10: Find contacts whose organization_id is NOT NULL
-- Demonstrates: IS NOT NULL
-- -----------------------------------------------------------------------------
SELECT 
    contact_id, 
    first_name, 
    last_name, 
    job_title, 
    organization_id
FROM 
    contacts
WHERE 
    organization_id IS NOT NULL;
