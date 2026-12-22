/*
=========================================================
Name:            Shashank Sahu
Roll Number:     RU-25-11336
Unit Number:     Unit 3
Question Number: Q3.1
Practical Title: DDL, DML, Aggregate Functions & GROUP BY
Database:        MySQL 8.0
=========================================================
*/

-- ======================================================
-- 1. DDL (CREATE, ALTER)
-- ======================================================
CREATE DATABASE IF NOT EXISTS company_db;
USE company_db;

DROP TABLE IF EXISTS Employee;
DROP TABLE IF EXISTS Department;

CREATE TABLE Department (
    dept_id INT PRIMARY KEY,
    dept_name VARCHAR(50) NOT NULL UNIQUE,
    location VARCHAR(50)
);

CREATE TABLE Employee (
    emp_id INT PRIMARY KEY,
    emp_name VARCHAR(100) NOT NULL,
    dept_id INT NOT NULL,
    designation VARCHAR(50),
    salary DECIMAL(10, 2) CHECK (salary > 0),
    hire_date DATE,
    FOREIGN KEY (dept_id) REFERENCES Department(dept_id)
);

-- Add a new column using ALTER
ALTER TABLE Employee ADD COLUMN email VARCHAR(100);

-- ======================================================
-- 2. DML (INSERT, UPDATE, DELETE)
-- ======================================================
INSERT INTO Department VALUES
(10, 'Engineering', 'Raipur'),
(20, 'HR',          'Pune'),
(30, 'Sales',       'Mumbai');

INSERT INTO Employee VALUES
(1, 'Shashank Sahu', 10, 'Software Engineer', 65000.00, '2025-01-15', 'shashank@company.com'),
(2, 'Priya Sharma',  10, 'Senior Developer',  85000.00, '2023-06-10', 'priya@company.com'),
(3, 'Rahul Patel',   20, 'HR Executive',      45000.00, '2024-03-20', 'rahul@company.com'),
(4, 'Sneha Verma',   30, 'Sales Manager',     72000.00, '2022-11-05', 'sneha@company.com'),
(5, 'Amit Joshi',    30, 'Sales Executive',   40000.00, '2025-08-01', 'amit@company.com'),
(6, 'Neha Gupta',    10, 'QA Engineer',       52000.00, '2024-09-12', 'neha@company.com');

-- UPDATE example: 10% hike for Software Engineer
UPDATE Employee
SET salary = salary * 1.10
WHERE emp_id = 1;

-- DELETE example (add and remove a temp record)
INSERT INTO Employee VALUES
(7, 'Temp User', 20, 'Intern', 15000.00, '2026-01-01', 'temp@company.com');
DELETE FROM Employee WHERE emp_id = 7;

-- ======================================================
-- 3. DQL, AGGREGATE FUNCTIONS, GROUP BY, HAVING, ORDER BY
-- ======================================================
-- Department-wise employee count, average, min, max, and total salary
SELECT d.dept_name,
       COUNT(e.emp_id) AS total_employees,
       ROUND(AVG(e.salary), 2) AS avg_salary,
       MIN(e.salary) AS min_salary,
       MAX(e.salary) AS max_salary,
       SUM(e.salary) AS total_salary
FROM Department d
JOIN Employee e ON d.dept_id = e.dept_id
GROUP BY d.dept_name
HAVING AVG(e.salary) > 50000
ORDER BY avg_salary DESC;