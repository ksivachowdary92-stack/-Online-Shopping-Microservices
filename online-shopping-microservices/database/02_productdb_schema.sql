-- =====================================================================
-- Product Service Schema & Dummy Data (PostgreSQL - productdb)
-- Connect to 'productdb' in pgAdmin before running this script.
-- Covers multiple stock states: In Stock, Low Stock, Out of Stock (0).
-- =====================================================================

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
    ('USB-C Hub', 'Anker 7-in-1 USB-C Multiport Adapter', 3499.00, 40)
ON CONFLICT DO NOTHING;

SELECT * FROM products ORDER BY id;
