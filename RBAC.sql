-- Connie did this. It makes Role Based Access Control. I have no clue if it works or not

--Creates the users
CREATE USER 'admin';
CREATE USER 'employee';
CREATE USER 'takealookaround';

-- Creates the roles
CREATE ROLE 'Manager';
GRANT ALL ON drink-shop-database.* TO 'Manager';

CREATE ROLE 'Employee';
GRANT 'SELECT, INSERT, UPDATE, DELETE' ON drink-shop-database.* TO 'Employee';


CREATE ROLE 'Menu_Reader';
GRANT 'SELECT' ON drink-shop-database.* TO 'Menu_Reader';

--Gives roles to users
GRANT 'Manager' TO 'admin';
GRANT 'Employee' TO 'employee';
GRANT 'Menu_Reader' TO 'takealookaround';
