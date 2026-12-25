-- =====================================================================
-- Payment Service Schema & Dummy Data (PostgreSQL - paymentdb)
-- Connect to 'paymentdb' in pgAdmin before running this script.
-- Covers ALL payment states: SUCCESS, PENDING, FAILED, REFUNDED
-- Note: Payments are SIMULATED. Never store real card numbers or CVV.
-- =====================================================================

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
    (7, 6998.00, 'UPI', 'REFUNDED', 'TXN-SEED1006')
ON CONFLICT (transaction_reference) DO NOTHING;

SELECT * FROM payments ORDER BY id;
