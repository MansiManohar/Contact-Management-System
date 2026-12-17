-- =============================================================================
-- ADBMS Project: Contact Management System
-- Script 14: Transaction Management & ACID Atomicity Demonstration
-- DBMS: MySQL 8.x
-- =============================================================================

USE contact_management_system;

-- -----------------------------------------------------------------------------
-- Scenario 1: Successful Atomic Multi-Table Transaction (COMMIT)
-- Business Operation: Onboard a new contact along with their phone, email, 
-- and group membership in a single atomic transaction.
-- -----------------------------------------------------------------------------
START TRANSACTION;

-- Step 1.1: Insert new contact
INSERT INTO contacts (contact_id, first_name, last_name, date_of_birth, gender, job_title, organization_id)
VALUES (101, 'Seraphina', 'Vance', '1992-09-15', 'F', 'Chief Investment Officer', 8);

-- Step 1.2: Insert primary phone for the contact
INSERT INTO phones (contact_id, phone_number, phone_type, is_primary)
VALUES (101, '+1-415-555-8888', 'Work', TRUE);

-- Step 1.3: Insert primary email for the contact
INSERT INTO emails (contact_id, email_address, email_type, is_primary)
VALUES (101, 'seraphina.vance@starlightvc.com', 'Work', TRUE);

-- Step 1.4: Assign contact to 'Executive Clients' (group_id = 1)
INSERT INTO contact_group_members (contact_id, group_id)
VALUES (101, 1);

-- All operations succeeded without error -> Persist changes
COMMIT;

-- Verify Scenario 1 persistence
SELECT 
    c.contact_id, 
    CONCAT(c.first_name, ' ', c.last_name) AS contact_name, 
    p.phone_number, 
    e.email_address, 
    cg.group_name
FROM contacts c
JOIN phones p ON c.contact_id = p.contact_id
JOIN emails e ON c.contact_id = e.contact_id
JOIN contact_group_members cgm ON c.contact_id = cgm.contact_id
JOIN contact_groups cg ON cgm.group_id = cg.group_id
WHERE c.contact_id = 101;


-- -----------------------------------------------------------------------------
-- Scenario 2: Atomicity Failure and Rollback Demonstration (ROLLBACK)
-- Business Operation: Transfer contact 101 from 'Executive Clients' (1) to
-- an invalid non-existent group (999).
-- Demonstrates that failure in one step triggers ROLLBACK, leaving data pristine.
-- -----------------------------------------------------------------------------
START TRANSACTION;

-- Step 2.1: Remove contact from existing group (group_id = 1)
DELETE FROM contact_group_members 
WHERE contact_id = 101 AND group_id = 1;

-- Step 2.2: Attempt to insert contact into non-existent group_id = 999
-- In a real application or script, a foreign key violation or validation check fails here.
-- We simulate the failure detection and explicit rollback:
ROLLBACK;

-- Verify that contact 101 is STILL safely in group_id = 1 due to ROLLBACK
SELECT contact_id, group_id, added_at 
FROM contact_group_members 
WHERE contact_id = 101;


-- -----------------------------------------------------------------------------
-- Scenario 3: Partial Transaction Control Using SAVEPOINT
-- Business Operation: Insert note, savepoint, insert invalid/problematic note,
-- roll back to savepoint, and commit only valid note.
-- -----------------------------------------------------------------------------
START TRANSACTION;

-- Step 3.1: Add first note
INSERT INTO notes (contact_id, note_text)
VALUES (101, 'Valid Note 1: Introduced via venture partner reference.');

-- Step 3.2: Create Savepoint
SAVEPOINT note_stage_1;

-- Step 3.3: Add second note that represents an erroneous entry
INSERT INTO notes (contact_id, note_text)
VALUES (101, 'Erroneous Note 2: Draft text that should be cancelled.');

-- Step 3.4: Revert to Savepoint note_stage_1 (undoes Step 3.3 only)
ROLLBACK TO SAVEPOINT note_stage_1;

-- Step 3.5: Commit the transaction (persists Step 3.1, discards Step 3.3)
COMMIT;

-- Verify notes for contact 101: only Valid Note 1 exists!
SELECT note_id, contact_id, note_text, created_at 
FROM notes 
WHERE contact_id = 101;

-- Clean up demonstration record 101 to keep benchmark dataset pristine
DELETE FROM contacts WHERE contact_id = 101;
