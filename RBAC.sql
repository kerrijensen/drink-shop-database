CREATE ROLE 'Manager, Employee, Menu_Reader';
GRANT ALL ON drink-shop-database.* TO 'Manager;
GRANT SELECT, INSERT, UPDATE, DELETE ON drink-shop-database.* TO 'Employee';
GRANT SELECT ON drink-shop-database.* TO 'Menu_Reader';
