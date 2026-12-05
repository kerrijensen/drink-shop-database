-- for use in sandbox, might need slight adjustments in actual DB
  
CREATE OR REPLACE VIEW v_customer_masked AS
SELECT
    CustomerID,
    CONCAT(FirstName, ' ', LEFT(LastName, 1), '.') AS DisplayName
FROM CUSTOMER;

-- Raw output
SELECT CustomerID, FirstName, LastName
FROM CUSTOMER
ORDER BY CustomerID;

-- Masked output
SELECT CustomerID, DisplayName
FROM v_customer_masked
ORDER BY CustomerID;
