/*
=========================================================
Name:            Shashank Sahu
Roll Number:     RU-25-11336
Unit Number:     Unit 2
Question Number: Q2.2
Practical Title: Database Normalization (1NF, 2NF, 3NF)
Database:        MySQL 8.0
=========================================================
*/

-- ======================================================
-- 1. UNNORMALIZED TABLE (UNF) - Contains Redundancy & Anomalies
-- ======================================================
CREATE DATABASE IF NOT EXISTS norm_db;
USE norm_db;

DROP TABLE IF EXISTS Student_Enrollment_3NF;
DROP TABLE IF EXISTS Course_3NF;
DROP TABLE IF EXISTS Instructor_3NF;
DROP TABLE IF EXISTS Student_3NF;
DROP TABLE IF EXISTS Unnormalized_Records;

CREATE TABLE Unnormalized_Records (
    student_id INT,
    student_name VARCHAR(100),
    course_id VARCHAR(10),
    course_title VARCHAR(100),
    instructor_id INT,
    instructor_name VARCHAR(100),
    dept_name VARCHAR(50),
    grade VARCHAR(5)
);

INSERT INTO Unnormalized_Records VALUES
(101, 'Shashank Sahu', 'CS101', 'DBMS', 1, 'Dr. Mehta', 'CSE', 'A'),
(101, 'Shashank Sahu', 'CS102', 'OS',   2, 'Dr. Verma', 'CSE', 'A+'),
(102, 'Priya Sharma',  'CS101', 'DBMS', 1, 'Dr. Mehta', 'CSE', 'B+'),
(103, 'Rahul Patel',   'EC101', 'DLD',  3, 'Dr. Nair',  'ECE', 'A');

/*
Problems in Unnormalized Table:
- Insertion Anomaly: Cannot add a new course or instructor without a student.
- Update Anomaly: Changing Dr. Mehta's department requires updating multiple rows.
- Deletion Anomaly: Deleting Rahul Patel loses the EC101 course and Dr. Nair's record.
*/

-- ======================================================
-- 2. NORMALIZED TABLES (Up to 3NF)
-- ======================================================
-- Eliminates repeating groups (1NF), partial dependencies (2NF),
-- and transitive dependencies (3NF).

CREATE TABLE Student_3NF (
    student_id INT PRIMARY KEY,
    student_name VARCHAR(100) NOT NULL
);

CREATE TABLE Instructor_3NF (
    instructor_id INT PRIMARY KEY,
    instructor_name VARCHAR(100) NOT NULL,
    dept_name VARCHAR(50) NOT NULL
);

CREATE TABLE Course_3NF (
    course_id VARCHAR(10) PRIMARY KEY,
    course_title VARCHAR(100) NOT NULL,
    instructor_id INT NOT NULL,
    FOREIGN KEY (instructor_id) REFERENCES Instructor_3NF(instructor_id)
);

CREATE TABLE Student_Enrollment_3NF (
    student_id INT NOT NULL,
    course_id VARCHAR(10) NOT NULL,
    grade VARCHAR(5),
    PRIMARY KEY (student_id, course_id),
    FOREIGN KEY (student_id) REFERENCES Student_3NF(student_id),
    FOREIGN KEY (course_id) REFERENCES Course_3NF(course_id)
);

-- ======================================================
-- 3. INSERT DATA INTO 3NF TABLES
-- ======================================================
INSERT INTO Student_3NF VALUES
(101, 'Shashank Sahu'),
(102, 'Priya Sharma'),
(103, 'Rahul Patel');

INSERT INTO Instructor_3NF VALUES
(1, 'Dr. Mehta', 'CSE'),
(2, 'Dr. Verma', 'CSE'),
(3, 'Dr. Nair',  'ECE');

INSERT INTO Course_3NF VALUES
('CS101', 'DBMS', 1),
('CS102', 'OS',   2),
('EC101', 'DLD',  3);

INSERT INTO Student_Enrollment_3NF VALUES
(101, 'CS101', 'A'),
(101, 'CS102', 'A+'),
(102, 'CS101', 'B+'),
(103, 'EC101', 'A');

-- ======================================================
-- 4. VERIFICATION QUERY (Lossless Join)
-- ======================================================
SELECT s.student_id, s.student_name, c.course_id, c.course_title,
       i.instructor_name, i.dept_name, e.grade
FROM Student_Enrollment_3NF e
JOIN Student_3NF s ON e.student_id = s.student_id
JOIN Course_3NF c ON e.course_id = c.course_id
JOIN Instructor_3NF i ON c.instructor_id = i.instructor_id
ORDER BY s.student_id, c.course_id;