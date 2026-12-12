-- ============================================================================
-- CSCY 3200: Database Systems — Week 6 Master Idempotent Build Script
-- Topic: Final Project Integration, Database Build Automation & System Testing
-- Instructions: Run this script in MySQL Workbench or mysql CLI to cleanly 
--               rebuild the entire database environment from scratch.
-- ============================================================================

-- ----------------------------------------------------------------------------
-- SECTION 1: SYSTEM INITIALIZATION & IDEMPOTENT CLEANUP
-- ----------------------------------------------------------------------------
-- Preserve the schema and its assigned permissions.
USE cscy3200_01_grp_group3;

SET SQL_MODE = 'STRICT_TRANS_TABLES,NO_ENGINE_SUBSTITUTION';

-- ----------------------------------------------------------------------------
-- SECTION 2: 3NF RELATIONAL SCHEMA DDL
-- ----------------------------------------------------------------------------
-- Reset project tables before rebuilding.
-- This deletes existing records in these eight tables.
DROP TABLE IF EXISTS ORDER_STATUS_AUDIT;
DROP TABLE IF EXISTS PAYMENT;
DROP TABLE IF EXISTS ORDER_ITEM;
DROP TABLE IF EXISTS CUSTOMER_ORDER;
DROP TABLE IF EXISTS CUSTOMER;
DROP TABLE IF EXISTS MENU_ITEM;
DROP TABLE IF EXISTS EMPLOYEE;
DROP TABLE IF EXISTS CATEGORY;

CREATE TABLE CATEGORY ( 
    CategoryID INT AUTO_INCREMENT PRIMARY KEY, -- assigns each category unique ID automatically
    CategoryName VARCHAR(50) NOT NULL, -- requires category name, up to 50 chars
    CONSTRAINT uq_category_name UNIQUE (CategoryName) -- prevents duplicate category names
);

CREATE TABLE MENU_ITEM (
    MenuItemID INT AUTO_INCREMENT PRIMARY KEY,
    CategoryID INT NOT NULL,
    Name VARCHAR(100) NOT NULL,
    Description VARCHAR(255),
    Price DECIMAL(8,2) NOT NULL, -- stores correct dec. prices
    IsAvailable BOOLEAN NOT NULL DEFAULT TRUE,

    CONSTRAINT chk_menu_price CHECK (Price >= 0), -- no negative prices
    CONSTRAINT chk_menu_available CHECK (IsAvailable IN (0, 1)),

    CONSTRAINT fk_menu_category
        FOREIGN KEY (CategoryID)
        REFERENCES CATEGORY(CategoryID)
        ON DELETE RESTRICT -- dont let it delete if the category is referenced
        ON UPDATE CASCADE -- updates drink references if category ID changes
);

CREATE TABLE EMPLOYEE (
    EmployeeID INT AUTO_INCREMENT PRIMARY KEY,
    FirstName VARCHAR(50) NOT NULL,
    LastName VARCHAR(50) NOT NULL,
    JobTitle VARCHAR(50) NOT NULL,
    ManagerID INT,

    CONSTRAINT fk_employee_manager
        FOREIGN KEY (ManagerID)
        REFERENCES EMPLOYEE(EmployeeID)
        ON DELETE SET NULL
        ON UPDATE RESTRICT
);

CREATE TABLE CUSTOMER (
    CustomerID INT AUTO_INCREMENT PRIMARY KEY,
    FirstName VARCHAR(50) NOT NULL,
    LastName VARCHAR(50) NOT NULL,
    EmployeeID INT,

    CONSTRAINT uq_customer_employee UNIQUE (EmployeeID),

    CONSTRAINT fk_customer_employee
        FOREIGN KEY (EmployeeID)
        REFERENCES EMPLOYEE(EmployeeID)
        ON DELETE SET NULL
        ON UPDATE CASCADE
);

CREATE TABLE CUSTOMER_ORDER (
    OrderID INT AUTO_INCREMENT PRIMARY KEY,
    CustomerID INT NOT NULL,
    EmployeeID INT NOT NULL,
    OrderDateTime DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    Status VARCHAR(20) NOT NULL DEFAULT 'Pending',

    CONSTRAINT chk_order_status
        CHECK (Status IN ('Pending', 'Completed', 'Cancelled')),

    CONSTRAINT fk_order_customer
        FOREIGN KEY (CustomerID)
        REFERENCES CUSTOMER(CustomerID)
        ON DELETE RESTRICT
        ON UPDATE CASCADE,

    CONSTRAINT fk_order_employee
        FOREIGN KEY (EmployeeID)
        REFERENCES EMPLOYEE(EmployeeID)
        ON DELETE RESTRICT
        ON UPDATE CASCADE
);

CREATE TABLE ORDER_ITEM (
    OrderID INT NOT NULL,
    MenuItemID INT NOT NULL,
    Quantity INT NOT NULL,
    UnitPrice DECIMAL(8,2) NOT NULL,

    PRIMARY KEY (OrderID, MenuItemID),

    CONSTRAINT chk_order_item_quantity CHECK (Quantity > 0),
    CONSTRAINT chk_order_item_price CHECK (UnitPrice >= 0),

    CONSTRAINT fk_order_item_order
        FOREIGN KEY (OrderID)
        REFERENCES CUSTOMER_ORDER(OrderID)
        ON DELETE CASCADE
        ON UPDATE CASCADE,

    CONSTRAINT fk_order_item_menu
        FOREIGN KEY (MenuItemID)
        REFERENCES MENU_ITEM(MenuItemID)
        ON DELETE RESTRICT
        ON UPDATE CASCADE
);

CREATE TABLE PAYMENT (
    PaymentID INT AUTO_INCREMENT PRIMARY KEY,
    OrderID INT NOT NULL,
    Amount DECIMAL(8,2) NOT NULL,
    PaymentMethod VARCHAR(20) NOT NULL,
    PaymentDateTime DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT uq_payment_order UNIQUE (OrderID),

    CONSTRAINT chk_payment_amount CHECK (Amount >= 0),

    CONSTRAINT chk_payment_method
        CHECK (PaymentMethod IN ('Cash', 'Card', 'Employee')),

    CONSTRAINT fk_payment_order
        FOREIGN KEY (OrderID)
        REFERENCES CUSTOMER_ORDER(OrderID)
        ON DELETE RESTRICT
        ON UPDATE CASCADE
);

-- Stores a historical record of order status changes.
CREATE TABLE ORDER_STATUS_AUDIT (
    AuditID INT AUTO_INCREMENT PRIMARY KEY,
    OrderID INT NOT NULL,
    OldStatus VARCHAR(20) NOT NULL,
    NewStatus VARCHAR(20) NOT NULL,
    ChangedAt TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
);

-- ----------------------------------------------------------------------------
-- SECTION 3: MOCK DATA SEEDING
-- ----------------------------------------------------------------------------
-- Categories must exist before their menu items.
INSERT INTO CATEGORY (CategoryID, CategoryName)
VALUES
    (1, 'Coffee'),
    (2, 'Tea'),
    (3, 'Soda');

-- Include one unavailable drink to represent a sold-out item.
INSERT INTO MENU_ITEM
    (MenuItemID, CategoryID, Name, Description, Price, IsAvailable)
VALUES
    (1, 1, 'Americano', 'Espresso with hot water', 3.00, TRUE),
    (2, 1, 'Latte', 'Espresso with steamed milk', 4.50, TRUE),
    (3, 1, 'Mocha', 'Espresso with chocolate and milk', 5.00, FALSE),
    (4, 2, 'Black Tea', 'Hot black tea', 2.50, TRUE),
    (5, 2, 'Iced Green Tea', 'Green tea served over ice', 3.00, TRUE),
    (6, 3, 'Diet Coke', 'Classic diet coke soda', 2.00, TRUE),
    (7, 3, 'Dr. Pepper', 'Classic dr. pepper soda', 2.00, TRUE),
    (8, 3, 'Root Beer', 'Classic root beer', 2.50, TRUE);

    -- Employees: one manager and two baristas.
INSERT INTO EMPLOYEE
    (EmployeeID, FirstName, LastName, JobTitle, ManagerID)
VALUES
    (1, 'Alex', 'Rivera', 'Manager', NULL);

INSERT INTO EMPLOYEE
    (EmployeeID, FirstName, LastName, JobTitle, ManagerID)
VALUES
    (2, 'Jordan', 'Lee', 'Barista', 1),
    (3, 'Sam', 'Wilson', 'Barista', 1);

-- Jordan also has a customer record for employee purchases.
INSERT INTO CUSTOMER
    (CustomerID, FirstName, LastName, EmployeeID)
VALUES
    (1, 'Taylor', 'Brown', NULL),
    (2, 'Morgan', 'Davis', NULL),
    (3, 'Jordan', 'Lee', 2),
    (4, 'Casey', 'Garcia', NULL),
    (5, 'Riley', 'Smith', NULL);

INSERT INTO CUSTOMER_ORDER
    (OrderID, CustomerID, EmployeeID, OrderDateTime, Status)
VALUES
    (1, 1, 2, '2026-11-08 09:00:00', 'Completed'),
    (2, 2, 3, '2026-11-08 09:15:00', 'Completed'),
    (3, 3, 3, '2026-11-08 09:30:00', 'Completed'),
    (4, 4, 2, '2026-11-08 09:45:00', 'Pending'),
    (5, 5, 2, '2026-11-08 10:00:00', 'Cancelled');

-- Prices reflect what was charged at the time of ordering.
INSERT INTO ORDER_ITEM
    (OrderID, MenuItemID, Quantity, UnitPrice)
VALUES
    (1, 1, 1, 3.00),
    (1, 2, 2, 4.50),
    (2, 4, 1, 2.50),
    (2, 6, 1, 2.00),
    (3, 2, 1, 0.00),
    (4, 5, 2, 3.00),
    (5, 8, 1, 2.50);

-- Only completed orders have payment records in this dataset.
INSERT INTO PAYMENT
    (PaymentID, OrderID, Amount, PaymentMethod, PaymentDateTime)
VALUES
    (1, 1, 12.00, 'Card', '2026-11-08 09:02:00'),
    (2, 2, 4.50, 'Cash', '2026-11-08 09:17:00'),
    (3, 3, 0.00, 'Employee', '2026-11-08 09:32:00');

-- Additional customers:
-- Avery has no orders; Sam is another employee purchaser.
INSERT INTO CUSTOMER
    (CustomerID, FirstName, LastName, EmployeeID)
VALUES
    (6, 'Avery', 'Chen', NULL),
    (7, 'Sam', 'Wilson', 3);

-- Additional orders across multiple dates.
INSERT INTO CUSTOMER_ORDER
    (OrderID, CustomerID, EmployeeID, OrderDateTime, Status)
VALUES
    (6, 1, 2, '2026-11-09 08:00:00', 'Completed'),
    (7, 2, 3, '2026-11-09 08:15:00', 'Completed'),
    (8, 4, 2, '2026-11-09 09:00:00', 'Completed'),
    (9, 1, 3, '2026-11-09 10:00:00', 'Completed'),
    (10, 3, 3, '2026-11-09 10:30:00', 'Completed'),
    (11, 5, 2, '2026-11-10 08:00:00', 'Completed'),
    (12, 4, 3, '2026-11-10 09:00:00', 'Completed'),
    (13, 2, 2, '2026-11-10 10:00:00', 'Completed'),
    (14, 1, 3, '2026-11-07 08:00:00', 'Completed'),
    (15, 5, 2, '2026-11-11 08:00:00', 'Completed'),
    (16, 4, 3, '2026-11-11 09:00:00', 'Completed'),
    (17, 2, 2, '2026-11-11 10:00:00', 'Completed'),
    (18, 7, 2, '2026-11-11 10:30:00', 'Completed'),
    (19, 1, 3, '2026-11-12 08:00:00', 'Completed'),
    (20, 5, 2, '2026-11-12 09:00:00', 'Completed'),
    (21, 2, 3, '2026-11-12 10:00:00', 'Completed'),
    (22, 4, 2, '2026-11-12 10:15:00', 'Pending'),
    (23, 5, 3, '2026-11-12 10:20:00', 'Cancelled'),
    (24, 1, 2, '2026-11-12 10:25:00', 'Pending'),
    (25, 2, 3, '2026-11-12 10:30:00', 'Cancelled');

INSERT INTO ORDER_ITEM
    (OrderID, MenuItemID, Quantity, UnitPrice)
VALUES
    (6, 1, 2, 3.00),
    (6, 2, 1, 4.50),
    (7, 4, 2, 2.50),
    (7, 5, 1, 3.00),
    (8, 6, 2, 2.00),
    (8, 7, 3, 2.00),
    (9, 2, 3, 4.50),

    -- Free employee latte.
    (10, 2, 1, 0.00),

    (11, 1, 3, 3.00),
    (11, 4, 1, 2.50),
    (12, 6, 1, 2.00),
    (12, 7, 2, 2.00),
    (13, 5, 2, 3.00),

    -- Historical latte price differs from today's menu price.
    (14, 2, 2, 4.00),

    (15, 1, 1, 3.00),
    (15, 2, 2, 4.50),
    (16, 6, 1, 2.00),
    (17, 4, 4, 2.50),
    (17, 5, 1, 3.00),

    -- Free employee tea.
    (18, 5, 1, 0.00),

    (19, 1, 2, 3.00),
    (20, 2, 1, 4.50),
    (20, 4, 1, 2.50),
    (21, 1, 1, 3.00),
    (21, 5, 1, 3.00),

    -- Pending and cancelled items must not count as sales.
    (22, 2, 2, 4.50),
    (23, 8, 2, 2.50),
    (24, 4, 1, 2.50),
    (25, 6, 5, 2.00);

-- Payments match completed order totals.
-- Pending and cancelled orders have no payments.
INSERT INTO PAYMENT
    (PaymentID, OrderID, Amount, PaymentMethod, PaymentDateTime)
VALUES
    (4, 6, 10.50, 'Card', '2026-11-09 08:02:00'),
    (5, 7, 8.00, 'Cash', '2026-11-09 08:17:00'),
    (6, 8, 10.00, 'Card', '2026-11-09 09:02:00'),
    (7, 9, 13.50, 'Card', '2026-11-09 10:02:00'),
    (8, 10, 0.00, 'Employee', '2026-11-09 10:32:00'),
    (9, 11, 11.50, 'Cash', '2026-11-10 08:02:00'),
    (10, 12, 6.00, 'Card', '2026-11-10 09:02:00'),
    (11, 13, 6.00, 'Cash', '2026-11-10 10:02:00'),
    (12, 14, 8.00, 'Card', '2026-11-07 08:02:00'),
    (13, 15, 12.00, 'Card', '2026-11-11 08:02:00'),
    (14, 16, 2.00, 'Cash', '2026-11-11 09:02:00'),
    (15, 17, 13.00, 'Card', '2026-11-11 10:02:00'),
    (16, 18, 0.00, 'Employee', '2026-11-11 10:32:00'),
    (17, 19, 6.00, 'Cash', '2026-11-12 08:02:00'),
    (18, 20, 7.00, 'Card', '2026-11-12 09:02:00'),
    (19, 21, 6.00, 'Cash', '2026-11-12 10:02:00');

-- ----------------------------------------------------------------------------
-- SECTION 4: VIEWS & PRIVACY MASKING
-- ----------------------------------------------------------------------------
-- QUERY 6
-- View of pending orders and their items 
-- Uses INVOKER security so access follows the 
-- permissions of the account querying the view.
CREATE OR REPLACE
SQL SECURITY INVOKER
VIEW do_live_order_tracking AS
SELECT
	co.OrderID,
	CONCAT(c.FirstName, ' ', c.LastName) AS CustomerName,
	co.Status,
	co.OrderDateTime,
	menu.Name AS DrinkName,
	oi.Quantity
FROM CUSTOMER_ORDER AS co
INNER JOIN CUSTOMER AS c ON co.CustomerID = c.CustomerID
INNER JOIN ORDER_ITEM AS oi ON co.OrderID = oi.OrderID
INNER JOIN MENU_ITEM AS menu ON oi.MenuItemID = menu.MenuItemID
WHERE co.Status = 'Pending';

-- Provide limited customer information to employees.
CREATE OR REPLACE SQL SECURITY DEFINER VIEW v_customer_masked AS
SELECT
    CustomerID,
    CONCAT(FirstName, ' ', LEFT(LastName, 1), '.') AS DisplayName
FROM CUSTOMER;

-- ----------------------------------------------------------------------------
-- SECTION 5: STORED PROCEDURES & ACID TRANSACTIONS
-- ----------------------------------------------------------------------------
DROP PROCEDURE IF EXISTS sp_complete_order;

DELIMITER $$

CREATE PROCEDURE sp_complete_order(
    IN p_order_id INT,
    IN p_payment_method VARCHAR(20),
    OUT p_status_code INT,
    OUT p_message VARCHAR(255)
)
BEGIN
    DECLARE v_order_status VARCHAR(20) DEFAULT NULL;
    DECLARE v_customer_id INT;
    DECLARE v_amount DECIMAL(8, 2);
    DECLARE v_payment_method VARCHAR(20);
    DECLARE v_condition_count INT;

    -- Capture the error before rolling back the checkout.
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        GET STACKED DIAGNOSTICS v_condition_count = NUMBER;
        GET STACKED DIAGNOSTICS CONDITION v_condition_count
            p_status_code = MYSQL_ERRNO,
            p_message = MESSAGE_TEXT;
        ROLLBACK;
    END;

    DECLARE CONTINUE HANDLER FOR NOT FOUND SET v_order_status = NULL;

    START TRANSACTION;

    -- Hold the order lock until checkout commits or rolls back.
    SELECT Status, CustomerID
    INTO v_order_status, v_customer_id
    FROM CUSTOMER_ORDER
    WHERE OrderID = p_order_id
    FOR UPDATE;

    IF v_order_status IS NULL THEN
        SIGNAL SQLSTATE '45000'
            SET MYSQL_ERRNO = 51001,
                MESSAGE_TEXT = 'Order does not exist.';
    ELSEIF v_order_status <> 'Pending' THEN
        SIGNAL SQLSTATE '45000'
            SET MYSQL_ERRNO = 51002,
                MESSAGE_TEXT = 'Order is no longer pending.';
    END IF;

    -- Calculate the total using the prices stored on the order.
    SELECT SUM(Quantity * UnitPrice)
    INTO v_amount
    FROM ORDER_ITEM
    WHERE OrderID = p_order_id;

    IF v_amount IS NULL THEN
        SIGNAL SQLSTATE '45000'
            SET MYSQL_ERRNO = 51003,
                MESSAGE_TEXT = 'Order has no items.';
    END IF;

    SET v_payment_method = p_payment_method;

    IF EXISTS (
        SELECT 1
        FROM CUSTOMER
        WHERE CustomerID = v_customer_id
          AND EmployeeID IS NOT NULL
    ) THEN
        -- Apply free employee drink pricing
        UPDATE ORDER_ITEM
        SET UnitPrice = 0.00
        WHERE OrderID = p_order_id;
        SET v_amount = 0.00;
        SET v_payment_method = 'Employee';
    ELSEIF p_payment_method IS NULL
        OR p_payment_method NOT IN ('Cash', 'Card') THEN
        SIGNAL SQLSTATE '45000'
            SET MYSQL_ERRNO = 51004,
                MESSAGE_TEXT = 'Use Cash or Card for this order.';
    END IF;

    INSERT INTO PAYMENT (OrderID, Amount, PaymentMethod)
    VALUES (p_order_id, v_amount, v_payment_method);

    UPDATE CUSTOMER_ORDER
    SET Status = 'Completed'
    WHERE OrderID = p_order_id;

    COMMIT;

    SET p_status_code = 0;
    SET p_message = 'Order completed.';
END$$

DELIMITER ;
-- ----------------------------------------------------------------------------
-- SECTION 6: AUTOMATED AUDIT & VALIDATION TRIGGERS
-- ----------------------------------------------------------------------------
-- Automatically log changes to order status.
DROP TRIGGER IF EXISTS we_like_money;
DROP TRIGGER IF EXISTS audit_order_status;

DELIMITER $$

CREATE TRIGGER audit_order_status
AFTER UPDATE ON CUSTOMER_ORDER
FOR EACH ROW
BEGIN
    IF OLD.Status <> NEW.Status THEN
        INSERT INTO ORDER_STATUS_AUDIT (OrderID, OldStatus, NewStatus)
        VALUES (NEW.OrderID, OLD.Status, NEW.Status);
    END IF;
END$$

DELIMITER ;

-- Prevent deletion of employees with pending orders
DROP TRIGGER IF EXISTS active_order;

DELIMITER $$

CREATE TRIGGER active_order
BEFORE DELETE ON EMPLOYEE
FOR EACH ROW
BEGIN
    IF EXISTS (
        SELECT 1
        FROM CUSTOMER_ORDER
        WHERE EmployeeID = OLD.EmployeeID
          AND Status = 'Pending'
    ) THEN
        SIGNAL SQLSTATE '45000'
            SET MYSQL_ERRNO = 51005,
                MESSAGE_TEXT = 'Cannot delete an employee with a pending order.';
    END IF;
END$$

DELIMITER ;

-- ----------------------------------------------------------------------------
-- SECTION 7: DBA SECURITY, RBAC & ROLES
-- ----------------------------------------------------------------------------
-- Role-Based Access Control (RBAC)
-- Implements least-privilege permissions.
-- Requires administrative privileges to execute.

-- Create roles.
CREATE ROLE IF NOT EXISTS 'group3_db_admin_role';
CREATE ROLE IF NOT EXISTS 'group3_staff_clerk_role';
CREATE ROLE IF NOT EXISTS 'group3_public_user_role';

-- Manager: full project database access.
GRANT ALL PRIVILEGES ON cscy3200_01_grp_group3.*
TO 'group3_db_admin_role';

-- Employee: read menu and category information.
GRANT SELECT ON cscy3200_01_grp_group3.CATEGORY
TO 'group3_staff_clerk_role';

GRANT SELECT ON cscy3200_01_grp_group3.MENU_ITEM
TO 'group3_staff_clerk_role';

-- Employee: access masked customer information.
GRANT SELECT ON cscy3200_01_grp_group3.v_customer_masked
TO 'group3_staff_clerk_role';

-- Employee: view and create orders.
GRANT SELECT, INSERT ON cscy3200_01_grp_group3.CUSTOMER_ORDER
TO 'group3_staff_clerk_role';

GRANT SELECT, INSERT, UPDATE ON cscy3200_01_grp_group3.ORDER_ITEM
TO 'group3_staff_clerk_role';

-- Employee: complete checkout through the stored procedure.
GRANT EXECUTE ON PROCEDURE cscy3200_01_grp_group3.sp_complete_order
TO 'group3_staff_clerk_role';

-- Public: read menu and category information only.
GRANT SELECT ON cscy3200_01_grp_group3.CATEGORY
TO 'group3_public_user_role';

GRANT SELECT ON cscy3200_01_grp_group3.MENU_ITEM
TO 'group3_public_user_role';

-- Create demonstration accounts with generated passwords.
CREATE USER IF NOT EXISTS 'group3_admin_user'@'localhost'
IDENTIFIED BY RANDOM PASSWORD;

CREATE USER IF NOT EXISTS 'group3_clerk_user'@'localhost'
IDENTIFIED BY RANDOM PASSWORD;

CREATE USER IF NOT EXISTS 'group3_public_user'@'localhost'
IDENTIFIED BY RANDOM PASSWORD;

-- Assign roles to users.
GRANT 'group3_db_admin_role'
TO 'group3_admin_user'@'localhost';

GRANT 'group3_staff_clerk_role'
TO 'group3_clerk_user'@'localhost';

GRANT 'group3_public_user_role'
TO 'group3_public_user'@'localhost';

-- Activate assigned roles upon login.
SET DEFAULT ROLE 'group3_db_admin_role'
TO 'group3_admin_user'@'localhost';

SET DEFAULT ROLE 'group3_staff_clerk_role'
TO 'group3_clerk_user'@'localhost';

SET DEFAULT ROLE 'group3_public_user_role'
TO 'group3_public_user'@'localhost';
-- ----------------------------------------------------------------------------
-- SECTION 8: SECONDARY INDEXES & PERFORMANCE TUNING
-- ----------------------------------------------------------------------------
-- Optimize customer order history queries.
CREATE INDEX idx_order_customer_date
    ON CUSTOMER_ORDER (CustomerID, OrderDateTime);

-- Optimize the pending order queue.
CREATE INDEX idx_order_status_date
    ON CUSTOMER_ORDER (Status, OrderDateTime);

-- Optimize payment method and date-range queries.
CREATE INDEX idx_payment_method_date
    ON PAYMENT (PaymentMethod, PaymentDateTime);

-- ----------------------------------------------------------------------------
-- SECTION 9: INTEGRATION VERIFICATION & SYSTEM DEMONSTRATION
-- ----------------------------------------------------------------------------
-- Verify live order tracking view 
SELECT *
FROM do_live_order_tracking
ORDER BY OrderDateTime, OrderID, DrinkName;

-- Verify masked customer information.
SELECT *
FROM v_customer_masked
ORDER BY CustomerID;

-- 1. Table Row Counts Verification
-- Verify seeded table row counts.
SELECT 'CATEGORY' AS TableName, COUNT(*) AS RecordCount FROM CATEGORY
UNION ALL
SELECT 'MENU_ITEM', COUNT(*) FROM MENU_ITEM
UNION ALL
SELECT 'EMPLOYEE', COUNT(*) FROM EMPLOYEE
UNION ALL
SELECT 'CUSTOMER', COUNT(*) FROM CUSTOMER
UNION ALL
SELECT 'CUSTOMER_ORDER', COUNT(*) FROM CUSTOMER_ORDER
UNION ALL
SELECT 'ORDER_ITEM', COUNT(*) FROM ORDER_ITEM
UNION ALL
SELECT 'PAYMENT', COUNT(*) FROM PAYMENT
UNION ALL
SELECT 'ORDER_STATUS_AUDIT', COUNT(*) FROM ORDER_STATUS_AUDIT;

-- Verify stored procedure error handling
-- Expected: 51001, 'Order does not exist'
CALL sp_complete_order(NULL, 'Cash', @status_code, @message);
SELECT @status_code AS StatusCode, @message AS Message;

-- Verify audit table initialization
-- Expected: 0 records following a clean build
SELECT COUNT(*) AS AuditCount
FROM ORDER_STATUS_AUDIT;

-- Verify both automated triggers are installed
SHOW TRIGGERS;

-- Verify role privileges.
SHOW GRANTS FOR 'group3_db_admin_role';
SHOW GRANTS FOR 'group3_staff_clerk_role';
SHOW GRANTS FOR 'group3_public_user_role';

-- Verify effective user permissions.
SHOW GRANTS FOR 'group3_clerk_user'@'localhost'
USING 'group3_staff_clerk_role';

SHOW GRANTS FOR 'group3_public_user'@'localhost'
USING 'group3_public_user_role';

-- Verify composite secondary indexes.
SELECT TABLE_NAME, INDEX_NAME, SEQ_IN_INDEX, COLUMN_NAME
FROM INFORMATION_SCHEMA.STATISTICS
WHERE TABLE_SCHEMA = DATABASE()
  AND INDEX_NAME IN (
      'idx_order_customer_date',
      'idx_order_status_date',
      'idx_payment_method_date'
  )
ORDER BY TABLE_NAME, INDEX_NAME, SEQ_IN_INDEX;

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


