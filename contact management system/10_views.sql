-- =============================================================================
-- ADBMS Project: Contact Management System
-- Script 10: Database Views
-- DBMS: MySQL 8.x
-- =============================================================================

USE contact_management_system;

-- -----------------------------------------------------------------------------
-- View 1: v_contact_directory
-- Reusable master directory view displaying full contact name, primary phone,
-- primary email, organization name, and primary city.
-- -----------------------------------------------------------------------------
DROP VIEW IF EXISTS v_contact_directory;

CREATE VIEW v_contact_directory AS
SELECT 
    c.contact_id,
    CONCAT(c.first_name, ' ', c.last_name) AS full_name,
    c.job_title,
    COALESCE(o.organization_name, 'Independent') AS organization_name,
    p.phone_number AS primary_phone,
    e.email_address AS primary_email,
    a.city,
    a.state
FROM 
    contacts c
LEFT JOIN 
    organizations o ON c.organization_id = o.organization_id
LEFT JOIN 
    phones p ON c.contact_id = p.contact_id AND p.is_primary = TRUE
LEFT JOIN 
    emails e ON c.contact_id = e.contact_id AND e.is_primary = TRUE
LEFT JOIN 
    addresses a ON c.contact_id = a.contact_id AND a.address_type IN ('Home', 'Work');

-- -----------------------------------------------------------------------------
-- View 2: v_contact_organization_details
-- Detailed view linking contacts with their organization profile and corporate city.
-- -----------------------------------------------------------------------------
DROP VIEW IF EXISTS v_contact_organization_details;

CREATE VIEW v_contact_organization_details AS
SELECT 
    c.contact_id,
    c.first_name,
    c.last_name,
    c.job_title,
    o.organization_id,
    o.organization_name,
    o.industry,
    o.city AS org_city,
    o.state AS org_state,
    o.country AS org_country
FROM 
    contacts c
INNER JOIN 
    organizations o ON c.organization_id = o.organization_id;

-- -----------------------------------------------------------------------------
-- View 3: v_contact_groups_membership
-- View showing contacts along with their group memberships aggregated or listed.
-- -----------------------------------------------------------------------------
DROP VIEW IF EXISTS v_contact_groups_membership;

CREATE VIEW v_contact_groups_membership AS
SELECT 
    c.contact_id,
    CONCAT(c.first_name, ' ', c.last_name) AS full_name,
    cg.group_id,
    cg.group_name,
    cgm.added_at
FROM 
    contacts c
JOIN 
    contact_group_members cgm ON c.contact_id = cgm.contact_id
JOIN 
    contact_groups cg ON cgm.group_id = cg.group_id;

-- -----------------------------------------------------------------------------
-- View 4: v_interaction_summary
-- View providing an aggregated interaction history for each contact.
-- -----------------------------------------------------------------------------
DROP VIEW IF EXISTS v_interaction_summary;

CREATE VIEW v_interaction_summary AS
SELECT 
    c.contact_id,
    CONCAT(c.first_name, ' ', c.last_name) AS full_name,
    c.job_title,
    COUNT(i.interaction_id) AS total_interactions,
    MAX(i.interaction_date) AS latest_interaction_date,
    COALESCE(
        GROUP_CONCAT(DISTINCT i.interaction_type ORDER BY i.interaction_type SEPARATOR ', '), 
        'None'
    ) AS interaction_channels
FROM 
    contacts c
LEFT JOIN 
    interactions i ON c.contact_id = i.contact_id
GROUP BY 
    c.contact_id, c.first_name, c.last_name, c.job_title;

-- -----------------------------------------------------------------------------
-- Demonstrating Queries on Views
-- -----------------------------------------------------------------------------

-- Query View 1: Search Directory for San Francisco contacts
SELECT full_name, job_title, organization_name, primary_phone, primary_email 
FROM v_contact_directory 
WHERE city = 'San Francisco';

-- Query View 2: Find all Tech/IT contacts
SELECT first_name, last_name, job_title, organization_name 
FROM v_contact_organization_details 
WHERE industry = 'Information Technology';

-- Query View 3: Find contacts belonging to 'Executive Clients' group
SELECT full_name, group_name, added_at 
FROM v_contact_groups_membership 
WHERE group_name = 'Executive Clients';

-- Query View 4: Top contacts by interactions
SELECT full_name, job_title, total_interactions, latest_interaction_date, interaction_channels
FROM v_interaction_summary
ORDER BY total_interactions DESC
LIMIT 5;
