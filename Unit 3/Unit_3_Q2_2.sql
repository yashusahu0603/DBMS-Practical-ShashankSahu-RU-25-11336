/*
=========================================================
Name:            Shashank Sahu
Roll Number:     RU-25-11336
Unit Number:     Unit 3
Question Number: Q3.2
Practical Title: Joins, Subqueries & Views
Database:        MySQL 8.0
=========================================================
*/

-- ======================================================
-- 1. TABLE CREATION & SAMPLE DATA
-- ======================================================
CREATE DATABASE IF NOT EXISTS company_db;
USE company_db;

DROP VIEW IF EXISTS High_Salary_Employees;
DROP TABLE IF EXISTS Project_Assignment;
DROP TABLE IF EXISTS Project;
DROP TABLE IF EXISTS Employee;
DROP TABLE IF EXISTS Department;

CREATE TABLE Department (
    dept_id INT PRIMARY KEY,
    dept_name VARCHAR(50) NOT NULL UNIQUE
);

CREATE TABLE Employee (
    emp_id INT PRIMARY KEY,
    emp_name VARCHAR(100) NOT NULL,
    dept_id INT,
    salary DECIMAL(10, 2) CHECK (salary > 0),
    FOREIGN KEY (dept_id) REFERENCES Department(dept_id)
);

CREATE TABLE Project (
    project_id INT PRIMARY KEY,
    project_name VARCHAR(100) NOT NULL,
    budget DECIMAL(12, 2)
);

CREATE TABLE Project_Assignment (
    emp_id INT,
    project_id INT,
    role VARCHAR(50),
    PRIMARY KEY (emp_id, project_id),
    FOREIGN KEY (emp_id) REFERENCES Employee(emp_id),
    FOREIGN KEY (project_id) REFERENCES Project(project_id)
);

INSERT INTO Department VALUES
(10, 'Engineering'),
(20, 'HR'),
(30, 'Sales');

INSERT INTO Employee VALUES
(1, 'Shashank Sahu', 10, 71500.00),
(2, 'Priya Sharma',  10, 85000.00),
(3, 'Rahul Patel',   20, 45000.00),
(4, 'Sneha Verma',   30, 72000.00),
(5, 'Amit Joshi',    30, 40000.00);

INSERT INTO Project VALUES
(101, 'DBMS Portal',       500000.00),
(102, 'HR Automation',     250000.00),
(103, 'Sales Dashboard',   300000.00);

INSERT INTO Project_Assignment VALUES
(1, 101, 'Backend Developer'),
(2, 101, 'Tech Lead'),
(4, 103, 'Project Manager');

-- ======================================================
-- 2. JOINS (INNER JOIN & LEFT JOIN)
-- ======================================================
-- INNER JOIN: Employees who are assigned to projects
SELECT e.emp_name, p.project_name, pa.role
FROM Employee e
INNER JOIN Project_Assignment pa ON e.emp_id = pa.emp_id
INNER JOIN Project p ON pa.project_id = p.project_id;

-- LEFT JOIN: All employees (including those without any project)
SELECT e.emp_name, d.dept_name, p.project_name
FROM Employee e
LEFT JOIN Department d ON e.dept_id = d.dept_id
LEFT JOIN Project_Assignment pa ON e.emp_id = pa.emp_id
LEFT JOIN Project p ON pa.project_id = p.project_id;

-- ======================================================
-- 3. SUBQUERY (Employees earning above average salary)
-- ======================================================
SELECT emp_name, salary
FROM Employee
WHERE salary > (SELECT AVG(salary) FROM Employee)
ORDER BY salary DESC;

-- ======================================================
-- 4. VIEW CREATION & QUERY
-- ======================================================
CREATE VIEW High_Salary_Employees AS
SELECT e.emp_id, e.emp_name, d.dept_name, e.salary
FROM Employee e
JOIN Department d ON e.dept_id = d.dept_id
WHERE e.salary >= 70000;

SELECT * FROM High_Salary_Employees;