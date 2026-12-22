/*
=========================================================
Name:            Shashank Sahu
Roll Number:     RU-25-11336
Unit Number:     Unit 5
Question Number: Q5.1
Practical Title: Indexing & Query Optimization (EXPLAIN)
Database:        MySQL 8.0
=========================================================
*/

-- ======================================================
-- 1. TABLE SETUP
-- ======================================================
CREATE DATABASE IF NOT EXISTS perf_db;
USE perf_db;

DROP TABLE IF EXISTS Orders;

CREATE TABLE Orders (
    order_id INT PRIMARY KEY,
    customer_name VARCHAR(100) NOT NULL,
    city VARCHAR(50) NOT NULL,
    order_date DATE NOT NULL,
    amount DECIMAL(10, 2) NOT NULL
);

INSERT INTO Orders VALUES
(1, 'Shashank Sahu', 'Raipur', '2026-11-01', 1500.00),
(2, 'Priya Sharma',  'Pune',   '2026-11-05', 3200.00),
(3, 'Rahul Patel',   'Raipur', '2026-11-10', 2100.00),
(4, 'Sneha Verma',   'Mumbai', '2026-11-12', 4500.00),
(5, 'Amit Joshi',    'Pune',   '2026-11-18', 1800.00),
(6, 'Neha Gupta',    'Raipur', '2026-11-22', 2750.00),
(7, 'Vikas Nair',    'Delhi',  '2026-11-25', 5200.00),
(8, 'Ananya Rao',    'Mumbai', '2026-11-28', 3900.00);

-- ======================================================
-- 2. BEFORE INDEX: Full Table Scan
-- ======================================================
EXPLAIN SELECT * FROM Orders WHERE city = 'Raipur';

-- ======================================================
-- 3. CREATE INDEX (Single & Composite)
-- ======================================================
CREATE INDEX idx_orders_city ON Orders(city);
CREATE INDEX idx_orders_city_date ON Orders(city, order_date);

-- View all indexes on Orders table
SHOW INDEX FROM Orders;

-- ======================================================
-- 4. AFTER INDEX: Uses Index Lookup
-- ======================================================
EXPLAIN SELECT * FROM Orders WHERE city = 'Raipur';
SELECT * FROM Orders WHERE city = 'Raipur' ORDER BY order_date;

/*
Indexing & Optimization Notes:
- Without an index, MySQL performs a full table scan (`type = ALL`).
- With a B-Tree index on `city`, MySQL jumps directly to matching rows (`type = ref`).
- Composite indexes `(city, order_date)` follow the leftmost prefix rule and speed up
  filtering + sorting together.
*/