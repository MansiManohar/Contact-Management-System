-- =============================================================================
-- ADBMS Project: Contact Management System
-- Script 04: Data Insertion (DML)
-- DBMS: MySQL 8.x
-- =============================================================================

USE contact_management_system;

-- -----------------------------------------------------------------------------
-- 1. Insert Organizations (10 realistic corporate entities)
-- -----------------------------------------------------------------------------
INSERT INTO organizations (organization_id, organization_name, industry, city, state, country) VALUES
(1, 'Apex Cloud Technologies', 'Information Technology', 'San Francisco', 'California', 'USA'),
(2, 'Summit Financial Group', 'Banking & Finance', 'New York', 'New York', 'USA'),
(3, 'BioHealth Therapeutics', 'Healthcare & Biotech', 'Boston', 'Massachusetts', 'USA'),
(4, 'Vanguard Media Labs', 'Digital Media', 'Los Angeles', 'California', 'USA'),
(5, 'NexGen Robotics', 'Automation & AI', 'Austin', 'Texas', 'USA'),
(6, 'Quantum Dynamics Corp', 'Cybersecurity', 'Seattle', 'Washington', 'USA'),
(7, 'OmniGlobal Logistics', 'Supply Chain', 'Chicago', 'Illinois', 'USA'),
(8, 'Starlight Ventures', 'Venture Capital', 'San Francisco', 'California', 'USA'),
(9, 'Horizon Renewable Energy', 'CleanTech', 'Denver', 'Colorado', 'USA'),
(10, 'Pinnacle Legal Advisory', 'Legal Services', 'Chicago', 'Illinois', 'USA');

-- -----------------------------------------------------------------------------
-- 2. Insert Contact Groups (6 groups)
-- -----------------------------------------------------------------------------
INSERT INTO contact_groups (group_id, group_name, description) VALUES
(1, 'Executive Clients', 'C-suite executives, senior decision-makers, and key stakeholders'),
(2, 'Colleagues & Peers', 'Internal team members, former co-workers, and professional peers'),
(3, 'Strategic Partners', 'Vendors, technology integration partners, and alliance directors'),
(4, 'Family & Friends', 'Personal family contacts and personal acquaintances'),
(5, 'Investors & Advisors', 'Angel investors, venture capitalists, and board mentors'),
(6, 'Tech Community', 'Open-source contributors, conference speakers, and developers');

-- -----------------------------------------------------------------------------
-- 3. Insert Contacts (25 contacts, some with NULL organization)
-- -----------------------------------------------------------------------------
INSERT INTO contacts (contact_id, first_name, last_name, date_of_birth, gender, job_title, organization_id, created_at) VALUES
(1, 'Alexander', 'Wright', '1985-04-12', 'M', 'Chief Executive Officer', 1, '2024-01-15 09:30:00'),
(2, 'Elena', 'Rostova', '1990-08-23', 'F', 'Lead Software Architect', 1, '2024-01-18 10:15:00'),
(3, 'Marcus', 'Chen', '1982-11-05', 'M', 'Managing Director', 2, '2024-02-01 11:00:00'),
(4, 'Sophia', 'Patel', '1993-02-14', 'F', 'Senior Risk Analyst', 2, '2024-02-05 14:20:00'),
(5, 'David', 'Kowalski', '1978-06-30', 'M', 'Chief Medical Officer', 3, '2024-02-10 08:45:00'),
(6, 'Olivia', 'Taylor', '1995-12-01', 'F', 'Clinical Research Associate', 3, '2024-02-15 16:30:00'),
(7, 'Lucas', 'Moretti', '1988-03-19', 'M', 'Creative Director', 4, '2024-03-01 13:00:00'),
(8, 'Amara', 'Okafor', '1991-07-08', 'F', 'VP of AI Research', 5, '2024-03-10 10:00:00'),
(9, 'Ethan', 'Harper', '1986-09-27', 'M', 'Senior Robotics Engineer', 5, '2024-03-12 11:30:00'),
(10, 'Isabella', 'Garcia', '1994-05-16', 'F', 'Principal Security Analyst', 6, '2024-03-20 15:45:00'),
(11, 'Nathan', 'Vanderbilt', '1980-01-22', 'M', 'Chief Information Security Officer', 6, '2024-04-02 09:15:00'),
(12, 'Charlotte', 'Dubois', '1989-10-11', 'F', 'Global Logistics Manager', 7, '2024-04-10 14:00:00'),
(13, 'Liam', 'O''Connor', '1992-04-03', 'M', 'Operations Specialist', 7, '2024-04-15 17:10:00'),
(14, 'Victoria', 'Sterling', '1984-12-18', 'F', 'General Partner', 8, '2024-05-01 10:30:00'),
(15, 'Benjamin', 'Hayes', '1996-08-09', 'M', 'Investment Associate', 8, '2024-05-05 12:00:00'),
(16, 'Grace', 'Abernathy', '1987-05-29', 'F', 'VP Sustainability', 9, '2024-05-12 11:45:00'),
(17, 'Samuel', 'Kim', '1993-09-14', 'M', 'Senior Legal Counsel', 10, '2024-05-20 16:00:00'),
(18, 'Zoe', 'Martinez', '1991-01-25', 'F', 'Compliance Director', 10, '2024-06-01 09:00:00'),
-- Independent contacts without organization (Freelancers / Private clients)
(19, 'Julian', 'Brooks', '1983-07-04', 'M', 'Independent Tech Consultant', NULL, '2024-06-10 10:30:00'),
(20, 'Maya', 'Lin', '1997-11-20', 'F', 'Freelance UX Designer', NULL, '2024-06-15 15:00:00'),
(21, 'Gabriel', 'Santos', '1985-02-17', 'M', 'Angel Investor & Advisor', NULL, '2024-06-20 13:45:00'),
(22, 'Hannah', 'Schmidt', '1994-06-28', 'F', 'Data Science Researcher', 1, '2024-07-01 11:15:00'),
(23, 'Daniel', 'Foster', '1990-10-05', 'M', 'DevOps Team Lead', 1, '2024-07-08 14:30:00'),
-- Contacts with missing attributes (for data cleaning and edge case queries)
(24, 'Christopher', 'Bell', '1981-03-15', 'M', 'Contract Auditor', NULL, '2024-07-15 16:00:00'),
(25, 'Rachel', 'Green', '1992-05-05', 'F', 'Brand Ambassador', 4, '2024-07-20 10:00:00');

-- -----------------------------------------------------------------------------
-- 4. Insert Phone Numbers (Multiple types, some contacts with multiple phones)
-- Note: Contact 24 has NO phone number recorded (edge case testing)
-- -----------------------------------------------------------------------------
INSERT INTO phones (phone_id, contact_id, phone_number, phone_type, is_primary) VALUES
(1, 1, '+1-415-555-0101', 'Work', TRUE),
(2, 1, '+1-415-555-0102', 'Mobile', FALSE),
(3, 2, '+1-415-555-0201', 'Work', TRUE),
(4, 3, '+1-212-555-0301', 'Work', TRUE),
(5, 3, '+1-212-555-0302', 'Mobile', FALSE),
(6, 4, '+1-212-555-0401', 'Work', TRUE),
(7, 5, '+1-617-555-0501', 'Work', TRUE),
(8, 6, '+1-617-555-0601', 'Mobile', TRUE),
(9, 7, '+1-310-555-0701', 'Work', TRUE),
(10, 8, '+1-512-555-0801', 'Work', TRUE),
(11, 8, '+1-512-555-0802', 'Mobile', FALSE),
(12, 9, '+1-512-555-0901', 'Mobile', TRUE),
(13, 10, '+1-206-555-1001', 'Work', TRUE),
(14, 11, '+1-206-555-1101', 'Work', TRUE),
(15, 11, '+1-206-555-1102', 'Mobile', FALSE),
(16, 12, '+1-312-555-1201', 'Work', TRUE),
(17, 13, '+1-312-555-1301', 'Mobile', TRUE),
(18, 14, '+1-415-555-1401', 'Work', TRUE),
(19, 14, '+1-415-555-1402', 'Mobile', FALSE),
(20, 15, '+1-415-555-1501', 'Mobile', TRUE),
(21, 16, '+1-303-555-1601', 'Work', TRUE),
(22, 17, '+1-312-555-1701', 'Work', TRUE),
(23, 18, '+1-312-555-1801', 'Work', TRUE),
(24, 19, '+1-555-019-9001', 'Mobile', TRUE),
(25, 20, '+1-555-020-9002', 'Mobile', TRUE),
(26, 21, '+1-555-021-9003', 'Mobile', TRUE),
(27, 22, '+1-415-555-2201', 'Work', TRUE),
(28, 23, '+1-415-555-2301', 'Work', TRUE),
(29, 25, '+1-310-555-2501', 'Mobile', TRUE);

-- -----------------------------------------------------------------------------
-- 5. Insert Email Addresses
-- Note: Contact 25 has NO email address recorded (edge case testing)
-- -----------------------------------------------------------------------------
INSERT INTO emails (email_id, contact_id, email_address, email_type, is_primary) VALUES
(1, 1, 'alexander.wright@apexcloud.io', 'Work', TRUE),
(2, 1, 'alex.wright.personal@gmail.com', 'Personal', FALSE),
(3, 2, 'elena.rostova@apexcloud.io', 'Work', TRUE),
(4, 3, 'marcus.chen@summitfin.com', 'Work', TRUE),
(5, 3, 'marcuschen82@yahoo.com', 'Personal', FALSE),
(6, 4, 'sophia.patel@summitfin.com', 'Work', TRUE),
(7, 5, 'david.kowalski@biohealth.org', 'Work', TRUE),
(8, 6, 'olivia.taylor@biohealth.org', 'Work', TRUE),
(9, 7, 'lucas.moretti@vanguardmedia.com', 'Work', TRUE),
(10, 8, 'amara.okafor@nexgenrobotics.ai', 'Work', TRUE),
(11, 8, 'amara.okafor.ai@gmail.com', 'Personal', FALSE),
(12, 9, 'ethan.harper@nexgenrobotics.ai', 'Work', TRUE),
(13, 10, 'isabella.garcia@quantumdynamics.com', 'Work', TRUE),
(14, 11, 'nathan.vanderbilt@quantumdynamics.com', 'Work', TRUE),
(15, 12, 'charlotte.dubois@omniglobal.com', 'Work', TRUE),
(16, 13, 'liam.oconnor@omniglobal.com', 'Work', TRUE),
(17, 14, 'victoria@starlightvc.com', 'Work', TRUE),
(18, 14, 'v.sterling.private@gmail.com', 'Personal', FALSE),
(19, 15, 'ben.hayes@starlightvc.com', 'Work', TRUE),
(20, 16, 'grace.abernathy@horizonenergy.com', 'Work', TRUE),
(21, 17, 'samuel.kim@pinnaclelegal.com', 'Work', TRUE),
(22, 18, 'zoe.martinez@pinnaclelegal.com', 'Work', TRUE),
(23, 19, 'julian.brooks.consulting@outlook.com', 'Work', TRUE),
(24, 20, 'maya.lin.design@gmail.com', 'Work', TRUE),
(25, 21, 'gabriel.santos.angel@venturenet.com', 'Work', TRUE),
(26, 22, 'hannah.schmidt@apexcloud.io', 'Work', TRUE),
(27, 23, 'daniel.foster@apexcloud.io', 'Work', TRUE),
(28, 24, 'chris.bell.audit@gmail.com', 'Work', TRUE);

-- -----------------------------------------------------------------------------
-- 6. Insert Addresses
-- -----------------------------------------------------------------------------
INSERT INTO addresses (address_id, contact_id, address_type, house_no, street, city, state, postal_code, country) VALUES
(1, 1, 'Home', '742', 'Montgomery Street', 'San Francisco', 'California', '94111', 'USA'),
(2, 1, 'Work', '100', 'Pine Street, Suite 2400', 'San Francisco', 'California', '94111', 'USA'),
(3, 2, 'Home', '58', 'Embarcadero Center', 'San Francisco', 'California', '94105', 'USA'),
(4, 3, 'Home', '450', 'Park Avenue', 'New York', 'New York', '10022', 'USA'),
(5, 4, 'Home', '12', 'Battery Place, Apt 8B', 'New York', 'New York', '10004', 'USA'),
(6, 5, 'Work', '300', 'Longwood Avenue', 'Boston', 'Massachusetts', '02115', 'USA'),
(7, 6, 'Home', '85', 'Commonwealth Avenue', 'Boston', 'Massachusetts', '02116', 'USA'),
(8, 7, 'Work', '9000', 'Sunset Boulevard', 'Los Angeles', 'California', '90069', 'USA'),
(9, 8, 'Work', '1100', 'Congress Avenue', 'Austin', 'Texas', '78701', 'USA'),
(10, 9, 'Home', '420', 'South Congress', 'Austin', 'Texas', '78704', 'USA'),
(11, 10, 'Work', '1201', 'Third Avenue', 'Seattle', 'Washington', '98101', 'USA'),
(12, 11, 'Home', '250', 'Olympic Way', 'Seattle', 'Washington', '98109', 'USA'),
(13, 12, 'Work', '233', 'South Wacker Drive', 'Chicago', 'Illinois', '60606', 'USA'),
(14, 13, 'Home', '150', 'North Michigan Avenue', 'Chicago', 'Illinois', '60601', 'USA'),
(15, 14, 'Work', '555', 'California Street', 'San Francisco', 'California', '94104', 'USA'),
(16, 15, 'Home', '88', 'Colin P Kelly Jr St', 'San Francisco', 'California', '94107', 'USA'),
(17, 16, 'Work', '1801', 'California Street', 'Denver', 'Colorado', '80202', 'USA'),
(18, 17, 'Work', '190', 'South LaSalle Street', 'Chicago', 'Illinois', '60603', 'USA'),
(19, 18, 'Home', '330', 'North Wabash Avenue', 'Chicago', 'Illinois', '60611', 'USA'),
(20, 19, 'Home', '1400', 'Market Street', 'Denver', 'Colorado', '80202', 'USA'),
(21, 20, 'Home', '22', 'Greenwich Street', 'New York', 'New York', '10013', 'USA'),
(22, 21, 'Home', '500', 'Santana Row', 'San Jose', 'California', '95128', 'USA'),
(23, 22, 'Work', '100', 'Pine Street', 'San Francisco', 'California', '94111', 'USA'),
(24, 23, 'Home', '77', 'Van Ness Avenue', 'San Francisco', 'California', '94102', 'USA'),
(25, 25, 'Home', '1200', 'Ocean Avenue', 'Santa Monica', 'California', '90401', 'USA');

-- -----------------------------------------------------------------------------
-- 7. Insert Contact-Group Associations (Bridge Table M:N)
-- -----------------------------------------------------------------------------
INSERT INTO contact_group_members (contact_id, group_id, added_at) VALUES
(1, 1, '2024-01-15 10:00:00'),
(1, 5, '2024-01-16 11:00:00'),
(2, 2, '2024-01-19 09:00:00'),
(2, 6, '2024-01-20 14:00:00'),
(3, 1, '2024-02-02 10:00:00'),
(3, 5, '2024-02-03 15:30:00'),
(4, 2, '2024-02-06 11:00:00'),
(5, 1, '2024-02-11 09:00:00'),
(6, 2, '2024-02-16 14:00:00'),
(7, 3, '2024-03-02 12:00:00'),
(8, 1, '2024-03-11 10:00:00'),
(8, 6, '2024-03-12 11:00:00'),
(9, 2, '2024-03-13 14:00:00'),
(9, 6, '2024-03-14 16:00:00'),
(10, 2, '2024-03-21 09:30:00'),
(10, 6, '2024-03-22 10:30:00'),
(11, 1, '2024-04-03 11:00:00'),
(11, 3, '2024-04-04 15:00:00'),
(12, 3, '2024-04-11 13:00:00'),
(13, 2, '2024-04-16 10:00:00'),
(14, 1, '2024-05-02 09:00:00'),
(14, 5, '2024-05-02 09:30:00'),
(15, 2, '2024-05-06 14:00:00'),
(15, 5, '2024-05-07 15:00:00'),
(16, 1, '2024-05-13 10:00:00'),
(16, 3, '2024-05-14 11:00:00'),
(17, 3, '2024-05-21 16:00:00'),
(18, 3, '2024-06-02 10:00:00'),
(19, 3, '2024-06-11 11:30:00'),
(19, 6, '2024-06-12 14:00:00'),
(20, 4, '2024-06-16 12:00:00'),
(21, 1, '2024-06-21 09:00:00'),
(21, 5, '2024-06-21 09:30:00'),
(22, 2, '2024-07-02 10:00:00'),
(22, 6, '2024-07-03 15:00:00'),
(23, 2, '2024-07-09 11:00:00'),
(25, 4, '2024-07-21 14:00:00');

-- -----------------------------------------------------------------------------
-- 8. Insert Notes
-- -----------------------------------------------------------------------------
INSERT INTO notes (note_id, contact_id, note_text, created_at) VALUES
(1, 1, 'Met at Silicon Valley Cloud Summit. Interested in Q3 enterprise partnership.', '2024-01-20 11:00:00'),
(2, 1, 'Follow-up regarding Board dinner scheduled for late November.', '2024-04-12 14:00:00'),
(3, 2, 'Primary architect for the distributed database sharding initiative.', '2024-01-25 16:30:00'),
(4, 3, 'Discussed capital allocation for Series B funding tranche.', '2024-02-15 10:15:00'),
(5, 5, 'Leading oncology clinical trial phase II data readout.', '2024-02-28 09:45:00'),
(6, 8, 'Keynote presenter at Global AI Robotics Symposium.', '2024-03-18 15:00:00'),
(7, 10, 'Recommended for annual cloud security advisory audit.', '2024-04-05 13:20:00'),
(8, 14, 'Prefers quarterly pitch decks delivered via secure investor portal.', '2024-05-10 11:00:00'),
(9, 16, 'Spearheading Western US wind-turbine grid expansion project.', '2024-05-25 17:00:00'),
(10, 19, 'Brought on as contract subject matter expert for database tuning.', '2024-06-18 10:00:00'),
(11, 21, 'Syndicate lead for early-stage B2B enterprise software investments.', '2024-06-25 14:45:00'),
(12, 22, 'Author of peer-reviewed paper on high-throughput vector indexing.', '2024-07-05 16:15:00');

-- -----------------------------------------------------------------------------
-- 9. Insert Interactions
-- -----------------------------------------------------------------------------
INSERT INTO interactions (interaction_id, contact_id, interaction_type, interaction_date, description) VALUES
(1, 1, 'Meeting', '2024-01-22 14:00:00', 'Quarterly strategic alignment lunch at San Francisco HQ'),
(2, 1, 'Call', '2024-02-10 10:30:00', 'Phone call to review draft SLA terms'),
(3, 1, 'Video Conference', '2024-03-15 15:00:00', 'Zoom video review of project roadmap'),
(4, 2, 'Email', '2024-01-26 09:15:00', 'Sent API architecture specification document'),
(5, 2, 'Meeting', '2024-02-14 11:00:00', 'Database index optimization sync session'),
(6, 3, 'Meeting', '2024-02-18 12:30:00', 'Finance committee review luncheon in Manhattan'),
(7, 3, 'Call', '2024-03-22 16:00:00', 'Discussed interest rate hedge implications'),
(8, 4, 'Email', '2024-02-25 10:00:00', 'Requested Q1 risk portfolio spreadsheet'),
(9, 5, 'Video Conference', '2024-03-05 14:00:00', 'Medical advisory board monthly webinar'),
(10, 7, 'Meeting', '2024-03-12 11:30:00', 'Brand revamp storyboard creative review'),
(11, 8, 'Video Conference', '2024-03-25 09:00:00', 'Autonomous robotics pipeline demo and evaluation'),
(12, 8, 'Call', '2024-04-14 15:30:00', 'Patent filing strategy alignment call'),
(13, 8, 'Email', '2024-05-02 11:45:00', 'Sent candidate profiles for principal research scientist'),
(14, 10, 'Call', '2024-04-10 10:00:00', 'Incident triage walkthrough and lessons learned'),
(15, 11, 'Meeting', '2024-04-18 13:00:00', 'Cybersecurity compliance audit executive briefing'),
(16, 12, 'Call', '2024-04-25 14:30:00', 'Freight lane optimization review across Midwest'),
(17, 14, 'Meeting', '2024-05-15 12:00:00', 'General Partners LP meeting in Financial District'),
(18, 14, 'Video Conference', '2024-06-08 16:00:00', 'Portfolio valuation update conference call'),
(19, 14, 'Email', '2024-07-01 09:30:00', 'Sent monthly capital statement and cash flow model'),
(20, 16, 'Call', '2024-05-30 11:00:00', 'CleanTech regulatory filing progress check-in'),
(21, 17, 'Meeting', '2024-06-05 15:00:00', 'Master services agreement contract negotiation'),
(22, 19, 'Call', '2024-06-22 10:00:00', 'Consulting engagement scope verification'),
(23, 21, 'Meeting', '2024-07-02 13:00:00', 'Coffee discussion on Seed investment opportunities'),
(24, 21, 'Call', '2024-07-16 17:00:00', 'Syndicate allocation finalization call'),
(25, 22, 'Video Conference', '2024-07-10 14:00:00', 'Vector search algorithm performance benchmark review');

-- -----------------------------------------------------------------------------
-- 10. Sample verification counts
-- -----------------------------------------------------------------------------
SELECT 'organizations' AS entity, COUNT(*) AS total_records FROM organizations
UNION ALL
SELECT 'contacts', COUNT(*) FROM contacts
UNION ALL
SELECT 'phones', COUNT(*) FROM phones
UNION ALL
SELECT 'emails', COUNT(*) FROM emails
UNION ALL
SELECT 'addresses', COUNT(*) FROM addresses
UNION ALL
SELECT 'contact_groups', COUNT(*) FROM contact_groups
UNION ALL
SELECT 'contact_group_members', COUNT(*) FROM contact_group_members
UNION ALL
SELECT 'notes', COUNT(*) FROM notes
UNION ALL
SELECT 'interactions', COUNT(*) FROM interactions;
