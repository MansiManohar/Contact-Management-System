-- =============================================================================
-- ADBMS Project: Contact Management System
-- Script 08: SQL JOIN Operations
-- DBMS: MySQL 8.x
-- =============================================================================

USE contact_management_system;

-- -----------------------------------------------------------------------------
-- 1. INNER JOIN
-- Display contacts along with their assigned organization details.
-- Excludes contacts without an organization.
-- -----------------------------------------------------------------------------
SELECT 
    c.contact_id,
    CONCAT(c.first_name, ' ', c.last_name) AS full_name,
    c.job_title,
    o.organization_name,
    o.industry,
    o.city AS organization_city
FROM 
    contacts c
INNER JOIN 
    organizations o ON c.organization_id = o.organization_id
ORDER BY 
    o.organization_name, c.last_name;

-- -----------------------------------------------------------------------------
-- 2. LEFT OUTER JOIN
-- Display ALL contacts, including independent consultants and individuals 
-- who have NO organization assigned (organization_id IS NULL).
-- -----------------------------------------------------------------------------
SELECT 
    c.contact_id,
    CONCAT(c.first_name, ' ', c.last_name) AS full_name,
    c.job_title,
    COALESCE(o.organization_name, 'Independent / None') AS organization_name,
    COALESCE(o.industry, 'N/A') AS industry
FROM 
    contacts c
LEFT JOIN 
    organizations o ON c.organization_id = o.organization_id
ORDER BY 
    c.contact_id;

-- -----------------------------------------------------------------------------
-- 3. RIGHT OUTER JOIN
-- Display ALL organizations, even if an organization currently has NO contacts
-- assigned to it in the system.
-- -----------------------------------------------------------------------------
SELECT 
    o.organization_id,
    o.organization_name,
    o.industry,
    CONCAT(c.first_name, ' ', c.last_name) AS contact_name,
    c.job_title
FROM 
    contacts c
RIGHT JOIN 
    organizations o ON c.organization_id = o.organization_id
ORDER BY 
    o.organization_id, c.last_name;

-- -----------------------------------------------------------------------------
-- 4. JOIN via Bridge Table (Many-to-Many M:N resolution)
-- Display contacts and the specific groups they belong to.
-- -----------------------------------------------------------------------------
SELECT 
    c.contact_id,
    CONCAT(c.first_name, ' ', c.last_name) AS contact_name,
    cg.group_name,
    cg.description AS group_description,
    cgm.added_at
FROM 
    contacts c
INNER JOIN 
    contact_group_members cgm ON c.contact_id = cgm.contact_id
INNER JOIN 
    contact_groups cg ON cgm.group_id = cg.group_id
ORDER BY 
    c.contact_id, cg.group_name;

-- -----------------------------------------------------------------------------
-- 5. Multi-Table Complex JOIN
-- Comprehensive Master Contact Directory joining 5 tables:
-- contacts + organizations + primary phone + primary email + primary address
-- -----------------------------------------------------------------------------
SELECT 
    c.contact_id,
    CONCAT(c.first_name, ' ', c.last_name) AS contact_name,
    c.job_title,
    COALESCE(o.organization_name, 'Independent') AS organization,
    p.phone_number AS primary_phone,
    e.email_address AS primary_email,
    CONCAT(a.city, ', ', a.state) AS location
FROM 
    contacts c
LEFT JOIN 
    organizations o ON c.organization_id = o.organization_id
LEFT JOIN 
    phones p ON c.contact_id = p.contact_id AND p.is_primary = TRUE
LEFT JOIN 
    emails e ON c.contact_id = e.contact_id AND e.is_primary = TRUE
LEFT JOIN 
    addresses a ON c.contact_id = a.contact_id AND a.address_type = 'Work'
ORDER BY 
    c.contact_id;

-- -----------------------------------------------------------------------------
-- 6. CROSS JOIN
-- Meaningful scenario: Cartesian product of contact groups and interaction types
-- to generate a planning matrix for outreach channels per category.
-- -----------------------------------------------------------------------------
SELECT 
    cg.group_name,
    types.interaction_type,
    COUNT(i.interaction_id) AS recorded_interactions
FROM 
    contact_groups cg
CROSS JOIN 
    (SELECT 'Call' AS interaction_type 
     UNION SELECT 'Email' 
     UNION SELECT 'Meeting' 
     UNION SELECT 'Video Conference') AS types
LEFT JOIN 
    contact_group_members cgm ON cg.group_id = cgm.group_id
LEFT JOIN 
    interactions i ON cgm.contact_id = i.contact_id AND i.interaction_type = types.interaction_type
GROUP BY 
    cg.group_name, types.interaction_type
ORDER BY 
    cg.group_name, types.interaction_type;
