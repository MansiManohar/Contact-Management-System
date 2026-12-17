-- =============================================================================
-- ADBMS Project: Contact Management System
-- Script 11: Indexes & Query Execution Plans (EXPLAIN)
-- DBMS: MySQL 8.x
-- =============================================================================

USE contact_management_system;

-- -----------------------------------------------------------------------------
-- 1. Create Indexes for High-Frequency Search and Filter Attributes
-- -----------------------------------------------------------------------------

-- Index on contacts(last_name, first_name) for alphabetical lookups
CREATE INDEX idx_contacts_last_first_name 
    ON contacts(last_name, first_name);

-- Index on contacts(organization_id) for accelerating foreign key joins
CREATE INDEX idx_contacts_organization_id 
    ON contacts(organization_id);

-- Index on phones(phone_number) for lightning-fast caller ID lookups
CREATE INDEX idx_phones_phone_number 
    ON phones(phone_number);

-- Index on emails(email_address) for quick email searching and deduplication
CREATE INDEX idx_emails_email_address 
    ON emails(email_address);

-- Index on interactions(contact_id, interaction_date) for timeline queries
CREATE INDEX idx_interactions_contact_date 
    ON interactions(contact_id, interaction_date);

-- Index on addresses(city, state) for geographical filtering
CREATE INDEX idx_addresses_city_state 
    ON addresses(city, state);

-- -----------------------------------------------------------------------------
-- 2. Inspect Created Indexes
-- -----------------------------------------------------------------------------
SHOW INDEX FROM contacts;
SHOW INDEX FROM phones;
SHOW INDEX FROM emails;

-- -----------------------------------------------------------------------------
-- 3. Query Execution Plan Analysis using EXPLAIN
-- -----------------------------------------------------------------------------

-- Execution Plan 1: Exact search by phone number (utilizes idx_phones_phone_number)
EXPLAIN 
SELECT c.contact_id, c.first_name, c.last_name, p.phone_number
FROM contacts c
JOIN phones p ON c.contact_id = p.contact_id
WHERE p.phone_number = '+1-415-555-0101';

-- Execution Plan 2: Prefix search on contact last name (utilizes idx_contacts_last_first_name)
EXPLAIN 
SELECT contact_id, first_name, last_name, job_title
FROM contacts
WHERE last_name LIKE 'C%';

-- Execution Plan 3: Join contacts and organizations filtered by organization_id
EXPLAIN 
SELECT c.contact_id, c.first_name, c.last_name, o.organization_name
FROM contacts c
JOIN organizations o ON c.organization_id = o.organization_id
WHERE c.organization_id = 1;

-- Execution Plan 4: Detailed format JSON showing cost and access type
EXPLAIN FORMAT=TREE
SELECT c.contact_id, c.first_name, c.last_name, COUNT(i.interaction_id) AS total_interactions
FROM contacts c
LEFT JOIN interactions i ON c.contact_id = i.contact_id
GROUP BY c.contact_id, c.first_name, c.last_name;
