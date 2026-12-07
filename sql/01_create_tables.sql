-- =====================================================================
-- Library Management System - 01_create_tables.sql (PostgreSQL)
-- DCOMP114 Database Systems - back-end for the OOP1 PyQt6 application
-- Run on a NEW, EMPTY database (library_final). Run the scripts in this order:
-- 01_create_tables.sql -> 02_sample_data.sql -> 03_views_indexes.sql
--     -> 04_functions_procedures_triggers.sql
-- Table and column names are exactly the ones the Python app uses.
-- =====================================================================

-- members: students and staff who can borrow books
CREATE TABLE members(
  id SERIAL PRIMARY KEY,
  name VARCHAR(100) NOT NULL,
  email VARCHAR(100) UNIQUE NOT NULL,
  member_type VARCHAR(20) NOT NULL DEFAULT 'student',
  extra_info VARCHAR(100), -- student ID or staff department
  CONSTRAINT ck_members_type CHECK (member_type IN ('student', 'staff'))
);

-- books: the library's books
CREATE TABLE books(
  id SERIAL PRIMARY KEY,
  title VARCHAR(150) NOT NULL,
  author VARCHAR(100) NOT NULL,
  isbn VARCHAR(20) UNIQUE NOT NULL,
  available BOOLEAN DEFAULT TRUE -- TRUE = on shelf, FALSE = out
);

-- loans: which member borrowed which book (return_date NULL = still out)
CREATE TABLE loans(
  id SERIAL PRIMARY KEY,
  member_id INT REFERENCES members(id) ON DELETE CASCADE,
  book_id INT REFERENCES books(id) ON DELETE CASCADE,
  loan_date DATE DEFAULT CURRENT_DATE,
  return_date DATE,
  CONSTRAINT ck_loans_dates CHECK (return_date IS NULL OR return_date >= loan_date)
);

-- items: textbooks, magazines and DVDs
CREATE TABLE items(
  id SERIAL PRIMARY KEY,
  title VARCHAR(150) NOT NULL,
  item_type VARCHAR(20) NOT NULL,
  detail VARCHAR(100) NOT NULL, -- author | issue number | minutes
  CONSTRAINT ck_items_type CHECK (item_type IN ('textbook', 'magazine', 'dvd'))
);
