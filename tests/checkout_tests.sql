-- Test 1: Complete a pending, unpaid order with items.
-- Expected: 0, 'Order completed.'
CALL sp_complete_order(4, 'Card', @status_code, @message);
SELECT @status_code AS StatusCode, @message AS Message;

-- Verify that order 4 is Completed and has a payment.
SELECT co.OrderID, co.Status, p.Amount, p.PaymentMethod
FROM CUSTOMER_ORDER AS co
LEFT JOIN PAYMENT AS p ON p.OrderID = co.OrderID
WHERE co.OrderID = 4;

-- Test 2: Try to complete the same order again.
-- Expected: 51002, 'Order is no longer pending.'
CALL sp_complete_order(4, 'Card', @status_code, @message);
SELECT @status_code AS StatusCode, @message AS Message;

-- Verify that the second call did not add another payment.
-- Expected: 1
SELECT COUNT(*) AS PaymentCount
FROM PAYMENT
WHERE OrderID = 4;

-- Test 3: Try to complete a missing order.
-- Expected: 51001, 'Order does not exist.'
CALL sp_complete_order(NULL, 'Card', @status_code, @message);
SELECT @status_code AS StatusCode, @message AS Message;
