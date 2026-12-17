-- =============================================================================
-- ADBMS Project: Contact Management System
-- Script 12: Stored Functions
-- DBMS: MySQL 8.x
-- =============================================================================

USE contact_management_system;

DELIMITER $$

-- -----------------------------------------------------------------------------
-- Function 1: fn_get_full_name
-- Returns a contact's formatted full name given their contact_id.
-- -----------------------------------------------------------------------------
DROP FUNCTION IF EXISTS fn_get_full_name$$

CREATE FUNCTION fn_get_full_name(p_contact_id INT)
RETURNS VARCHAR(120)
DETERMINISTIC
READS SQL DATA
BEGIN
    DECLARE v_full_name VARCHAR(120);

    SELECT CONCAT(first_name, ' ', last_name)
    INTO v_full_name
    FROM contacts
    WHERE contact_id = p_contact_id;

    RETURN COALESCE(v_full_name, 'Contact Not Found');
END$$

-- -----------------------------------------------------------------------------
-- Function 2: fn_get_contact_age
-- Calculates and returns a contact's current age in years from date_of_birth.
-- -----------------------------------------------------------------------------
DROP FUNCTION IF EXISTS fn_get_contact_age$$

CREATE FUNCTION fn_get_contact_age(p_contact_id INT)
RETURNS INT
DETERMINISTIC
READS SQL DATA
BEGIN
    DECLARE v_age INT;

    SELECT TIMESTAMPDIFF(YEAR, date_of_birth, CURDATE())
    INTO v_age
    FROM contacts
    WHERE contact_id = p_contact_id;

    RETURN v_age;
END$$

-- -----------------------------------------------------------------------------
-- Function 3: fn_get_interaction_count
-- Computes the total number of logged communications/interactions for a contact.
-- -----------------------------------------------------------------------------
DROP FUNCTION IF EXISTS fn_get_interaction_count$$

CREATE FUNCTION fn_get_interaction_count(p_contact_id INT)
RETURNS INT
DETERMINISTIC
READS SQL DATA
BEGIN
    DECLARE v_count INT DEFAULT 0;

    SELECT COUNT(*)
    INTO v_count
    FROM interactions
    WHERE contact_id = p_contact_id;

    RETURN v_count;
END$$

-- -----------------------------------------------------------------------------
-- Function 4: fn_get_primary_email
-- Helper function to return primary email or default placeholder.
-- -----------------------------------------------------------------------------
DROP FUNCTION IF EXISTS fn_get_primary_email$$

CREATE FUNCTION fn_get_primary_email(p_contact_id INT)
RETURNS VARCHAR(100)
DETERMINISTIC
READS SQL DATA
BEGIN
    DECLARE v_email VARCHAR(100);

    SELECT email_address
    INTO v_email
    FROM emails
    WHERE contact_id = p_contact_id AND is_primary = TRUE
    LIMIT 1;

    RETURN COALESCE(v_email, 'No Primary Email');
END$$

DELIMITER ;

-- -----------------------------------------------------------------------------
-- Function Demonstrations using SELECT Statements
-- -----------------------------------------------------------------------------

-- Demo 1: Calling fn_get_full_name for specific contacts
SELECT 
    contact_id, 
    fn_get_full_name(contact_id) AS computed_full_name 
FROM 
    contacts 
WHERE 
    contact_id IN (1, 2, 3, 4, 5);

-- Demo 2: Calling fn_get_contact_age
SELECT 
    contact_id, 
    fn_get_full_name(contact_id) AS full_name,
    date_of_birth,
    fn_get_contact_age(contact_id) AS age_years
FROM 
    contacts
WHERE 
    contact_id BETWEEN 1 AND 8;

-- Demo 3: Calling fn_get_interaction_count and fn_get_primary_email
SELECT 
    c.contact_id,
    fn_get_full_name(c.contact_id) AS full_name,
    fn_get_primary_email(c.contact_id) AS email,
    fn_get_interaction_count(c.contact_id) AS interaction_count
FROM 
    contacts c
ORDER BY 
    interaction_count DESC
LIMIT 10;
