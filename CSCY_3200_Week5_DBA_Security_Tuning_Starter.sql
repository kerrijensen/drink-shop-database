-- ============================================================================
-- CSCY 3200: Database Systems — Week 5 Master Starter Script
-- Topic: DBA Security, Role-Based Access Control (RBAC), Indexing & Performance Tuning
-- Description: Master template for configuring database security, view masking,
--              secondary indexing, and query execution plan analysis.
-- ============================================================================

-- ----------------------------------------------------------------------------
-- SECTION 1: ROLE-BASED ACCESS CONTROL (RBAC) & USER PRIVILEGES
-- ----------------------------------------------------------------------------
-- Drop existing roles/users if re-running (idempotency check)
DROP ROLE IF EXISTS 'db_admin_role', 'staff_clerk_role', 'public_user_role';
DROP USER IF EXISTS 'admin_user'@'localhost', 'clerk_user'@'localhost', 'public_user'@'localhost';

-- Create Roles
CREATE ROLE 'db_admin_role';
CREATE ROLE 'staff_clerk_role';
CREATE ROLE 'public_user_role';

-- Grant Privileges to Roles
-- 1. Administrative Role: Full schema access
GRANT ALL PRIVILEGES ON *.* TO 'db_admin_role' WITH GRANT OPTION;

-- 2. Staff Clerk Role: Read/Write access on operational tables, limited administrative rights
-- GRANT SELECT, INSERT, UPDATE ON database_name.table_name TO 'staff_clerk_role';

-- 3. Public User Role: Read-only access restricted to specific views or non-sensitive tables
-- GRANT SELECT ON database_name.view_name TO 'public_user_role';

-- Create Users and Assign Roles
CREATE USER 'admin_user'@'localhost' IDENTIFIED BY 'AdminPass123!';
CREATE USER 'clerk_user'@'localhost' IDENTIFIED BY 'ClerkPass123!';
CREATE USER 'public_user'@'localhost' IDENTIFIED BY 'PublicPass123!';

-- Grant Roles to Users and Set Default Roles
GRANT 'db_admin_role' TO 'admin_user'@'localhost';
GRANT 'staff_clerk_role' TO 'clerk_user'@'localhost';
GRANT 'public_user_role' TO 'public_user'@'localhost';

SET DEFAULT ROLE ALL TO 'admin_user'@'localhost', 'clerk_user'@'localhost', 'public_user'@'localhost';

FLUSH PRIVILEGES;

-- ----------------------------------------------------------------------------
-- SECTION 2: DATA PRIVACY & MASKED VIEWS
-- ----------------------------------------------------------------------------
-- Example: Masking sensitive customer/citizen contact data for public/clerk access
-- CREATE OR REPLACE VIEW vw_masked_user_directory AS
-- SELECT 
--     user_id,
--     first_name,
--     CONCAT(LEFT(last_name, 1), '***') AS masked_last_name,
--     CONCAT('***-***-', RIGHT(phone_number, 4)) AS masked_phone,
--     CONCAT(LEFT(email, 2), '***@***.com') AS masked_email
-- FROM Users;

-- GRANT SELECT ON database_name.vw_masked_user_directory TO 'public_user_role';

-- ----------------------------------------------------------------------------
-- SECTION 3: SECONDARY INDEXING & QUERY PERFORMANCE TUNING
-- ----------------------------------------------------------------------------
-- Step 3.1: Profile Query Performance BEFORE Indexing
-- Run EXPLAIN or EXPLAIN ANALYZE on high-frequency search queries
-- EXPLAIN ANALYZE
-- SELECT * FROM main_table WHERE filter_column = 'value' AND status = 'Active';

-- Step 3.2: Create Composite Secondary Indexes
-- CREATE INDEX idx_table_filter_status ON main_table (filter_column, status);

-- Step 3.3: Profile Query Performance AFTER Indexing
-- EXPLAIN ANALYZE
-- SELECT * FROM main_table WHERE filter_column = 'value' AND status = 'Active';

-- ----------------------------------------------------------------------------
-- SECTION 4: CONCURRENCY SIMULATION & DISASTER RECOVERY CHECKLIST
-- ----------------------------------------------------------------------------
/*
WORKBENCH CONCURRENCY SIMULATION INSTRUCTIONS:
1. Open Connection Tab #1 (Session A) as admin_user.
2. Open Connection Tab #2 (Session B) as clerk_user.
3. Session A: START TRANSACTION; SELECT * FROM main_table WHERE id = 1 FOR UPDATE;
4. Session B: START TRANSACTION; UPDATE main_table SET status = 'Locked' WHERE id = 1;
   (Observe Session B waiting for lock timeout).
5. Session A: COMMIT; (Observe Session B immediately acquiring lock and executing).

DISASTER RECOVERY / BACKUP COMMAND (Execute via Terminal / mysqldump):
$ mysqldump -u root -p --routines --triggers --events database_name > database_backup.sql
$ mysql -u root -p database_name < database_backup.sql
*/
