-- QUERY 4
-- Project-defined target: payment recorded within 180 seconds. (3 mins)
-- Measures order-to-payment time, not drink preparation time.
-- returns one row per employee and customer type

WITH OrderTiming AS (
    SELECT
        e.EmployeeID,
        CONCAT(e.FirstName, ' ', e.LastName) AS EmployeeName,
        CASE
            WHEN c.EmployeeID IS NULL THEN 'Regular customer'
            ELSE 'Employee customer'
        END AS CustomerType,
        p.PaymentID,
        TIMESTAMPDIFF(
            SECOND, co.OrderDateTime, p.PaymentDateTime
        ) AS PaymentSeconds
    FROM EMPLOYEE AS e
    JOIN CUSTOMER_ORDER AS co
        ON co.EmployeeID = e.EmployeeID
    JOIN CUSTOMER AS c
        ON c.CustomerID = co.CustomerID
    LEFT JOIN PAYMENT AS p
        ON p.OrderID = co.OrderID
    WHERE co.Status = 'Completed'
)
SELECT
    EmployeeID,
    EmployeeName,
    CustomerType,
    COUNT(*) AS CompletedOrders,
    SUM(CASE WHEN PaymentSeconds BETWEEN 0 AND 180 THEN 1 ELSE 0 END)
        AS WithinTarget,
    SUM(CASE WHEN PaymentSeconds > 180 THEN 1 ELSE 0 END)
        AS LatePayments,
    SUM(CASE WHEN PaymentID IS NULL THEN 1 ELSE 0 END)
        AS MissingPayments,
    SUM(CASE WHEN PaymentSeconds < 0 THEN 1 ELSE 0 END)
        AS InvalidPaymentTimes,
    ROUND(
        100.0 * SUM(
            CASE WHEN PaymentSeconds BETWEEN 0 AND 180 THEN 1 ELSE 0 END
        ) / COUNT(*),
        2
    ) AS WithinTargetPercentage
FROM OrderTiming
GROUP BY EmployeeID, EmployeeName, CustomerType
ORDER BY WithinTargetPercentage DESC, EmployeeID, CustomerType;
