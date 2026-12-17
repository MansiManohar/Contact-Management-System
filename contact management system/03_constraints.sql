-- =============================================================================
-- ADBMS Project: Contact Management System
-- Script 03: Constraints & Data Validation Rules (DDL)
-- DBMS: MySQL 8.x
-- =============================================================================

USE contact_management_system;

-- -----------------------------------------------------------------------------
-- 1. Unique Constraints
-- Ensure uniqueness for group names and prevent exact duplicate records.
-- -----------------------------------------------------------------------------
ALTER TABLE contact_groups
    ADD CONSTRAINT uq_group_name UNIQUE (group_name);

ALTER TABLE organizations
    ADD CONSTRAINT uq_org_name_city UNIQUE (organization_name, city);

-- -----------------------------------------------------------------------------
-- 2. Check Constraints (MySQL 8.0+ enforces CHECK constraints)
-- Enforce domain integrity on contact details, dates, and contact data formats.
-- -----------------------------------------------------------------------------

-- Rule: Date of birth cannot be in the future
ALTER TABLE contacts
    ADD CONSTRAINT chk_contact_dob CHECK (date_of_birth <= '2026-12-31');

-- Rule: First name and last name must not be blank strings
ALTER TABLE contacts
    ADD CONSTRAINT chk_first_name_length CHECK (CHAR_LENGTH(TRIM(first_name)) > 0),
    ADD CONSTRAINT chk_last_name_length CHECK (CHAR_LENGTH(TRIM(last_name)) > 0);

-- Rule: Phone number must have a reasonable length (at least 7 characters)
ALTER TABLE phones
    ADD CONSTRAINT chk_phone_format CHECK (CHAR_LENGTH(TRIM(phone_number)) >= 7);

-- Rule: Email address format validation (contains '@' and '.')
ALTER TABLE emails
    ADD CONSTRAINT chk_email_format CHECK (email_address LIKE '%_@__%.__%');

-- Rule: Postal code length validation when provided
ALTER TABLE addresses
    ADD CONSTRAINT chk_postal_code_len CHECK (postal_code IS NULL OR CHAR_LENGTH(TRIM(postal_code)) >= 3);

-- -----------------------------------------------------------------------------
-- 3. Verify Constraints in MySQL Information Schema
-- -----------------------------------------------------------------------------
SELECT 
    CONSTRAINT_NAME, 
    TABLE_NAME, 
    CONSTRAINT_TYPE 
FROM 
    information_schema.TABLE_CONSTRAINTS
WHERE 
    TABLE_SCHEMA = 'contact_management_system'
ORDER BY 
    TABLE_NAME, CONSTRAINT_TYPE;
