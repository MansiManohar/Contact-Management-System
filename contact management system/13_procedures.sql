-- =============================================================================
-- ADBMS Project: Contact Management System
-- Script 13: Stored Procedures
-- DBMS: MySQL 8.x
-- =============================================================================

USE contact_management_system;

DELIMITER $$

-- -----------------------------------------------------------------------------
-- Procedure 1: sp_add_contact
-- Inserts a new contact into the database and returns the generated contact_id.
-- -----------------------------------------------------------------------------
DROP PROCEDURE IF EXISTS sp_add_contact$$

CREATE PROCEDURE sp_add_contact(
    IN  p_first_name      VARCHAR(50),
    IN  p_last_name       VARCHAR(50),
    IN  p_date_of_birth   DATE,
    IN  p_gender          ENUM('M', 'F', 'Other'),
    IN  p_job_title       VARCHAR(60),
    IN  p_organization_id INT,
    OUT p_new_contact_id  INT
)
BEGIN
    INSERT INTO contacts (
        first_name, 
        last_name, 
        date_of_birth, 
        gender, 
        job_title, 
        organization_id
    ) VALUES (
        p_first_name, 
        p_last_name, 
        p_date_of_birth, 
        p_gender, 
        p_job_title, 
        p_organization_id
    );

    SET p_new_contact_id = LAST_INSERT_ID();
END$$

-- -----------------------------------------------------------------------------
-- Procedure 2: sp_search_contacts_by_name
-- Searches for contacts matching a first or last name prefix or substring.
-- -----------------------------------------------------------------------------
DROP PROCEDURE IF EXISTS sp_search_contacts_by_name$$

CREATE PROCEDURE sp_search_contacts_by_name(
    IN p_search_term VARCHAR(50)
)
BEGIN
    SELECT 
        c.contact_id,
        CONCAT(c.first_name, ' ', c.last_name) AS full_name,
        c.job_title,
        COALESCE(o.organization_name, 'Independent') AS organization,
        p.phone_number AS primary_phone,
        e.email_address AS primary_email
    FROM 
        contacts c
    LEFT JOIN 
        organizations o ON c.organization_id = o.organization_id
    LEFT JOIN 
        phones p ON c.contact_id = p.contact_id AND p.is_primary = TRUE
    LEFT JOIN 
        emails e ON c.contact_id = e.contact_id AND e.is_primary = TRUE
    WHERE 
        c.first_name LIKE CONCAT('%', p_search_term, '%')
        OR c.last_name LIKE CONCAT('%', p_search_term, '%')
    ORDER BY 
        c.last_name, c.first_name;
END$$

-- -----------------------------------------------------------------------------
-- Procedure 3: sp_update_contact
-- Updates personal and employment information for an existing contact.
-- -----------------------------------------------------------------------------
DROP PROCEDURE IF EXISTS sp_update_contact$$

CREATE PROCEDURE sp_update_contact(
    IN p_contact_id      INT,
    IN p_first_name      VARCHAR(50),
    IN p_last_name       VARCHAR(50),
    IN p_job_title       VARCHAR(60),
    IN p_organization_id INT
)
BEGIN
    DECLARE v_exists INT;

    SELECT COUNT(*) INTO v_exists FROM contacts WHERE contact_id = p_contact_id;

    IF v_exists = 0 THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Error: Contact ID does not exist.';
    ELSE
        UPDATE contacts
        SET first_name = p_first_name,
            last_name = p_last_name,
            job_title = p_job_title,
            organization_id = p_organization_id
        WHERE contact_id = p_contact_id;
        
        SELECT CONCAT('Contact ', p_contact_id, ' successfully updated.') AS status_message;
    END IF;
END$$

-- -----------------------------------------------------------------------------
-- Procedure 4: sp_delete_contact_safe
-- Safely deletes a contact after checking existence; relies on ON DELETE CASCADE
-- for relational child cleanup in phones, emails, addresses, notes, etc.
-- -----------------------------------------------------------------------------
DROP PROCEDURE IF EXISTS sp_delete_contact_safe$$

CREATE PROCEDURE sp_delete_contact_safe(
    IN p_contact_id INT
)
BEGIN
    DECLARE v_exists INT;

    SELECT COUNT(*) INTO v_exists FROM contacts WHERE contact_id = p_contact_id;

    IF v_exists = 0 THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Error: Cannot delete non-existent contact.';
    ELSE
        DELETE FROM contacts WHERE contact_id = p_contact_id;
        SELECT CONCAT('Contact ', p_contact_id, ' and all related child records safely deleted.') AS status_message;
    END IF;
END$$

-- -----------------------------------------------------------------------------
-- Procedure 5: sp_get_contact_summary
-- Generates a multi-section comprehensive dossier for a given contact.
-- -----------------------------------------------------------------------------
DROP PROCEDURE IF EXISTS sp_get_contact_summary$$

CREATE PROCEDURE sp_get_contact_summary(
    IN p_contact_id INT
)
BEGIN
    -- Section A: Primary Profile
    SELECT 
        c.contact_id,
        CONCAT(c.first_name, ' ', c.last_name) AS full_name,
        c.date_of_birth,
        c.gender,
        c.job_title,
        COALESCE(o.organization_name, 'None / Independent') AS organization,
        c.created_at
    FROM contacts c
    LEFT JOIN organizations o ON c.organization_id = o.organization_id
    WHERE c.contact_id = p_contact_id;

    -- Section B: Associated Phones
    SELECT phone_type, phone_number, is_primary 
    FROM phones 
    WHERE contact_id = p_contact_id;

    -- Section C: Associated Emails
    SELECT email_type, email_address, is_primary 
    FROM emails 
    WHERE contact_id = p_contact_id;

    -- Section D: Assigned Groups
    SELECT cg.group_name, cgm.added_at
    FROM contact_group_members cgm
    JOIN contact_groups cg ON cgm.group_id = cg.group_id
    WHERE cgm.contact_id = p_contact_id;

    -- Section E: Logged Interactions
    SELECT interaction_type, interaction_date, description
    FROM interactions
    WHERE contact_id = p_contact_id
    ORDER BY interaction_date DESC;
END$$

DELIMITER ;

-- -----------------------------------------------------------------------------
-- Demonstrating Stored Procedure Invocations
-- -----------------------------------------------------------------------------

-- Demo 1: Add a new contact using sp_add_contact
CALL sp_add_contact(
    'Trevor', 
    'Noah', 
    '1984-02-20', 
    'M', 
    'Executive Producer', 
    4, 
    @created_id
);
SELECT @created_id AS newly_inserted_contact_id;

-- Demo 2: Search contacts by substring using sp_search_contacts_by_name
CALL sp_search_contacts_by_name('Chen');
CALL sp_search_contacts_by_name('Alex');

-- Demo 3: Update contact details using sp_update_contact
CALL sp_update_contact(@created_id, 'Trevor', 'Noah', 'Managing Partner', 4);

-- Demo 4: Get complete contact dossier using sp_get_contact_summary
CALL sp_get_contact_summary(1);

-- Demo 5: Safely delete the temporary added contact using sp_delete_contact_safe
CALL sp_delete_contact_safe(@created_id);
