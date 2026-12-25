-- =====================================================================
-- User Service Schema & Dummy Data (PostgreSQL - userdb)
-- Connect to 'userdb' in pgAdmin before running this script.
-- Covers roles: CUSTOMER and ADMIN.
-- Note: Dummy accounts use placeholder BCrypt-formatted hashes.
-- For login testing with real password hashing, register via POST /api/users.
-- =====================================================================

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
    ('Anirudh', 'anirudh@example.com', '$2a$10$DOWSD6N7Z7h9r8Q4e9Y5ye0dummyhashforseedingonly000001', '9876543210', 'MG Road, Bengaluru, Karnataka', 'CUSTOMER'),
    ('Priya Nair', 'priya.nair@example.com', '$2a$10$DOWSD6N7Z7h9r8Q4e9Y5ye0dummyhashforseedingonly000002', '9820123456', 'Bandra West, Mumbai, Maharashtra', 'CUSTOMER'),
    ('Rohan Verma', 'rohan.verma@example.com', '$2a$10$DOWSD6N7Z7h9r8Q4e9Y5ye0dummyhashforseedingonly000003', '9711223344', 'Hitech City, Hyderabad, Telangana', 'CUSTOMER'),
    ('Sneha Reddy', 'sneha.reddy@example.com', '$2a$10$DOWSD6N7Z7h9r8Q4e9Y5ye0dummyhashforseedingonly000004', '9900112233', 'T. Nagar, Chennai, Tamil Nadu', 'CUSTOMER'),
    ('Admin User', 'admin@onlineshop.com', '$2a$10$DOWSD6N7Z7h9r8Q4e9Y5ye0dummyhashforseedingonly000005', '9000000001', 'HQ Tower, Pune, Maharashtra', 'ADMIN')
ON CONFLICT (email) DO NOTHING;

SELECT id, full_name, email, phone, address, role, created_at FROM users ORDER BY id;
