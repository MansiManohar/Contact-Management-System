-- =============================================================================
-- ADBMS Project: Contact Management System
-- Script 02: Table Creation (DDL)
-- DBMS: MySQL 8.x
-- =============================================================================

USE contact_management_system;

-- -----------------------------------------------------------------------------
-- 1. Table: organizations
-- Stores corporate entities / companies that contacts may be affiliated with.
-- -----------------------------------------------------------------------------
DROP TABLE IF EXISTS interactions;
DROP TABLE IF EXISTS notes;
DROP TABLE IF EXISTS contact_group_members;
DROP TABLE IF EXISTS contact_groups;
DROP TABLE IF EXISTS addresses;
DROP TABLE IF EXISTS emails;
DROP TABLE IF EXISTS phones;
DROP TABLE IF EXISTS contacts;
DROP TABLE IF EXISTS organizations;

CREATE TABLE organizations (
    organization_id     INT AUTO_INCREMENT,
    organization_name   VARCHAR(100) NOT NULL,
    industry            VARCHAR(50),
    city                VARCHAR(50),
    state               VARCHAR(50),
    country             VARCHAR(50) DEFAULT 'USA',
    created_at          TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT pk_organizations PRIMARY KEY (organization_id)
) ENGINE=InnoDB;

-- -----------------------------------------------------------------------------
-- 2. Table: contacts
-- Core entity storing individual contact personal and professional attributes.
-- -----------------------------------------------------------------------------
CREATE TABLE contacts (
    contact_id          INT AUTO_INCREMENT,
    first_name          VARCHAR(50) NOT NULL,
    last_name           VARCHAR(50) NOT NULL,
    date_of_birth       DATE,
    gender              ENUM('M', 'F', 'Other') DEFAULT 'Other',
    job_title           VARCHAR(60),
    organization_id     INT,
    created_at          TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at          TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    CONSTRAINT pk_contacts PRIMARY KEY (contact_id),
    CONSTRAINT fk_contacts_organization 
        FOREIGN KEY (organization_id) REFERENCES organizations(organization_id)
        ON DELETE SET NULL 
        ON UPDATE CASCADE
) ENGINE=InnoDB;

-- -----------------------------------------------------------------------------
-- 3. Table: phones
-- Weak/Multivalued entity resolving 1:M relationship for phone numbers.
-- -----------------------------------------------------------------------------
CREATE TABLE phones (
    phone_id            INT AUTO_INCREMENT,
    contact_id          INT NOT NULL,
    phone_number        VARCHAR(20) NOT NULL,
    phone_type          ENUM('Mobile', 'Home', 'Work', 'Other') DEFAULT 'Mobile',
    is_primary          BOOLEAN DEFAULT FALSE,
    CONSTRAINT pk_phones PRIMARY KEY (phone_id),
    CONSTRAINT fk_phones_contact 
        FOREIGN KEY (contact_id) REFERENCES contacts(contact_id)
        ON DELETE CASCADE 
        ON UPDATE CASCADE
) ENGINE=InnoDB;

-- -----------------------------------------------------------------------------
-- 4. Table: emails
-- Resolves 1:M relationship for email addresses to avoid multivalued fields.
-- -----------------------------------------------------------------------------
CREATE TABLE emails (
    email_id            INT AUTO_INCREMENT,
    contact_id          INT NOT NULL,
    email_address       VARCHAR(100) NOT NULL,
    email_type          ENUM('Personal', 'Work', 'Other') DEFAULT 'Personal',
    is_primary          BOOLEAN DEFAULT FALSE,
    CONSTRAINT pk_emails PRIMARY KEY (email_id),
    CONSTRAINT fk_emails_contact 
        FOREIGN KEY (contact_id) REFERENCES contacts(contact_id)
        ON DELETE CASCADE 
        ON UPDATE CASCADE
) ENGINE=InnoDB;

-- -----------------------------------------------------------------------------
-- 5. Table: addresses
-- Resolves 1:M relationship for addresses (physical, mailing, billing, work).
-- -----------------------------------------------------------------------------
CREATE TABLE addresses (
    address_id          INT AUTO_INCREMENT,
    contact_id          INT NOT NULL,
    address_type        ENUM('Home', 'Work', 'Mailing', 'Other') DEFAULT 'Home',
    house_no            VARCHAR(20),
    street              VARCHAR(100),
    city                VARCHAR(50) NOT NULL,
    state               VARCHAR(50) NOT NULL,
    postal_code         VARCHAR(20),
    country             VARCHAR(50) DEFAULT 'USA',
    CONSTRAINT pk_addresses PRIMARY KEY (address_id),
    CONSTRAINT fk_addresses_contact 
        FOREIGN KEY (contact_id) REFERENCES contacts(contact_id)
        ON DELETE CASCADE 
        ON UPDATE CASCADE
) ENGINE=InnoDB;

-- -----------------------------------------------------------------------------
-- 6. Table: contact_groups
-- Groups or categories for organizing contacts (e.g., VIP, Friends, Colleagues).
-- -----------------------------------------------------------------------------
CREATE TABLE contact_groups (
    group_id            INT AUTO_INCREMENT,
    group_name          VARCHAR(50) NOT NULL,
    description         VARCHAR(255),
    CONSTRAINT pk_contact_groups PRIMARY KEY (group_id)
) ENGINE=InnoDB;

-- -----------------------------------------------------------------------------
-- 7. Table: contact_group_members
-- Bridge table resolving M:N relationship between contacts and contact_groups.
-- -----------------------------------------------------------------------------
CREATE TABLE contact_group_members (
    contact_id          INT NOT NULL,
    group_id            INT NOT NULL,
    added_at            TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT pk_contact_group_members PRIMARY KEY (contact_id, group_id),
    CONSTRAINT fk_cgm_contact 
        FOREIGN KEY (contact_id) REFERENCES contacts(contact_id)
        ON DELETE CASCADE 
        ON UPDATE CASCADE,
    CONSTRAINT fk_cgm_group 
        FOREIGN KEY (group_id) REFERENCES contact_groups(group_id)
        ON DELETE CASCADE 
        ON UPDATE CASCADE
) ENGINE=InnoDB;

-- -----------------------------------------------------------------------------
-- 8. Table: notes
-- Free-text notes and remarks recorded against a contact.
-- -----------------------------------------------------------------------------
CREATE TABLE notes (
    note_id             INT AUTO_INCREMENT,
    contact_id          INT NOT NULL,
    note_text           TEXT NOT NULL,
    created_at          TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT pk_notes PRIMARY KEY (note_id),
    CONSTRAINT fk_notes_contact 
        FOREIGN KEY (contact_id) REFERENCES contacts(contact_id)
        ON DELETE CASCADE 
        ON UPDATE CASCADE
) ENGINE=InnoDB;

-- -----------------------------------------------------------------------------
-- 9. Table: interactions
-- Communication logs (Calls, Emails, Meetings, Video Conferences) with contacts.
-- -----------------------------------------------------------------------------
CREATE TABLE interactions (
    interaction_id      INT AUTO_INCREMENT,
    contact_id          INT NOT NULL,
    interaction_type    ENUM('Call', 'Email', 'Meeting', 'Video Conference', 'Message') DEFAULT 'Call',
    interaction_date    DATETIME NOT NULL,
    description         VARCHAR(255),
    CONSTRAINT pk_interactions PRIMARY KEY (interaction_id),
    CONSTRAINT fk_interactions_contact 
        FOREIGN KEY (contact_id) REFERENCES contacts(contact_id)
        ON DELETE CASCADE 
        ON UPDATE CASCADE
) ENGINE=InnoDB;

-- Display created tables in the database
SHOW TABLES;
