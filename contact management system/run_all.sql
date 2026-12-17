-- =============================================================================
-- ADBMS Project: Contact Management System
-- Master Execution Script: run_all.sql
-- Executes all 16 project phases sequentially in MySQL 8.x
-- =============================================================================

SELECT '==================================================' AS status;
SELECT 'STARTING CONTACT MANAGEMENT SYSTEM EXECUTION' AS status;
SELECT '==================================================' AS status;

-- Phase 2: Database Creation and Table Setup
SOURCE 01_database_creation.sql;
SOURCE 02_table_creation.sql;
SOURCE 03_constraints.sql;

-- Data Insertion & Cleaning
SOURCE 04_insert_data.sql;
SOURCE 05_data_cleaning.sql;

-- Queries and Aggregations
SOURCE 06_basic_queries.sql;
SOURCE 07_aggregate_queries.sql;

-- Phase 3: Analytical Operations, Views, Routines
SOURCE 08_joins.sql;
SOURCE 09_subqueries.sql;
SOURCE 10_views.sql;
SOURCE 11_indexes.sql;
SOURCE 12_functions.sql;
SOURCE 13_procedures.sql;

-- Phase 4: Transactions and Final Validation
SOURCE 14_transactions.sql;
SOURCE 15_integrity_validation.sql;
SOURCE 16_final_queries.sql;

SELECT '==================================================' AS status;
SELECT 'ALL 16 MODULES EXECUTED SUCCESSFULLY!' AS status;
SELECT '==================================================' AS status;
