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
