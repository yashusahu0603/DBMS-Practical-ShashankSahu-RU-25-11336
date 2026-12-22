/*
=========================================================
Name:            Shashank Sahu
Roll Number:     RU-25-11336
Unit Number:     Unit 1
Question Number: Q1.1
Practical Title: University Database Blueprint
Database:        MySQL 8.0
=========================================================
*/

-- ======================================================
-- 1. DATABASE USERS, RESPONSIBILITIES & REQUIRED DATA
-- ======================================================
/*
1. Database Administrator (DBA):
   - Responsibilities: Database design, user access control, backup/recovery,
     performance tuning, and security management.
   - Required Data: Complete metadata, system logs, user privileges, all schemas.

2. Faculty:
   - Responsibilities: View assigned courses, enter/update student marks & attendance.
   - Required Data: Course details, enrolled student list, grades/attendance records.

3. Student:
   - Responsibilities: Register for courses, view personal profile, grades & timetable.
   - Required Data: Own personal details, enrolled courses, own grades/results.

4. Examination Cell:
   - Responsibilities: Schedule exams, verify eligibility, publish final results.
   - Required Data: Student enrollment data, course credits, marks, GPA/SGPA records.
*/

-- ======================================================
-- 2. THREE-SCHEMA ARCHITECTURE (ANSI-SPARC MODEL)
-- ======================================================
/*
   +---------------------------------------------------------------+
   |                     EXTERNAL LEVEL (Views)                    |
   |  [Student View]    [Faculty View]    [Exam Cell View]         |
   +-----------------------------|---------------------------------+
                                 |  (Logical Data Independence)
   +-----------------------------v---------------------------------+
   |                    CONCEPTUAL LEVEL (Schema)                  |
   |  Tables: Department, Student, Course, Enrollment              |
   |  Relationships, Primary/Foreign Keys, Integrity Constraints   |
   +-----------------------------|---------------------------------+
                                 |  (Physical Data Independence)
   +-----------------------------v---------------------------------+
   |                     INTERNAL LEVEL (Storage)                  |
   |  Physical files on disk, B-Tree indexes, InnoDB storage       |
   +---------------------------------------------------------------+
*/

-- ======================================================
-- 3. LOGICAL SCHEMA IMPLEMENTATION (MySQL 8.0)
-- ======================================================
CREATE DATABASE IF NOT EXISTS university_db;
USE university_db;

DROP TABLE IF EXISTS Enrollment;
DROP TABLE IF EXISTS Course;
DROP TABLE IF EXISTS Student;
DROP TABLE IF EXISTS Department;

CREATE TABLE Department (
    dept_id INT PRIMARY KEY,
    dept_name VARCHAR(100) NOT NULL UNIQUE,
    building VARCHAR(50)
);

CREATE TABLE Student (
    student_id INT PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    email VARCHAR(100) UNIQUE,
    admission_year INT,
    dept_id INT,
    FOREIGN KEY (dept_id) REFERENCES Department(dept_id)
);

CREATE TABLE Course (
    course_id VARCHAR(10) PRIMARY KEY,
    title VARCHAR(100) NOT NULL,
    credits INT CHECK (credits BETWEEN 1 AND 6),
    dept_id INT,
    FOREIGN KEY (dept_id) REFERENCES Department(dept_id)
);

CREATE TABLE Enrollment (
    enrollment_id INT PRIMARY KEY AUTO_INCREMENT,
    student_id INT,
    course_id VARCHAR(10),
    semester VARCHAR(20),
    grade CHAR(2),
    FOREIGN KEY (student_id) REFERENCES Student(student_id),
    FOREIGN KEY (course_id) REFERENCES Course(course_id)
);

-- Sample Data
INSERT INTO Department VALUES
(1, 'Computer Science', 'Block A'),
(2, 'Electronics', 'Block B');

INSERT INTO Student VALUES
(101, 'Shashank Sahu', 'shashank@univ.edu', 2025, 1),
(102, 'Aarav Verma', 'aarav@univ.edu', 2025, 1),
(103, 'Priya Nair', 'priya@univ.edu', 2024, 2);

INSERT INTO Course VALUES
('CS101', 'Database Management Systems', 4, 1),
('CS102', 'Data Structures', 4, 1),
('EC101', 'Digital Electronics', 3, 2);

INSERT INTO Enrollment (student_id, course_id, semester, grade) VALUES
(101, 'CS101', 'Sem 3', 'A'),
(101, 'CS102', 'Sem 3', 'A+'),
(102, 'CS101', 'Sem 3', 'B+'),
(103, 'EC101', 'Sem 3', 'A');

-- ======================================================
-- 4. EXTERNAL LEVEL VIEWS (Demonstrating User Views)
-- ======================================================
CREATE OR REPLACE VIEW student_portal_view AS
SELECT s.student_id, s.name, c.course_id, c.title, e.semester, e.grade
FROM Student s
JOIN Enrollment e ON s.student_id = e.student_id
JOIN Course c ON e.course_id = c.course_id;

SELECT * FROM student_portal_view;

-- ======================================================
-- 5. DATA INDEPENDENCE EXAMPLES
-- ======================================================
/*
a) Logical Data Independence:
   - Ability to change the conceptual schema without modifying external views
     or application programs.
   - Example: Adding a new column `phone_number` to the `Student` table
     does not break `student_portal_view` or existing student result queries.
*/
ALTER TABLE Student ADD COLUMN phone_number VARCHAR(15);
SELECT * FROM student_portal_view;

/*
b) Physical Data Independence:
   - Ability to change physical storage structures (indexes, storage engine,
     disk location) without changing the conceptual schema or SQL queries.
   - Example: Adding an index on `Student(dept_id)` speeds up lookups, while
     all existing table definitions and SELECT queries remain unchanged.
*/
CREATE INDEX idx_student_dept ON Student(dept_id);
SELECT * FROM Student WHERE dept_id = 1;