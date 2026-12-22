/*
=========================================================
Name:            Shashank Sahu
Roll Number:     RU-25-11336
Unit Number:     Unit 4
Question Number: Q4.1
Practical Title: Transactions (COMMIT, ROLLBACK, SAVEPOINT) & ACID
Database:        MySQL 8.0
=========================================================
*/

-- ======================================================
-- 1. DATABASE & TABLE CREATION
-- ======================================================
CREATE DATABASE IF NOT EXISTS bank_db;
USE bank_db;

DROP TABLE IF EXISTS Transaction_Log;
DROP TABLE IF EXISTS Accounts;

CREATE TABLE Accounts (
    account_id INT PRIMARY KEY,
    holder_name VARCHAR(100) NOT NULL,
    balance DECIMAL(12, 2) NOT NULL CHECK (balance >= 0)
);

CREATE TABLE Transaction_Log (
    log_id INT AUTO_INCREMENT PRIMARY KEY,
    from_acc INT,
    to_acc INT,
    amount DECIMAL(12, 2),
    status VARCHAR(30),
    tx_time DATETIME DEFAULT CURRENT_TIMESTAMP
);

INSERT INTO Accounts VALUES
(101, 'Shashank Sahu', 10000.00),
(102, 'Priya Sharma',   5000.00),
(103, 'Rahul Patel',    3000.00);

-- ======================================================
-- 2. TRANSACTION 1: SUCCESSFUL TRANSFER (COMMIT)
-- ======================================================
START TRANSACTION;

UPDATE Accounts SET balance = balance - 2000.00 WHERE account_id = 101;
UPDATE Accounts SET balance = balance + 2000.00 WHERE account_id = 102;
INSERT INTO Transaction_Log (from_acc, to_acc, amount, status)
VALUES (101, 102, 2000.00, 'COMMITTED');

COMMIT;

-- Check balances after COMMIT
SELECT * FROM Accounts;

-- ======================================================
-- 3. TRANSACTION 2: CANCELLED TRANSFER (ROLLBACK)
-- ======================================================
START TRANSACTION;

UPDATE Accounts SET balance = balance - 5000.00 WHERE account_id = 101;
UPDATE Accounts SET balance = balance + 5000.00 WHERE account_id = 103;

-- Something went wrong, so undo all changes in this transaction
ROLLBACK;

-- Check balances (Account 101 and 103 remain unchanged)
SELECT * FROM Accounts;

-- ======================================================
-- 4. TRANSACTION 3: PARTIAL UNDO (SAVEPOINT)
-- ======================================================
START TRANSACTION;

UPDATE Accounts SET balance = balance - 1000.00 WHERE account_id = 102;
UPDATE Accounts SET balance = balance + 1000.00 WHERE account_id = 103;
SAVEPOINT sp1;

-- Erroneous extra deduction
UPDATE Accounts SET balance = balance - 500.00 WHERE account_id = 102;

-- Roll back only to savepoint sp1 (keeps the first 1000 transfer)
ROLLBACK TO SAVEPOINT sp1;

INSERT INTO Transaction_Log (from_acc, to_acc, amount, status)
VALUES (102, 103, 1000.00, 'COMMITTED_WITH_SAVEPOINT');

COMMIT;

-- ======================================================
-- 5. FINAL VERIFICATION
-- ======================================================
SELECT * FROM Accounts;
SELECT * FROM Transaction_Log;

/*
ACID Properties Demonstrated:
- Atomicity:    Either both debit and credit succeed (COMMIT) or neither (ROLLBACK).
- Consistency:  CHECK (balance >= 0) ensures valid account balances always.
- Isolation:    Changes stay hidden from other sessions until COMMIT.
- Durability:   Once committed, updated balances survive system crashes.
*/