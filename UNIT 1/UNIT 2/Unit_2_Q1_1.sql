/*
=========================================================
Name:            Shashank Sahu
Roll Number:     RU-25-11336
Unit Number:     Unit 2
Question Number: Q2.1
Practical Title: ER-to-Relational Mapping (Library System)
Database:        MySQL 8.0
=========================================================
*/

-- ======================================================
-- 1. ER-TO-RELATIONAL MAPPING SUMMARY
-- ======================================================
/*
Strong Entities -> Separate Tables with Primary Key (PK)
  - Author (author_id [PK], author_name, nationality)
  - Book   (book_id [PK], title, isbn, published_year)
  - Member (member_id [PK], member_name, email, join_date)

M:N Relationship -> Junction/Associative Table
  - Book_Author (book_id [PK, FK], author_id [PK, FK])

1:N Relationship (with Attributes) -> Foreign Key Table
  - Loan (loan_id [PK], book_id [FK], member_id [FK], issue_date, due_date, return_date)

Weak Entity -> Composite Primary Key (Owner PK + Partial Key)
  - Book_Copy (book_id [PK, FK], copy_no [PK], rack_location, condition_status)
*/

-- ======================================================
-- 2. DATABASE & TABLE CREATION (DDL)
-- ======================================================
CREATE DATABASE IF NOT EXISTS library_db;
USE library_db;

DROP TABLE IF EXISTS Loan;
DROP TABLE IF EXISTS Book_Copy;
DROP TABLE IF EXISTS Book_Author;
DROP TABLE IF EXISTS Member;
DROP TABLE IF EXISTS Book;
DROP TABLE IF EXISTS Author;

-- Strong Entity: Author
CREATE TABLE Author (
    author_id INT PRIMARY KEY,
    author_name VARCHAR(100) NOT NULL,
    nationality VARCHAR(50)
);

-- Strong Entity: Book
CREATE TABLE Book (
    book_id INT PRIMARY KEY,
    title VARCHAR(150) NOT NULL,
    isbn VARCHAR(20) UNIQUE NOT NULL,
    published_year INT CHECK (published_year >= 1900)
);

-- Strong Entity: Member
CREATE TABLE Member (
    member_id INT PRIMARY KEY,
    member_name VARCHAR(100) NOT NULL,
    email VARCHAR(100) UNIQUE NOT NULL,
    join_date DATE NOT NULL
);

-- M:N Relationship: Book_Author
CREATE TABLE Book_Author (
    book_id INT NOT NULL,
    author_id INT NOT NULL,
    PRIMARY KEY (book_id, author_id),
    FOREIGN KEY (book_id) REFERENCES Book(book_id) ON DELETE CASCADE,
    FOREIGN KEY (author_id) REFERENCES Author(author_id) ON DELETE CASCADE
);

-- Weak Entity: Book_Copy (depends on Book)
CREATE TABLE Book_Copy (
    book_id INT NOT NULL,
    copy_no INT NOT NULL,
    rack_location VARCHAR(20) NOT NULL,
    condition_status VARCHAR(20) DEFAULT 'Good',
    PRIMARY KEY (book_id, copy_no),
    FOREIGN KEY (book_id) REFERENCES Book(book_id) ON DELETE CASCADE
);

-- Relationship with Attributes: Loan
CREATE TABLE Loan (
    loan_id INT PRIMARY KEY,
    book_id INT NOT NULL,
    member_id INT NOT NULL,
    issue_date DATE NOT NULL,
    due_date DATE NOT NULL,
    return_date DATE,
    FOREIGN KEY (book_id) REFERENCES Book(book_id),
    FOREIGN KEY (member_id) REFERENCES Member(member_id),
    CHECK (due_date >= issue_date)
);

-- ======================================================
-- 3. SAMPLE DATA INSERTION (DML)
-- ======================================================
INSERT INTO Author VALUES
(1, 'Ramez Elmasri', 'USA'),
(2, 'Shamkant Navathe', 'India'),
(3, 'Abraham Silberschatz', 'USA');

INSERT INTO Book VALUES
(101, 'Fundamentals of Database Systems', '978-0133970777', 2015),
(102, 'Database System Concepts', '978-0078022159', 2019);

INSERT INTO Member VALUES
(501, 'Shashank Sahu', 'shashank@example.com', '2026-08-01'),
(502, 'Priya Verma', 'priya@example.com', '2026-08-10');

INSERT INTO Book_Author VALUES
(101, 1),
(101, 2),
(102, 3);

INSERT INTO Book_Copy VALUES
(101, 1, 'Rack A-1', 'Good'),
(101, 2, 'Rack A-1', 'Fair'),
(102, 1, 'Rack B-3', 'Good');

INSERT INTO Loan VALUES
(1001, 101, 501, '2026-12-01', '2026-12-15', '2026-12-14'),
(1002, 102, 502, '2026-12-10', '2026-12-24', NULL);

-- ======================================================
-- 4. VERIFICATION QUERIES
-- ======================================================
-- Books with their Authors (M:N Join)
SELECT b.title, a.author_name, a.nationality
FROM Book b
JOIN Book_Author ba ON b.book_id = ba.book_id
JOIN Author a ON ba.author_id = a.author_id;

-- Active/Past Loans with Member and Book details
SELECT l.loan_id, m.member_name, b.title, l.issue_date, l.due_date, l.return_date
FROM Loan l
JOIN Member m ON l.member_id = m.member_id
JOIN Book b ON l.book_id = b.book_id;