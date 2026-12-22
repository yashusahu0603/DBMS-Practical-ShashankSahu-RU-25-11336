/*
=========================================================
Name:            Shashank Sahu
Roll Number:     RU-25-11336
Unit Number:     Unit 4
Question Number: Q4.2
Practical Title: Concurrency Control, Locking & Isolation Levels
Database:        MySQL 8.0
=========================================================
*/

-- ======================================================
-- 1. TABLE SETUP
-- ======================================================
CREATE DATABASE IF NOT EXISTS concurrency_db;
USE concurrency_db;

DROP TABLE IF EXISTS Seat_Booking;

CREATE TABLE Seat_Booking (
    seat_id INT PRIMARY KEY,
    movie_name VARCHAR(100) NOT NULL,
    status VARCHAR(20) NOT NULL DEFAULT 'Available',
    booked_by VARCHAR(100) DEFAULT NULL
);

INSERT INTO Seat_Booking VALUES
(1, 'Inception', 'Available', NULL),
(2, 'Inception', 'Available', NULL),
(3, 'Interstellar', 'Booked', 'Priya Sharma');

-- ======================================================
-- 2. TRANSACTION ISOLATION LEVEL
-- ======================================================
-- Set isolation level to prevent Dirty Reads & Non-Repeatable Reads
SET SESSION TRANSACTION ISOLATION LEVEL REPEATABLE READ;
SELECT @@transaction_isolation AS current_isolation_level;

-- ======================================================
-- 3. PESSIMISTIC LOCKING (SELECT ... FOR UPDATE)
-- ======================================================
-- Prevents two users from booking the same seat at the exact same time.
START TRANSACTION;

-- Acquire exclusive row-level lock on seat 1
SELECT * FROM Seat_Booking
WHERE seat_id = 1
FOR UPDATE;

-- Safely update seat status while locked
UPDATE Seat_Booking
SET status = 'Booked', booked_by = 'Shashank Sahu'
WHERE seat_id = 1 AND status = 'Available';

COMMIT;

-- ======================================================
-- 4. TABLE-LEVEL LOCKING (READ / WRITE)
-- ======================================================
-- Explicit WRITE lock blocks other sessions from reading/writing
LOCK TABLES Seat_Booking WRITE;

UPDATE Seat_Booking
SET status = 'Booked', booked_by = 'Rahul Patel'
WHERE seat_id = 2;

UNLOCK TABLES;

-- ======================================================
-- 5. FINAL VERIFICATION
-- ======================================================
SELECT * FROM Seat_Booking;

/*
Concurrency & Deadlock Notes:
- Dirty Read: Reading uncommitted data from another transaction.
- Non-Repeatable Read: Reading different values for the same row within one transaction.
- Phantom Read: Seeing new rows appear in a repeated range query.
- Deadlock: Two transactions wait on each other's locks (e.g., T1 locks Seat 1 -> wants Seat 2;
  T2 locks Seat 2 -> wants Seat 1). MySQL InnoDB detects deadlocks automatically and rolls
  back one transaction to break the cycle.
*/