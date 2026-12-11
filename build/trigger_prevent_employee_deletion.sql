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
