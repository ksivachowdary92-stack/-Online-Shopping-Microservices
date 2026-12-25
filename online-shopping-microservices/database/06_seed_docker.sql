-- =====================================================================
-- Docker Compose Automatic Seed Script (runs after init-docker.sql)
-- Creates tables & inserts dummy data covering ALL states across all 4 DBs
-- =====================================================================

\c productdb;
CREATE TABLE IF NOT EXISTS products (
    id          BIGSERIAL PRIMARY KEY,
    name        VARCHAR(255) NOT NULL,
    description TEXT,
    price       DOUBLE PRECISION NOT NULL CHECK (price > 0),
    quantity    INTEGER NOT NULL CHECK (quantity >= 0)
);
INSERT INTO products (name, description, price, quantity) VALUES
    ('Laptop', 'Dell Inspiron 15 Laptop - 16GB RAM, 512GB SSD', 55000.00, 12),
    ('Smartphone', 'Samsung Galaxy S24 - 256GB Phantom Black', 74999.00, 20),
    ('Headphones', 'Sony WH-1000XM5 Noise Cancelling Headphones', 29990.00, 8),
    ('Smartwatch', 'Apple Watch Series 9 - GPS 45mm', 41900.00, 3),
    ('Mechanical Keyboard', 'Keychron K2 Wireless RGB Keyboard', 8499.00, 25),
    ('Gaming Monitor', 'LG UltraGear 27-inch 144Hz IPS Monitor', 22500.00, 2),
    ('Wireless Mouse', 'Logitech MX Master 3S Ergonomic Mouse', 8995.00, 0),
    ('USB-C Hub', 'Anker 7-in-1 USB-C Multiport Adapter', 3499.00, 40);

\c userdb;
CREATE TABLE IF NOT EXISTS users (
    id          BIGSERIAL PRIMARY KEY,
    full_name   VARCHAR(255) NOT NULL,
    email       VARCHAR(255) NOT NULL UNIQUE,
    password    VARCHAR(255) NOT NULL,
    phone       VARCHAR(30),
    address     TEXT,
    role        VARCHAR(30) NOT NULL DEFAULT 'CUSTOMER',
    created_at  TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
);
INSERT INTO users (full_name, email, password, phone, address, role) VALUES
    ('Anirudh Sharma', 'anirudh@example.com', '$2a$10$DOWSD6N7Z7h9r8Q4e9Y5ye0dummyhashforseedingonly000001', '9876543210', 'MG Road, Bengaluru, Karnataka', 'CUSTOMER'),
    ('Priya Nair', 'priya.nair@example.com', '$2a$10$DOWSD6N7Z7h9r8Q4e9Y5ye0dummyhashforseedingonly000002', '9820123456', 'Bandra West, Mumbai, Maharashtra', 'CUSTOMER'),
    ('Rohan Verma', 'rohan.verma@example.com', '$2a$10$DOWSD6N7Z7h9r8Q4e9Y5ye0dummyhashforseedingonly000003', '9711223344', 'Hitech City, Hyderabad, Telangana', 'CUSTOMER'),
    ('Sneha Reddy', 'sneha.reddy@example.com', '$2a$10$DOWSD6N7Z7h9r8Q4e9Y5ye0dummyhashforseedingonly000004', '9900112233', 'T. Nagar, Chennai, Tamil Nadu', 'CUSTOMER'),
    ('Admin User', 'admin@onlineshop.com', '$2a$10$DOWSD6N7Z7h9r8Q4e9Y5ye0dummyhashforseedingonly000005', '9000000001', 'HQ Tower, Pune, Maharashtra', 'ADMIN');

\c orderdb;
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

\c paymentdb;
CREATE TABLE IF NOT EXISTS payments (
    id                    BIGSERIAL PRIMARY KEY,
    order_id              BIGINT NOT NULL,
    amount                DOUBLE PRECISION NOT NULL CHECK (amount > 0),
    payment_method        VARCHAR(50) NOT NULL,
    status                VARCHAR(30) NOT NULL,
    transaction_reference VARCHAR(100) NOT NULL UNIQUE,
    payment_date          TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
);
INSERT INTO payments (order_id, amount, payment_method, status, transaction_reference) VALUES
    (1, 55000.00, 'UPI', 'SUCCESS', 'TXN-SEED1001'),
    (2, 74999.00, 'CARD', 'SUCCESS', 'TXN-SEED1002'),
    (3, 59980.00, 'NET_BANKING', 'SUCCESS', 'TXN-SEED1003'),
    (4, 41900.00, 'COD', 'PENDING', 'TXN-SEED1004'),
    (6, 22500.00, 'CARD', 'FAILED', 'TXN-SEED1005'),
    (7, 6998.00, 'UPI', 'REFUNDED', 'TXN-SEED1006');

