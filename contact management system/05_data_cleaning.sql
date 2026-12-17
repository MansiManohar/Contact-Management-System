-- =============================================================================
-- ADBMS Project: Contact Management System
-- Script 05: Data Cleaning & Validation (DML & Auditing)
-- DBMS: MySQL 8.x
-- =============================================================================

USE contact_management_system;

-- -----------------------------------------------------------------------------
-- 1. Intentionally insert temporary dirty/anomalous test records to demonstrate
-- detection, deduplication, and data sanitization routines.
-- -----------------------------------------------------------------------------
INSERT INTO contacts (contact_id, first_name, last_name, date_of_birth, gender, job_title, organization_id)
VALUES (99, '  DirtyRecord  ', 'TestUser', '1990-01-01', 'Other', 'QA Analyst', 1);

INSERT INTO emails (email_id, contact_id, email_address, email_type, is_primary)
VALUES (991, 99, 'DIRTY.RECORD@APEXCLOUD.IO', 'Work', TRUE);

-- Insert duplicate email for testing duplicate detection
INSERT INTO emails (email_id, contact_id, email_address, email_type, is_primary)
VALUES (992, 99, 'alexander.wright@apexcloud.io', 'Work', FALSE);

-- Insert phone with messy whitespace
INSERT INTO phones (phone_id, contact_id, phone_number, phone_type, is_primary)
VALUES (991, 99, '  +1-415-555-9999  ', 'Mobile', TRUE);

-- -----------------------------------------------------------------------------
-- 2. Audit Queries: Detect Anomalies in the Dataset
-- -----------------------------------------------------------------------------

-- Detection 2.1: Detect Leading or Trailing Whitespace in Names
SELECT contact_id, first_name, last_name 
FROM contacts 
WHERE first_name LIKE ' %' OR first_name LIKE '% '
   OR last_name LIKE ' %' OR last_name LIKE '% ';

-- Detection 2.2: Detect Duplicate Email Addresses across the system
SELECT email_address, COUNT(*) AS occurrence_count, GROUP_CONCAT(contact_id) AS associated_contacts
FROM emails
GROUP BY LOWER(email_address)
HAVING COUNT(*) > 1;

-- Detection 2.3: Detect Contacts Missing Both Phone and Email
SELECT c.contact_id, c.first_name, c.last_name, c.job_title
FROM contacts c
LEFT JOIN phones p ON c.contact_id = p.contact_id
LEFT JOIN emails e ON c.contact_id = e.contact_id
WHERE p.phone_id IS NULL AND e.email_id IS NULL;

-- Detection 2.4: Detect Contacts Missing Organization Affiliation
SELECT contact_id, first_name, last_name, job_title
FROM contacts
WHERE organization_id IS NULL;

-- Detection 2.5: Detect Invalid Email Formats (missing @ or domain)
SELECT email_id, contact_id, email_address 
FROM emails 
WHERE email_address NOT LIKE '%_@__%.__%';

-- Detection 2.6: Detect Contacts Missing Any Recorded Physical Address
SELECT c.contact_id, c.first_name, c.last_name
FROM contacts c
LEFT JOIN addresses a ON c.contact_id = a.contact_id
WHERE a.address_id IS NULL;

-- Detection 2.7: Detect Orphaned Group Memberships (Foreign keys without parents)
SELECT cgm.contact_id, cgm.group_id
FROM contact_group_members cgm
LEFT JOIN contacts c ON cgm.contact_id = c.contact_id
LEFT JOIN contact_groups cg ON cgm.group_id = cg.group_id
WHERE c.contact_id IS NULL OR cg.group_id IS NULL;

-- -----------------------------------------------------------------------------
-- 3. Data Sanitization & Cleaning Operations
-- -----------------------------------------------------------------------------

-- Step 3.1: Clean Whitespace from Contact Names
UPDATE contacts
SET first_name = TRIM(first_name),
    last_name = TRIM(last_name)
WHERE first_name LIKE ' %' OR first_name LIKE '% '
   OR last_name LIKE ' %' OR last_name LIKE '% ';

-- Step 3.2: Clean and Normalize Phone Numbers
UPDATE phones
SET phone_number = TRIM(phone_number)
WHERE phone_number LIKE ' %' OR phone_number LIKE '% ';

-- Step 3.3: Normalize Email Addresses to Lowercase
UPDATE emails
SET email_address = LOWER(TRIM(email_address));

-- Step 3.4: Resolve / Delete Duplicate Email Records (Keep original, remove duplicate)
DELETE FROM emails
WHERE email_id = 992;

-- Step 3.5: Clean up temporary test contact record and its cascading dependencies
DELETE FROM contacts
WHERE contact_id = 99;

-- -----------------------------------------------------------------------------
-- 4. Post-Cleaning Verification
-- -----------------------------------------------------------------------------
SELECT 'Duplicate Emails' AS check_type, COUNT(*) AS anomaly_count
FROM (
    SELECT email_address FROM emails GROUP BY email_address HAVING COUNT(*) > 1
) AS dupes
UNION ALL
SELECT 'Contacts with Untrimmed Names', COUNT(*)
FROM contacts 
WHERE first_name LIKE ' %' OR first_name LIKE '% '
UNION ALL
SELECT 'Orphan Phone Numbers', COUNT(*)
FROM phones p LEFT JOIN contacts c ON p.contact_id = c.contact_id WHERE c.contact_id IS NULL;
