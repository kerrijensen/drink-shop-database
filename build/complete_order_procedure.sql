-- 0 -> order completed
-- 51001 -> order does not exist
-- 51002 -> order is not longer pending
-- 51003 -> order has no items
-- 51004 -> regular customer needs to pay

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

-- Test: Reject a missing order.
-- Expected: 51001, 'Order does not exist.'
CALL sp_complete_order(NULL, 'Cash', @status_code, @message);
SELECT @status_code AS StatusCode, @message AS Message;
