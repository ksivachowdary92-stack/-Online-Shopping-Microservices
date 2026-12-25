-- =====================================================================
-- Order Service Schema & Dummy Data (PostgreSQL - orderdb)
-- Connect to 'orderdb' in pgAdmin before running this script.
-- Covers ALL order states:
--   PENDING, PENDING_PAYMENT, CONFIRMED, SHIPPED, DELIVERED,
--   CANCELLED, PAYMENT_FAILED
-- =====================================================================

CREATE TABLE IF NOT EXISTS orders (
    id              BIGSERIAL PRIMARY KEY,
    user_id         BIGINT NOT NULL,
    product_id      BIGINT NOT NULL,
    product_name    VARCHAR(255),
    quantity        INTEGER NOT NULL CHECK (quantity > 0),
    unit_price      DOUBLE PRECISION NOT NULL CHECK (unit_price > 0),
    total_amount    DOUBLE PRECISION NOT NULL CHECK (total_amount > 0),
    payment_method  VARCHAR(50) NOT NULL DEFAULT 'UPI',
    payment_id      BIGINT,
    status          VARCHAR(50) NOT NULL DEFAULT 'PENDING',
    order_date      TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
);

INSERT INTO orders (user_id, product_id, product_name, quantity, unit_price, total_amount, payment_method, payment_id, status) VALUES
    (1, 1, 'Laptop', 1, 55000.00, 55000.00, 'UPI', 1, 'DELIVERED'),
    (2, 2, 'Smartphone', 1, 74999.00, 74999.00, 'CARD', 2, 'SHIPPED'),
    (3, 3, 'Headphones', 2, 29990.00, 59980.00, 'NET_BANKING', 3, 'CONFIRMED'),
    (4, 4, 'Smartwatch', 1, 41900.00, 41900.00, 'COD', 4, 'PENDING_PAYMENT'),
    (1, 5, 'Mechanical Keyboard', 1, 8499.00, 8499.00, 'UPI', NULL, 'PENDING'),
    (2, 6, 'Gaming Monitor', 1, 22500.00, 22500.00, 'CARD', 5, 'PAYMENT_FAILED'),
    (3, 8, 'USB-C Hub', 2, 3499.00, 6998.00, 'UPI', 6, 'CANCELLED');

SELECT * FROM orders ORDER BY id;
