-- Connie did this. It makes Role Based Access Control. I have no clue if it works or not

--Creates the users
CREATE USER 'admin@localhost';
CREATE USER 'employee@localhost';
CREATE USER 'takealookaround@localhost';

-- Creates the roles
CREATE ROLE 'Manager, Employee, Menu_Reader';
GRANT ALL ON drink-shop-database.* TO 'Manager';
GRANT 'SELECT, INSERT, UPDATE, DELETE' ON drink-shop-database.* TO 'Employee';
GRANT 'SELECT' ON drink-shop-database.* TO 'Menu_Reader';

--Gives roles to users
GRANT 'Manager' TO 'admin@localhost';
GRANT 'Employee' TO 'employee@localhost';
GRANT 'Menu_Reader' TO 'takealookaround@localhost';
