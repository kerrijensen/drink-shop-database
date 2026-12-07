-- ============================================================================
-- CSCY 3200: Database Systems — Week 5 Master Starter Script
-- Topic: DBA Security, Role-Based Access Control (RBAC), Indexing & Performance Tuning
-- Description: Master template for configuring database security, view masking,
--              secondary indexing, and query execution plan analysis.
-- ============================================================================

-- ----------------------------------------------------------------------------
-- SECTION 1: ROLE-BASED ACCESS CONTROL (RBAC) & USER PRIVILEGES
-- ----------------------------------------------------------------------------
USE `cscy3200_01_grp_group3`;

CREATE ROLE IF NOT EXISTS 'manager', 'employee', 'menu_reader';

GRANT ALL PRIVILEGES ON `cscy3200\_01\_grp\_group3`.*
    TO 'manager' WITH GRANT OPTION;

GRANT SELECT ON `cscy3200_01_grp_group3`.MENU_ITEM
    TO 'employee', 'menu_reader';

GRANT SELECT ON `cscy3200_01_grp_group3`.CATEGORY
    TO 'employee', 'menu_reader';

GRANT SELECT, INSERT (CustomerID, EmployeeID, OrderDateTime), UPDATE (Status)
    ON `cscy3200_01_grp_group3`.CUSTOMER_ORDER TO 'employee';

GRANT SELECT, INSERT (OrderID, MenuItemID, Quantity, UnitPrice), UPDATE (Quantity)
    ON `cscy3200_01_grp_group3`.ORDER_ITEM TO 'employee';

CREATE USER IF NOT EXISTS 'admin'@'localhost' IDENTIFIED BY RANDOM PASSWORD;
CREATE USER IF NOT EXISTS 'employee'@'localhost' IDENTIFIED BY RANDOM PASSWORD;
CREATE USER IF NOT EXISTS 'takealookaround'@'localhost' IDENTIFIED BY RANDOM PASSWORD;

GRANT 'manager' TO 'admin'@'localhost';
GRANT 'employee' TO 'employee'@'localhost';
GRANT 'menu_reader' TO 'takealookaround'@'localhost';

SET DEFAULT ROLE 'manager' TO 'admin'@'localhost';
SET DEFAULT ROLE 'employee' TO 'employee'@'localhost';
SET DEFAULT ROLE 'menu_reader' TO 'takealookaround'@'localhost';

-- ----------------------------------------------------------------------------
-- SECTION 2: DATA PRIVACY & MASKED VIEWS
-- ----------------------------------------------------------------------------
-- Example: Masking sensitive customer/citizen contact data for public/clerk access\
CREATE OR REPLACE VIEW v_customer_masked AS
SELECT
   CustomerID,
   CONCAT(FirstName, ' ', LEFT(LastName, 1), '.') AS DisplayName
FROM CUSTOMER;

GRANT SELECT ON `cscy3200_01_grp_group3`.v_customer_masked TO 'employee';

-- ----------------------------------------------------------------------------
-- SECTION 3: SECONDARY INDEXING & QUERY PERFORMANCE TUNING
-- ----------------------------------------------------------------------------
-- Step 3.1: Profile Query Performance BEFORE Indexing
-- Before indexing, run the three EXPLAIN queries on the freshly seeded db. Save output for report.

-- Step 3.2: Create Composite Secondary Indexes
CREATE INDEX idx_order_customer_date
   ON CUSTOMER_ORDER (CustomerID, OrderDateTime);

CREATE INDEX idx_order_status_date
   ON CUSTOMER_ORDER (Status, OrderDateTime);

CREATE INDEX idx_payment_method_date
   ON PAYMENT (PaymentMethod, PaymentDateTime);

-- Step 3.3: Profile Query Performance AFTER Indexing
-- EXPLAIN ANALYZE
-- SELECT * FROM main_table WHERE filter_column = 'value' AND status = 'Active';

-- A. Customer orders by date
EXPLAIN FORMAT=TREE
SELECT OrderID, OrderDateTime, Status
FROM CUSTOMER_ORDER
WHERE CustomerID = 1
   AND OrderDateTime >= '2026-11-09'
   AND OrderDateTime < '2026-11-10'
ORDER BY OrderDateTime;

-- B. Pending order queue
EXPLAIN FORMAT=TREE
SELECT OrderID, OrderDateTime
FROM CUSTOMER_ORDER
WHERE Status = 'Pending'
ORDER BY OrderDateTime;

-- C. Cash payments by date
EXPLAIN FORMAT=TREE
SELECT OrderID, Amount, PaymentDateTime
FROM PAYMENT
WHERE PaymentMethod = 'Cash'
   AND PaymentDateTime >= '2026-11-12'
   AND PaymentDateTime < '2026-11-13'
ORDER BY PaymentDateTime;

-- ----------------------------------------------------------------------------
-- SECTION 4: CONCURRENCY SIMULATION & DISASTER RECOVERY CHECKLIST
-- ----------------------------------------------------------------------------
/*
WORKBENCH CONCURRENCY TEST
We used db_project (Session A) and db_project_b (Session B)
with the same school login.

Session A:
START TRANSACTION;
SELECT OrderID, Status
FROM cscy3200_01_grp_group3.CUSTOMER_ORDER
WHERE OrderID = 4
FOR UPDATE;

Session B, while A holds the lock:
START TRANSACTION;
UPDATE cscy3200_01_grp_group3.CUSTOMER_ORDER
SET Status = 'Cancelled'
WHERE OrderID = 4 AND Status = 'Pending';

Once B is waiting, run COMMIT; in A.
After B reports one row changed, run ROLLBACK; in B.

DISASTER RECOVERY
Export command used in Windows Command Prompt, with connection details replaced:
mysqldump -h HOST -P 3306 -u USERNAME -p --no-tablespaces --single-transaction --set-gtid-purged=OFF --triggers --events --result-file=database_backup_no_routines.sql cscy3200_01_grp_group3

Planned restore into a separate, empty database:
mysql -h RESTORE_HOST -u RESTORE_USER -p drink_shop_restore_test < database_backup_no_routines.sql

Restore verification is pending. The school account received Error 1044
when attempting to create the restore database.
*/
