-- QUERY 6
-- View of pending orders and their items 
-- Uses INVOKER security so access follows the 
-- permissions of the account querying the view.
CREATE OR REPLACE
SQL SECURITY INVOKER
VIEW do_live_order_tracking AS
SELECT
	co.OrderID,
	CONCAT(c.FirstName, ' ', c.LastName) AS CustomerName,
	co.Status,
	co.OrderDateTime,
	menu.Name AS DrinkName,
	oi.Quantity
FROM CUSTOMER_ORDER AS co
INNER JOIN CUSTOMER AS c ON co.CustomerID = c.CustomerID
INNER JOIN ORDER_ITEM AS oi ON co.OrderID = oi.OrderID
INNER JOIN MENU_ITEM AS menu ON oi.MenuItemID = menu.MenuItemID
WHERE co.Status = 'Pending';

SELECT *
FROM do_live_order_tracking
ORDER BY OrderDateTime, OrderID, DrinkName;
