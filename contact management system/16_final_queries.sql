-- =============================================================================
-- ADBMS Project: Contact Management System
-- Script 16: Comprehensive Analytical Queries
-- DBMS: MySQL 8.x
-- =============================================================================

USE contact_management_system;

-- -----------------------------------------------------------------------------
-- Query 1: Organization with the highest number of contacts
-- -----------------------------------------------------------------------------
SELECT 
    o.organization_id,
    o.organization_name,
    o.industry,
    COUNT(c.contact_id) AS total_contacts
FROM organizations o
JOIN contacts c ON o.organization_id = c.organization_id
GROUP BY o.organization_id, o.organization_name, o.industry
ORDER BY total_contacts DESC
LIMIT 1;

-- -----------------------------------------------------------------------------
-- Query 2: Group with the highest number of members
-- -----------------------------------------------------------------------------
SELECT 
    cg.group_id,
    cg.group_name,
    cg.description,
    COUNT(cgm.contact_id) AS total_members
FROM contact_groups cg
JOIN contact_group_members cgm ON cg.group_id = cgm.group_id
GROUP BY cg.group_id, cg.group_name, cg.description
ORDER BY total_members DESC
LIMIT 1;

-- -----------------------------------------------------------------------------
-- Query 3: Contacts without email addresses
-- -----------------------------------------------------------------------------
SELECT 
    c.contact_id,
    CONCAT(c.first_name, ' ', c.last_name) AS full_name,
    c.job_title,
    COALESCE(o.organization_name, 'Independent') AS organization
FROM contacts c
LEFT JOIN emails e ON c.contact_id = e.contact_id
LEFT JOIN organizations o ON c.organization_id = o.organization_id
WHERE e.email_id IS NULL;

-- -----------------------------------------------------------------------------
-- Query 4: Contacts without phone numbers
-- -----------------------------------------------------------------------------
SELECT 
    c.contact_id,
    CONCAT(c.first_name, ' ', c.last_name) AS full_name,
    c.job_title,
    COALESCE(o.organization_name, 'Independent') AS organization
FROM contacts c
LEFT JOIN phones p ON c.contact_id = p.contact_id
LEFT JOIN organizations o ON c.organization_id = o.organization_id
WHERE p.phone_id IS NULL;

-- -----------------------------------------------------------------------------
-- Query 5: Contacts with the highest number of interactions
-- -----------------------------------------------------------------------------
SELECT 
    c.contact_id,
    CONCAT(c.first_name, ' ', c.last_name) AS full_name,
    c.job_title,
    COUNT(i.interaction_id) AS interaction_count
FROM contacts c
JOIN interactions i ON c.contact_id = i.contact_id
GROUP BY c.contact_id, c.first_name, c.last_name, c.job_title
ORDER BY interaction_count DESC
LIMIT 5;

-- -----------------------------------------------------------------------------
-- Query 6: Most frequently used organization (highest contact affiliation)
-- -----------------------------------------------------------------------------
SELECT 
    o.organization_name,
    o.industry,
    COUNT(c.contact_id) AS affiliated_contacts,
    ROUND((COUNT(c.contact_id) * 100.0 / (SELECT COUNT(*) FROM contacts)), 2) AS pct_of_all_contacts
FROM organizations o
LEFT JOIN contacts c ON o.organization_id = c.organization_id
GROUP BY o.organization_id, o.organization_name, o.industry
ORDER BY affiliated_contacts DESC;

-- -----------------------------------------------------------------------------
-- Query 7: Contacts grouped by city
-- -----------------------------------------------------------------------------
SELECT 
    a.city,
    a.state,
    COUNT(DISTINCT c.contact_id) AS contact_count,
    GROUP_CONCAT(DISTINCT CONCAT(c.first_name, ' ', c.last_name) ORDER BY c.last_name SEPARATOR '; ') AS contact_names
FROM addresses a
JOIN contacts c ON a.contact_id = c.contact_id
GROUP BY a.city, a.state
ORDER BY contact_count DESC, a.city ASC;

-- -----------------------------------------------------------------------------
-- Query 8: Contacts grouped by state
-- -----------------------------------------------------------------------------
SELECT 
    a.state,
    COUNT(DISTINCT c.contact_id) AS total_contacts
FROM addresses a
JOIN contacts c ON a.contact_id = c.contact_id
GROUP BY a.state
ORDER BY total_contacts DESC;

-- -----------------------------------------------------------------------------
-- Query 9: Number of contacts added per month
-- -----------------------------------------------------------------------------
SELECT 
    DATE_FORMAT(created_at, '%Y-%m') AS creation_month,
    COUNT(*) AS new_contacts_added
FROM contacts
GROUP BY DATE_FORMAT(created_at, '%Y-%m')
ORDER BY creation_month ASC;

-- -----------------------------------------------------------------------------
-- Query 10: Contacts with multiple phone numbers
-- -----------------------------------------------------------------------------
SELECT 
    c.contact_id,
    CONCAT(c.first_name, ' ', c.last_name) AS full_name,
    COUNT(p.phone_id) AS phone_count,
    GROUP_CONCAT(CONCAT(p.phone_type, ': ', p.phone_number) SEPARATOR ' | ') AS phone_numbers
FROM contacts c
JOIN phones p ON c.contact_id = p.contact_id
GROUP BY c.contact_id, c.first_name, c.last_name
HAVING COUNT(p.phone_id) > 1
ORDER BY phone_count DESC;

-- -----------------------------------------------------------------------------
-- Query 11: Contacts with multiple email addresses
-- -----------------------------------------------------------------------------
SELECT 
    c.contact_id,
    CONCAT(c.first_name, ' ', c.last_name) AS full_name,
    COUNT(e.email_id) AS email_count,
    GROUP_CONCAT(CONCAT(e.email_type, ': ', e.email_address) SEPARATOR ' | ') AS email_addresses
FROM contacts c
JOIN emails e ON c.contact_id = e.contact_id
GROUP BY c.contact_id, c.first_name, c.last_name
HAVING COUNT(e.email_id) > 1
ORDER BY email_count DESC;

-- -----------------------------------------------------------------------------
-- Query 12: Contacts with no interaction history (Cold Contacts)
-- -----------------------------------------------------------------------------
SELECT 
    c.contact_id,
    CONCAT(c.first_name, ' ', c.last_name) AS full_name,
    c.job_title,
    COALESCE(o.organization_name, 'Independent') AS organization
FROM contacts c
LEFT JOIN interactions i ON c.contact_id = i.contact_id
LEFT JOIN organizations o ON c.organization_id = o.organization_id
WHERE i.interaction_id IS NULL
ORDER BY c.contact_id;

-- -----------------------------------------------------------------------------
-- Query 13: Contacts whose interaction count is above average
-- -----------------------------------------------------------------------------
SELECT 
    c.contact_id,
    CONCAT(c.first_name, ' ', c.last_name) AS full_name,
    COUNT(i.interaction_id) AS interaction_count
FROM contacts c
JOIN interactions i ON c.contact_id = i.contact_id
GROUP BY c.contact_id, c.first_name, c.last_name
HAVING COUNT(i.interaction_id) > (
    SELECT AVG(cnt) FROM (
        SELECT COUNT(interaction_id) AS cnt 
        FROM interactions 
        GROUP BY contact_id
    ) AS interaction_averages
)
ORDER BY interaction_count DESC;

-- -----------------------------------------------------------------------------
-- Query 14: Organizations having more than 2 contacts (Ranked distribution)
-- -----------------------------------------------------------------------------
SELECT 
    o.organization_id,
    o.organization_name,
    o.industry,
    COUNT(c.contact_id) AS total_contacts
FROM organizations o
JOIN contacts c ON o.organization_id = c.organization_id
GROUP BY o.organization_id, o.organization_name, o.industry
HAVING COUNT(c.contact_id) >= 2
ORDER BY total_contacts DESC;

-- -----------------------------------------------------------------------------
-- Query 15: Groups having more than 5 members
-- -----------------------------------------------------------------------------
SELECT 
    cg.group_id,
    cg.group_name,
    COUNT(cgm.contact_id) AS member_count
FROM contact_groups cg
JOIN contact_group_members cgm ON cg.group_id = cgm.group_id
GROUP BY cg.group_id, cg.group_name
HAVING COUNT(cgm.contact_id) >= 5
ORDER BY member_count DESC;
