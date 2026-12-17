# Contact Management System (Advanced DBMS Project)

A complete, production-grade **Contact Management System** built strictly as an **Advanced Database Management System (ADBMS)** project using **MySQL 8.x**.

---

## 🚫 Architectural Constraint Compliance

This project is **100% Database and SQL Terminal based**:
- **NO** HTML / CSS
- **NO** JavaScript / TypeScript frontend
- **NO** React, Angular, Vue, or UI frameworks
- **NO** Web applications, REST APIs, or graphical dashboards
- All operations, validations, business logic, transactions, and analytics are performed exclusively via **SQL DDL, DML, DQL, DCL, Views, Stored Functions, Stored Procedures, and Transaction Control Statements** in the MySQL command-line environment.

---

## 📁 Project Structure

```text
contact management system/
│
├── 01_database_creation.sql      # Database initialization & character set
├── 02_table_creation.sql         # Core DDL for all 9 entities
├── 03_constraints.sql            # Domain, CHECK, UNIQUE, and relational rules
├── 04_insert_data.sql            # Benchmark realistic dataset insertion
├── 05_data_cleaning.sql          # Anomaly detection & sanitization routines
├── 06_basic_queries.sql          # Foundational filtering, searching & sorting
├── 07_aggregate_queries.sql      # Group aggregations, metrics & statistical summaries
├── 08_joins.sql                  # INNER, LEFT, RIGHT, CROSS, and Multi-table joins
├── 09_subqueries.sql             # Nested, correlated, and derived subqueries
├── 10_views.sql                  # Reusable virtual tables / architectural views
├── 11_indexes.sql                # B-Tree indexing & EXPLAIN execution plans
├── 12_functions.sql              # Deterministic user-defined stored functions
├── 13_procedures.sql             # Parameterized stored procedures (CRUD & Dossier)
├── 14_transactions.sql           # ACID atomicity, COMMIT, ROLLBACK & SAVEPOINT
├── 15_integrity_validation.sql   # Data integrity audit & orphan record validation
├── 16_final_queries.sql          # 15 advanced analytical & business queries
├── run_all.sql                   # Master sequential SQL runner
├── run_all.sh                    # Automated bash execution script
└── README.md                     # Comprehensive project documentation
```

---

## 🚀 Terminal Execution Guide

### Option 1: One-Command Execution via Bash Script

```bash
cd "/Users/manikumar/Desktop/contact management system"
./run_all.sh
```

### Option 2: Execution Inside the MySQL Terminal

Log in to MySQL:
```bash
mysql -u root -p
```

Execute all scripts sequentially using the master script:
```sql
SOURCE run_all.sql;
```

Or execute phase-by-phase individually:
```sql
SOURCE 01_database_creation.sql;
SOURCE 02_table_creation.sql;
SOURCE 03_constraints.sql;
SOURCE 04_insert_data.sql;
SOURCE 05_data_cleaning.sql;
SOURCE 06_basic_queries.sql;
SOURCE 07_aggregate_queries.sql;
SOURCE 08_joins.sql;
SOURCE 09_subqueries.sql;
SOURCE 10_views.sql;
SOURCE 11_indexes.sql;
SOURCE 12_functions.sql;
SOURCE 13_procedures.sql;
SOURCE 14_transactions.sql;
SOURCE 15_integrity_validation.sql;
SOURCE 16_final_queries.sql;
```

---

## 📊 Summary of Phases

1. **Phase 1 — Data Modelling & Dataset Design**: Entity identification (9 entities), attribute specifications, Mermaid ER diagram, relational schemas with keys, and step-by-step 1NF → 2NF → 3NF normalization proof.
2. **Phase 2 — Database Creation & Data Preparation**: DDL schema construction, domain constraints, realistic dataset population, automated data cleaning queries, basic search filters, and summary aggregations.
3. **Phase 3 — Data Querying & Analytical Operations**: Multi-table relational joins (INNER, LEFT, RIGHT, CROSS), nested & correlated subqueries, database views, query execution order, B-Tree index optimization with `EXPLAIN`, stored functions, and stored procedures.
4. **Phase 4 — Data Integrity & Transaction Handling**: Constraint enforcement, ACID transaction management (`COMMIT`, `ROLLBACK`, `SAVEPOINT`), transaction isolation levels, concurrency anomaly analysis, comprehensive orphan checks, and 15 final analytical queries.
