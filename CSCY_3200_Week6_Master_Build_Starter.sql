-- ============================================================================
-- CSCY 3200: Database Systems — Week 6 Master Idempotent Build Script
-- Topic: Final Project Integration, Database Build Automation & System Testing
-- Instructions: Run this script in MySQL Workbench or mysql CLI to cleanly 
--               rebuild the entire database environment from scratch.
-- ============================================================================

-- ----------------------------------------------------------------------------
-- SECTION 1: SYSTEM INITIALIZATION & IDEMPOTENT CLEANUP
-- ----------------------------------------------------------------------------
SET FOREIGN_KEY_CHECKS = 0;
SET SQL_MODE = 'STRICT_TRANS_TABLES,NO_ENGINE_SUBSTITUTION';

DROP DATABASE IF EXISTS project_db;
CREATE DATABASE project_db
    DEFAULT CHARACTER SET utf8mb4
    DEFAULT COLLATE utf8mb4_unicode_ci;

USE project_db;

-- ----------------------------------------------------------------------------
-- SECTION 2: 3NF RELATIONAL SCHEMA DDL
-- ----------------------------------------------------------------------------
-- Create Parent Tables
-- CREATE TABLE ...

-- Create Child Tables & Junction Tables
-- CREATE TABLE ...

SET FOREIGN_KEY_CHECKS = 1;

-- ----------------------------------------------------------------------------
-- SECTION 3: MOCK DATA SEEDING
-- ----------------------------------------------------------------------------
-- INSERT INTO ...

-- ----------------------------------------------------------------------------
-- SECTION 4: VIEWS & PRIVACY MASKING
-- ----------------------------------------------------------------------------
-- CREATE OR REPLACE VIEW ...

-- ----------------------------------------------------------------------------
-- SECTION 5: STORED PROCEDURES & ACID TRANSACTIONS
-- ----------------------------------------------------------------------------
DELIMITER //

-- CREATE PROCEDURE ...
//

DELIMITER ;

-- ----------------------------------------------------------------------------
-- SECTION 6: AUTOMATED AUDIT & VALIDATION TRIGGERS
-- ----------------------------------------------------------------------------
DELIMITER //

-- CREATE TRIGGER ...
//

DELIMITER ;

-- ----------------------------------------------------------------------------
-- SECTION 7: DBA SECURITY, RBAC & ROLES
-- ----------------------------------------------------------------------------
-- DROP ROLE IF EXISTS 'app_admin', 'app_staff', 'app_user';
-- CREATE ROLE 'app_admin', 'app_staff', 'app_user';
-- GRANT ...

-- ----------------------------------------------------------------------------
-- SECTION 8: SECONDARY INDEXES & PERFORMANCE TUNING
-- ----------------------------------------------------------------------------
-- CREATE INDEX idx_sample ON TableName(ColumnName);

-- ----------------------------------------------------------------------------
-- SECTION 9: INTEGRATION VERIFICATION & SYSTEM DEMONSTRATION
-- ----------------------------------------------------------------------------
-- 1. Table Row Counts Verification
SELECT 'Entities' AS Category, COUNT(*) AS Record_Count FROM ParentTable;

-- 2. Call Stored Procedure Test
-- CALL sp_sample_proc(...);

-- 3. Execution Plan Verification
EXPLAIN FORMAT=TREE SELECT * FROM ParentTable WHERE status = 'Active';
