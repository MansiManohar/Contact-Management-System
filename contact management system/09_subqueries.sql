-- =============================================================================
-- ADBMS Project: Contact Management System
-- Script 09: Nested Queries, Subqueries & Correlated Subqueries
-- DBMS: MySQL 8.x
-- =============================================================================

USE contact_management_system;

-- -----------------------------------------------------------------------------
-- Subquery 1: Contacts belonging to the organization with the highest contacts
-- Demonstrates: Scalar subquery with IN clause
-- -----------------------------------------------------------------------------
SELECT 
    c.contact_id,
    CONCAT(c.first_name, ' ', c.last_name) AS full_name,
    c.job_title,
    o.organization_name
FROM 
    contacts c
JOIN 
    organizations o ON c.organization_id = o.organization_id
WHERE 
    c.organization_id = (
        SELECT organization_id
        FROM contacts
        WHERE organization_id IS NOT NULL
        GROUP BY organization_id
        ORDER BY COUNT(*) DESC
        LIMIT 1
    );

-- -----------------------------------------------------------------------------
-- Subquery 2: Contacts having more interactions than the average contact
-- Demonstrates: Aggregated subquery comparison in WHERE clause
-- -----------------------------------------------------------------------------
SELECT 
    c.contact_id,
    CONCAT(c.first_name, ' ', c.last_name) AS full_name,
    COUNT(i.interaction_id) AS total_interactions
FROM 
    contacts c
JOIN 
    interactions i ON c.contact_id = i.contact_id
GROUP BY 
    c.contact_id, c.first_name, c.last_name
HAVING 
    COUNT(i.interaction_id) > (
        SELECT AVG(cnt)
        FROM (
            SELECT COUNT(interaction_id) AS cnt
            FROM interactions
            GROUP BY contact_id
        ) AS avg_tbl
    )
ORDER BY 
    total_interactions DESC;

-- -----------------------------------------------------------------------------
-- Subquery 3: Organizations having more contacts than the average organization
-- Demonstrates: Subquery inside HAVING clause
-- -----------------------------------------------------------------------------
SELECT 
    o.organization_id,
    o.organization_name,
    COUNT(c.contact_id) AS contact_count
FROM 
    organizations o
JOIN 
    contacts c ON o.organization_id = c.organization_id
GROUP BY 
    o.organization_id, o.organization_name
HAVING 
    COUNT(c.contact_id) > (
        SELECT AVG(sub_count)
        FROM (
            SELECT COUNT(contact_id) AS sub_count
            FROM contacts
            WHERE organization_id IS NOT NULL
            GROUP BY organization_id
        ) AS org_stats
    )
ORDER BY 
    contact_count DESC;

-- -----------------------------------------------------------------------------
-- Subquery 4: Contacts in groups containing more than 6 members
-- Demonstrates: IN (subquery with GROUP BY and HAVING)
-- -----------------------------------------------------------------------------
SELECT DISTINCT 
    c.contact_id,
    CONCAT(c.first_name, ' ', c.last_name) AS contact_name,
    c.job_title
FROM 
    contacts c
JOIN 
    contact_group_members cgm ON c.contact_id = cgm.contact_id
WHERE 
    cgm.group_id IN (
        SELECT group_id
        FROM contact_group_members
        GROUP BY group_id
        HAVING COUNT(contact_id) >= 6
    )
ORDER BY 
    c.contact_id;

-- -----------------------------------------------------------------------------
-- Subquery 5: Correlated Subquery with EXISTS
-- Find contacts who have at least one logged interaction in 2024
-- -----------------------------------------------------------------------------
SELECT 
    c.contact_id,
    CONCAT(c.first_name, ' ', c.last_name) AS contact_name,
    c.job_title
FROM 
    contacts c
WHERE EXISTS (
    SELECT 1 
    FROM interactions i 
    WHERE i.contact_id = c.contact_id 
      AND i.interaction_date >= '2024-01-01'
)
ORDER BY 
    c.contact_id;

-- -----------------------------------------------------------------------------
-- Subquery 6: Correlated Subquery with NOT EXISTS
-- Find contacts who have NEVER had any logged interaction
-- -----------------------------------------------------------------------------
SELECT 
    c.contact_id,
    CONCAT(c.first_name, ' ', c.last_name) AS contact_name,
    c.job_title
FROM 
    contacts c
WHERE NOT EXISTS (
    SELECT 1 
    FROM interactions i 
    WHERE i.contact_id = c.contact_id
)
ORDER BY 
    c.contact_id;

-- -----------------------------------------------------------------------------
-- Subquery 7: Subquery in SELECT clause (Derived Attribute / Column)
-- Display each contact with their total number of phone numbers and notes
-- -----------------------------------------------------------------------------
SELECT 
    c.contact_id,
    CONCAT(c.first_name, ' ', c.last_name) AS contact_name,
    (SELECT COUNT(*) FROM phones p WHERE p.contact_id = c.contact_id) AS total_phones,
    (SELECT COUNT(*) FROM emails e WHERE e.contact_id = c.contact_id) AS total_emails,
    (SELECT COUNT(*) FROM notes n WHERE n.contact_id = c.contact_id) AS total_notes
FROM 
    contacts c
ORDER BY 
    c.contact_id
LIMIT 10;
