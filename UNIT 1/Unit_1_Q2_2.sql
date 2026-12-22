/*
=========================================================
Name:            Shashank Sahu
Roll Number:     RU-25-11336
Unit Number:     Unit 1
Question Number: Q1.2
Practical Title: Relational Database Design for a Clinic
Database:        MySQL 8.0
=========================================================
*/

-- ======================================================
-- 1. DATA DICTIONARY (Entities, Attributes & Data Types)
-- ======================================================
/*
Table: Patient
  - patient_id    INT (PK)         : Unique identifier for each patient
  - full_name     VARCHAR(100)     : Patient's full name (NOT NULL)
  - dob           DATE             : Date of birth
  - phone         VARCHAR(15)      : Contact number (UNIQUE)
  - blood_group   VARCHAR(5)       : e.g., A+, O-, B+

Table: Doctor
  - doctor_id     INT (PK)         : Unique identifier for each doctor
  - doctor_name   VARCHAR(100)     : Doctor's full name (NOT NULL)
  - specialization VARCHAR(60)     : e.g., Cardiology, Pediatrics
  - phone         VARCHAR(15)      : Contact number

Table: Appointment
  - appointment_id INT (PK)        : Unique appointment ID
  - patient_id     INT (FK)        : References Patient(patient_id)
  - doctor_id      INT (FK)        : References Doctor(doctor_id)
  - appt_date      DATETIME        : Date and time of appointment
  - status         VARCHAR(20)     : Scheduled / Completed / Cancelled

Table: Prescription
  - prescription_id INT (PK)       : Unique prescription ID
  - appointment_id  INT (FK)       : References Appointment(appointment_id)
  - diagnosis       VARCHAR(255)   : Medical diagnosis notes
  - medicines       TEXT           : Prescribed medicines and dosage

Table: Billing
  - bill_id         INT (PK)       : Unique bill ID
  - appointment_id  INT (FK)       : References Appointment(appointment_id)
  - amount          DECIMAL(10,2)  : Total consultation/treatment fee
  - payment_status  VARCHAR(20)    : Paid / Pending
*/

-- ======================================================
-- 2. DATABASE SCHEMA (Structure Definition)
-- ======================================================
CREATE DATABASE IF NOT EXISTS clinic_db;
USE clinic_db;

DROP TABLE IF EXISTS Billing;
DROP TABLE IF EXISTS Prescription;
DROP TABLE IF EXISTS Appointment;
DROP TABLE IF EXISTS Doctor;
DROP TABLE IF EXISTS Patient;

CREATE TABLE Patient (
    patient_id INT PRIMARY KEY,
    full_name VARCHAR(100) NOT NULL,
    dob DATE,
    phone VARCHAR(15) UNIQUE,
    blood_group VARCHAR(5)
);

CREATE TABLE Doctor (
    doctor_id INT PRIMARY KEY,
    doctor_name VARCHAR(100) NOT NULL,
    specialization VARCHAR(60) NOT NULL,
    phone VARCHAR(15)
);

CREATE TABLE Appointment (
    appointment_id INT PRIMARY KEY,
    patient_id INT NOT NULL,
    doctor_id INT NOT NULL,
    appt_date DATETIME NOT NULL,
    status VARCHAR(20) DEFAULT 'Scheduled',
    FOREIGN KEY (patient_id) REFERENCES Patient(patient_id),
    FOREIGN KEY (doctor_id) REFERENCES Doctor(doctor_id)
);

CREATE TABLE Prescription (
    prescription_id INT PRIMARY KEY,
    appointment_id INT NOT NULL,
    diagnosis VARCHAR(255) NOT NULL,
    medicines TEXT,
    FOREIGN KEY (appointment_id) REFERENCES Appointment(appointment_id)
);

CREATE TABLE Billing (
    bill_id INT PRIMARY KEY,
    appointment_id INT NOT NULL,
    amount DECIMAL(10, 2) NOT NULL CHECK (amount >= 0),
    payment_status VARCHAR(20) DEFAULT 'Pending',
    FOREIGN KEY (appointment_id) REFERENCES Appointment(appointment_id)
);

-- ======================================================
-- 3. DATABASE INSTANCE (Actual Snapshot / Sample Records)
-- ======================================================
INSERT INTO Patient VALUES
(1, 'Rahul Sharma', '1998-05-14', '9876543210', 'O+'),
(2, 'Sneha Patel', '2001-11-22', '9876501234', 'A+');

INSERT INTO Doctor VALUES
(101, 'Dr. Ananya Rao', 'General Medicine', '9123456780'),
(102, 'Dr. Vivek Joshi', 'Orthopedics', '9123456789');

INSERT INTO Appointment VALUES
(1001, 1, 101, '2026-12-22 10:30:00', 'Completed'),
(1002, 2, 102, '2026-12-22 11:15:00', 'Scheduled');

INSERT INTO Prescription VALUES
(501, 1001, 'Viral Fever', 'Paracetamol 500mg - 3 days');

INSERT INTO Billing VALUES
(901, 1001, 500.00, 'Paid'),
(902, 1002, 800.00, 'Pending');

-- View Schema vs Instance
DESCRIBE Patient;
SELECT * FROM Patient;

-- Combined Clinic Report
SELECT a.appointment_id, p.full_name AS patient, d.doctor_name AS doctor,
       a.status, b.amount, b.payment_status
FROM Appointment a
JOIN Patient p ON a.patient_id = p.patient_id
JOIN Doctor d ON a.doctor_id = d.doctor_id
JOIN Billing b ON a.appointment_id = b.appointment_id;

-- ======================================================
-- 4. SCHEMA vs INSTANCE & WHY DBMS > INDEPENDENT FILES
-- ======================================================
/*
Schema vs Instance:
- Database Schema: The overall logical structure/blueprint of the database
  (tables, columns, data types, constraints). It rarely changes.
- Database Instance: The actual collection of data stored in the database at
  a specific moment in time. It changes frequently with INSERT/UPDATE/DELETE.

Why DBMS is preferable to Independent Files:
1. Controlling Redundancy: Patient details are stored once in `Patient` and
   referenced via `patient_id` instead of repeating them in every file.
2. Data Consistency: Updating a patient's phone number once updates it for
   all appointments, prescriptions, and bills automatically.
3. Concurrent Access: Multiple receptionists and doctors can view/book
   appointments at the same time using locking and transaction isolation.
4. Backup & Recovery: DBMS provides ACID transactions, logs, and automated
   recovery so no billing or medical record is lost during a crash.
*/