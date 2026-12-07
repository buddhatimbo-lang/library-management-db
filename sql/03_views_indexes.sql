-- =====================================================================
-- 03_views_indexes.sql - views and indexes
-- Run after 01_create_tables.sql and 02_sample_data.sql.
-- =====================================================================

-----------------------------------------------------------------------
-- VIEWS (saved SELECT queries that behave like tables)
-----------------------------------------------------------------------

-- Books that are on the shelf right now
CREATE OR REPLACE VIEW v_available_books AS
SELECT id, title, author, isbn
FROM books
WHERE available = TRUE;

-- Books that are currently on loan, with the member who has them
CREATE OR REPLACE VIEW v_current_loans AS
SELECT l.id AS loan_id,
m.name AS member_name,
m.email,
b.title AS book_title,
l.loan_date
FROM loans l
JOIN members m ON m.id = l.member_id
JOIN books b ON b.id = l.book_id
WHERE l.return_date IS NULL;

-- Every member with how many books they borrowed in total and still hold
CREATE OR REPLACE VIEW v_member_loans AS
SELECT m.id AS member_id,
m.name,
m.member_type,
COUNT(l.id) AS total_loans,
COUNT(l.id) FILTER (WHERE l.return_date IS NULL) AS open_loans
FROM members m
LEFT JOIN loans l ON l.member_id = m.id
GROUP BY m.id, m.name, m.member_type;

-----------------------------------------------------------------------
-- INDEXES (make searches and joins faster)
-- Primary keys and UNIQUE columns (email, isbn) already have indexes.
-----------------------------------------------------------------------
CREATE INDEX idx_loans_member_id ON loans(member_id); -- joins to members
CREATE INDEX idx_loans_book_id ON loans(book_id); -- joins to books
CREATE INDEX idx_books_author ON books(author); -- search by author
CREATE INDEX idx_members_member_type ON members(member_type); -- filter students/staff
