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
