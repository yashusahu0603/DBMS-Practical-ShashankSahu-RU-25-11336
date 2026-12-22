/*
=========================================================
Name:            Shashank Sahu
Roll Number:     RU-25-11336
Unit Number:     Unit 5
Question Number: Q5.2
Practical Title: Stored Procedures, Triggers & Security (DCL)
Database:        MySQL 8.0
=========================================================
*/

-- ======================================================
-- 1. TABLE SETUP
-- ======================================================
CREATE DATABASE IF NOT EXISTS security_db;
USE security_db;

DROP TABLE IF EXISTS Salary_Audit;
DROP TABLE IF EXISTS Staff;

CREATE TABLE Staff (
    staff_id INT PRIMARY KEY,
    staff_name VARCHAR(100) NOT NULL,
    department VARCHAR(50) NOT NULL,
    salary DECIMAL(10, 2) NOT NULL CHECK (salary > 0)
);

CREATE TABLE Salary_Audit (
    audit_id INT AUTO_INCREMENT PRIMARY KEY,
    staff_id INT NOT NULL,
    old_salary DECIMAL(10, 2),
    new_salary DECIMAL(10, 2),
    changed_at DATETIME DEFAULT CURRENT_TIMESTAMP
);

INSERT INTO Staff VALUES
(1, 'Shashank Sahu', 'Engineering', 65000.00),
(2, 'Priya Sharma',  'HR',          50000.00),
(3, 'Rahul Patel',   'Sales',       45000.00);

-- ======================================================
-- 2. TRIGGER (Auto-log every salary update)
-- ======================================================
DELIMITER $$

CREATE TRIGGER trg_salary_audit
AFTER UPDATE ON Staff
FOR EACH ROW
BEGIN
    IF OLD.salary <> NEW.salary THEN
        INSERT INTO Salary_Audit (staff_id, old_salary, new_salary)
        VALUES (OLD.staff_id, OLD.salary, NEW.salary);
    END IF;
END$$

-- ======================================================
-- 3. STORED PROCEDURE (Give percentage raise by ID)
-- ======================================================
CREATE PROCEDURE Give_Raise(
    IN p_staff_id INT,
    IN p_percent DECIMAL(5, 2)
)
BEGIN
    UPDATE Staff
    SET salary = salary + (salary * p_percent / 100)
    WHERE staff_id = p_staff_id;
END$$

DELIMITER ;

-- ======================================================
-- 4. TEST PROCEDURE & TRIGGER
-- ======================================================
CALL Give_Raise(1, 10.00); -- 10% raise for Shashank Sahu

SELECT * FROM Staff;
SELECT * FROM Salary_Audit;

-- ======================================================
-- 5. SECURITY & ACCESS CONTROL (DCL: GRANT / REVOKE)
-- ======================================================
-- Note: Run DCL commands with root/admin privileges in MySQL.
/*
CREATE USER IF NOT EXISTS 'report_viewer'@'localhost' IDENTIFIED BY 'StrongPass@123';
GRANT SELECT ON security_db.Staff TO 'report_viewer'@'localhost';
SHOW GRANTS FOR 'report_viewer'@'localhost';
REVOKE SELECT ON security_db.Staff FROM 'report_viewer'@'localhost';
*/