-- =============================================================================
-- ADBMS Project: Contact Management System
-- Script 15: Final Dataset Integrity Validation
-- DBMS: MySQL 8.x
-- =============================================================================

USE contact_management_system;

-- -----------------------------------------------------------------------------
-- 1. Entity Population & Record Count Audit
-- -----------------------------------------------------------------------------
SELECT 'Total Organizations' AS entity_metric, COUNT(*) AS record_count FROM organizations
UNION ALL
SELECT 'Total Contacts', COUNT(*) FROM contacts
UNION ALL
SELECT 'Total Phone Records', COUNT(*) FROM phones
UNION ALL
SELECT 'Total Email Records', COUNT(*) FROM emails
UNION ALL
SELECT 'Total Physical Addresses', COUNT(*) FROM addresses
UNION ALL
SELECT 'Total Contact Groups', COUNT(*) FROM contact_groups
UNION ALL
SELECT 'Total Group Memberships', COUNT(*) FROM contact_group_members
UNION ALL
SELECT 'Total Notes', COUNT(*) FROM notes
UNION ALL
SELECT 'Total Logged Interactions', COUNT(*) FROM interactions;

-- -----------------------------------------------------------------------------
-- 2. Foreign Key & Orphan Record Audit (Must return 0 for all checks)
-- -----------------------------------------------------------------------------

-- Check 2.1: Orphaned Phones (phones referencing non-existent contact_id)
SELECT COUNT(*) AS orphan_phones_count
FROM phones p
LEFT JOIN contacts c ON p.contact_id = c.contact_id
WHERE c.contact_id IS NULL;

-- Check 2.2: Orphaned Emails (emails referencing non-existent contact_id)
SELECT COUNT(*) AS orphan_emails_count
FROM emails e
LEFT JOIN contacts c ON e.contact_id = c.contact_id
WHERE c.contact_id IS NULL;

-- Check 2.3: Orphaned Addresses
SELECT COUNT(*) AS orphan_addresses_count
FROM addresses a
LEFT JOIN contacts c ON a.contact_id = c.contact_id
WHERE c.contact_id IS NULL;

-- Check 2.4: Orphaned Notes
SELECT COUNT(*) AS orphan_notes_count
FROM notes n
LEFT JOIN contacts c ON n.contact_id = c.contact_id
WHERE c.contact_id IS NULL;

-- Check 2.5: Orphaned Interactions
SELECT COUNT(*) AS orphan_interactions_count
FROM interactions i
LEFT JOIN contacts c ON i.contact_id = c.contact_id
WHERE c.contact_id IS NULL;

-- Check 2.6: Orphaned Group Memberships (invalid contact or invalid group)
SELECT COUNT(*) AS orphan_memberships_count
FROM contact_group_members cgm
LEFT JOIN contacts c ON cgm.contact_id = c.contact_id
LEFT JOIN contact_groups cg ON cgm.group_id = cg.group_id
WHERE c.contact_id IS NULL OR cg.group_id IS NULL;

-- Check 2.7: Contacts with invalid foreign key organization_id
SELECT COUNT(*) AS invalid_org_fk_count
FROM contacts c
LEFT JOIN organizations o ON c.organization_id = o.organization_id
WHERE c.organization_id IS NOT NULL AND o.organization_id IS NULL;

-- -----------------------------------------------------------------------------
-- 3. Uniqueness and Duplication Audit
-- -----------------------------------------------------------------------------

-- Check 3.1: Duplicate Phone Numbers
SELECT phone_number, COUNT(*) AS occurrences
FROM phones
GROUP BY phone_number
HAVING COUNT(*) > 1;

-- Check 3.2: Duplicate Email Addresses
SELECT email_address, COUNT(*) AS occurrences
FROM emails
GROUP BY LOWER(email_address)
HAVING COUNT(*) > 1;

-- Check 3.3: Duplicate Group Names
SELECT group_name, COUNT(*) AS occurrences
FROM contact_groups
GROUP BY group_name
HAVING COUNT(*) > 1;

-- -----------------------------------------------------------------------------
-- 4. Mandatory NOT NULL & Domain Constraint Audit
-- -----------------------------------------------------------------------------
SELECT 
    SUM(CASE WHEN first_name IS NULL OR TRIM(first_name) = '' THEN 1 ELSE 0 END) AS invalid_first_names,
    SUM(CASE WHEN last_name IS NULL OR TRIM(last_name) = '' THEN 1 ELSE 0 END) AS invalid_last_names,
    SUM(CASE WHEN date_of_birth > CURDATE() THEN 1 ELSE 0 END) AS future_birth_dates
FROM contacts;

-- -----------------------------------------------------------------------------
-- 5. Primary Contact Channel Consistency Check
-- Ensure no contact has more than ONE primary phone or ONE primary email
-- -----------------------------------------------------------------------------
SELECT contact_id, COUNT(*) AS primary_phone_count
FROM phones
WHERE is_primary = TRUE
GROUP BY contact_id
HAVING COUNT(*) > 1;

SELECT contact_id, COUNT(*) AS primary_email_count
FROM emails
WHERE is_primary = TRUE
GROUP BY contact_id
HAVING COUNT(*) > 1;
