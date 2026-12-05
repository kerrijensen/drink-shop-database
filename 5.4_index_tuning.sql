-- 5.4 Secondary indexes

-- Customer order history by date
CREATE INDEX idx_order_customer_date
    ON CUSTOMER_ORDER (CustomerID, OrderDateTime);

-- Pending orders in chronological order
CREATE INDEX idx_order_status_date
    ON CUSTOMER_ORDER (Status, OrderDateTime);

-- Cash payment lookup by date
CREATE INDEX idx_payment_method_date
    ON PAYMENT (PaymentMethod, PaymentDateTime);
