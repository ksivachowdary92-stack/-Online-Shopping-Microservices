-- =====================================================================
-- Online Shopping Microservices - PostgreSQL Database Creation Script
-- Run this in pgAdmin Query Tool (connected to the default 'postgres' DB)
-- Note: In PostgreSQL, run each CREATE DATABASE statement individually
-- if pgAdmin runs in a transaction block.
-- =====================================================================

CREATE DATABASE productdb;
CREATE DATABASE userdb;
CREATE DATABASE orderdb;
CREATE DATABASE paymentdb;

-- Verify databases exist (psql meta-command: \l)
SELECT datname FROM pg_database
WHERE datname IN ('productdb', 'userdb', 'orderdb', 'paymentdb');

