-- Test 1: Prevent deleting an employee with a pending order.
-- The SELECT must return at least one row for this test.
SELECT OrderID, EmployeeID, Status
FROM CUSTOMER_ORDER
WHERE EmployeeID = 2 AND Status = 'Pending';

START TRANSACTION;

-- Expected: ERROR 51005 (45000)
-- Cannot delete an employee with a pending order.
DELETE FROM EMPLOYEE WHERE EmployeeID = 2;

-- Run this separately after the expected error, in the same connection.
ROLLBACK;


-- Test 2: Audit a change from Pending to Cancelled.
-- Order 22 must be Pending before running this test.
START TRANSACTION;

UPDATE CUSTOMER_ORDER
SET Status = 'Cancelled'
WHERE OrderID = 22 AND Status = 'Pending';

-- Expected: the newest audit row shows Pending -> Cancelled.
SELECT OrderID, OldStatus, NewStatus
FROM ORDER_STATUS_AUDIT
WHERE OrderID = 22
ORDER BY AuditID DESC
LIMIT 1;

ROLLBACK;
