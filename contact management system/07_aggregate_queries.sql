-- =============================================================================
-- ADBMS Project: Contact Management System
-- Script 07: Aggregate Queries & Group By
-- DBMS: MySQL 8.x
-- =============================================================================

USE contact_management_system;

-- -----------------------------------------------------------------------------
-- Query 1: Total number of contacts, phones, emails, and organizations
-- Demonstrates: COUNT(*)
-- -----------------------------------------------------------------------------
SELECT 
    (SELECT COUNT(*) FROM contacts) AS total_contacts,
    (SELECT COUNT(*) FROM phones) AS total_phones,
    (SELECT COUNT(*) FROM emails) AS total_emails,
    (SELECT COUNT(*) FROM organizations) AS total_organizations;

-- -----------------------------------------------------------------------------
-- Query 2: Number of contacts in each group
-- Demonstrates: COUNT, JOIN, GROUP BY, ORDER BY
-- -----------------------------------------------------------------------------
SELECT 
    cg.group_id,
    cg.group_name,
    COUNT(cgm.contact_id) AS total_members
FROM 
    contact_groups cg
LEFT JOIN 
    contact_group_members cgm ON cg.group_id = cgm.group_id
GROUP BY 
    cg.group_id, cg.group_name
ORDER BY 
    total_members DESC;

-- -----------------------------------------------------------------------------
-- Query 3: Number of contacts in each organization
-- Demonstrates: COUNT, JOIN, GROUP BY
-- -----------------------------------------------------------------------------
SELECT 
    o.organization_id,
    o.organization_name,
    o.industry,
    COUNT(c.contact_id) AS contact_count
FROM 
    organizations o
LEFT JOIN 
    contacts c ON o.organization_id = c.organization_id
GROUP BY 
    o.organization_id, o.organization_name, o.industry
ORDER BY 
    contact_count DESC;

-- -----------------------------------------------------------------------------
-- Query 4: Groups having more than 5 members
-- Demonstrates: GROUP BY with HAVING clause
-- -----------------------------------------------------------------------------
SELECT 
    cg.group_name,
    COUNT(cgm.contact_id) AS member_count
FROM 
    contact_groups cg
JOIN 
    contact_group_members cgm ON cg.group_id = cgm.group_id
GROUP BY 
    cg.group_id, cg.group_name
HAVING 
    COUNT(cgm.contact_id) >= 5
ORDER BY 
    member_count DESC;

-- -----------------------------------------------------------------------------
-- Query 5: Organizations having 2 or more contacts
-- Demonstrates: GROUP BY with HAVING
-- -----------------------------------------------------------------------------
SELECT 
    o.organization_name,
    COUNT(c.contact_id) AS contact_count
FROM 
    organizations o
JOIN 
    contacts c ON o.organization_id = c.organization_id
GROUP BY 
    o.organization_id, o.organization_name
HAVING 
    COUNT(c.contact_id) >= 2
ORDER BY 
    contact_count DESC;

-- -----------------------------------------------------------------------------
-- Query 6: Average number of interactions per contact
-- Demonstrates: AVG, COUNT, subquery aggregation
-- -----------------------------------------------------------------------------
SELECT 
    ROUND(AVG(interaction_count), 2) AS avg_interactions_per_contact,
    MAX(interaction_count) AS max_interactions_single_contact,
    MIN(interaction_count) AS min_interactions_single_contact
FROM (
    SELECT 
        c.contact_id, 
        COUNT(i.interaction_id) AS interaction_count
    FROM 
        contacts c
    LEFT JOIN 
        interactions i ON c.contact_id = i.contact_id
    GROUP BY 
        c.contact_id
) AS contact_interaction_summary;

-- -----------------------------------------------------------------------------
-- Query 7: Organization having the highest number of contacts
-- Demonstrates: Aggregate with ORDER BY and LIMIT
-- -----------------------------------------------------------------------------
SELECT 
    o.organization_id,
    o.organization_name,
    COUNT(c.contact_id) AS total_contacts
FROM 
    organizations o
JOIN 
    contacts c ON o.organization_id = c.organization_id
GROUP BY 
    o.organization_id, o.organization_name
ORDER BY 
    total_contacts DESC
LIMIT 1;

-- -----------------------------------------------------------------------------
-- Query 8: Summary of interactions by interaction type
-- Demonstrates: COUNT, GROUP BY
-- -----------------------------------------------------------------------------
SELECT 
    interaction_type,
    COUNT(*) AS total_count,
    ROUND((COUNT(*) * 100.0 / (SELECT COUNT(*) FROM interactions)), 1) AS percentage
FROM 
    interactions
GROUP BY 
    interaction_type
ORDER BY 
    total_count DESC;

-- -----------------------------------------------------------------------------
-- Query 9: Age statistics across all contacts
-- Demonstrates: MIN, MAX, AVG with TIMESTAMPDIFF
-- -----------------------------------------------------------------------------
SELECT 
    MIN(TIMESTAMPDIFF(YEAR, date_of_birth, CURDATE())) AS youngest_contact_age,
    MAX(TIMESTAMPDIFF(YEAR, date_of_birth, CURDATE())) AS oldest_contact_age,
    ROUND(AVG(TIMESTAMPDIFF(YEAR, date_of_birth, CURDATE())), 1) AS average_contact_age
FROM 
    contacts
WHERE 
    date_of_birth IS NOT NULL;
