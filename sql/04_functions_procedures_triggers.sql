-- =====================================================================
-- 04_functions_procedures_triggers.sql
-- Functions, stored procedures and triggers (PostgreSQL 11 or later).
-- Run after 03_views_indexes.sql.
-- =====================================================================

-----------------------------------------------------------------------
-- FUNCTIONS (return a value; use them inside SELECT)
-----------------------------------------------------------------------

-- How many books does this member currently hold?
CREATE OR REPLACE FUNCTION fn_member_open_loans(p_member_id INT)
RETURNS INT
LANGUAGE sql AS $$
  SELECT COUNT(*)::int
  FROM loans
  WHERE member_id = p_member_id AND return_date IS NULL
$$;

-- Is this book free to borrow?
CREATE OR REPLACE FUNCTION fn_is_book_available(p_book_id INT)
RETURNS BOOLEAN
LANGUAGE sql AS $$
  SELECT NOT EXISTS (
    SELECT 1 FROM loans WHERE book_id = p_book_id AND return_date IS NULL
  )
$$;

-----------------------------------------------------------------------
-- TRIGGERS (run automatically when the loans table changes)
-----------------------------------------------------------------------

-- Trigger 1: refuse a new loan for a book that is already on loan
CREATE OR REPLACE FUNCTION tf_loans_before_insert()
RETURNS TRIGGER
LANGUAGE plpgsql AS $$
  BEGIN
    IF NEW.return_date IS NULL
      AND EXISTS (SELECT 1 FROM loans
        WHERE book_id = NEW.book_id AND return_date IS NULL) THEN
      RAISE EXCEPTION 'This book is already on loan.';
    END IF;
    RETURN NEW;
  END;
$$;

DROP TRIGGER IF EXISTS trg_loans_before_insert ON loans;
CREATE TRIGGER trg_loans_before_insert
BEFORE INSERT ON loans
FOR EACH ROW EXECUTE FUNCTION tf_loans_before_insert();

-- Trigger 2: keep books.available correct whenever a loan is added, returned or deleted
CREATE OR REPLACE FUNCTION tf_loans_sync_available()
RETURNS TRIGGER
LANGUAGE plpgsql AS $$
  BEGIN
    IF TG_OP IN ('INSERT', 'UPDATE') THEN
      UPDATE books
        SET available = fn_is_book_available(NEW.book_id)
        WHERE id = NEW.book_id;
    END IF;
    IF TG_OP IN ('DELETE', 'UPDATE') THEN
      UPDATE books
        SET available = fn_is_book_available(OLD.book_id)
        WHERE id = OLD.book_id;
    END IF;
    RETURN NULL;
  END;
$$;

DROP TRIGGER IF EXISTS trg_loans_sync_available ON loans;
CREATE TRIGGER trg_loans_sync_available
AFTER INSERT OR UPDATE OR DELETE ON loans
FOR EACH ROW EXECUTE FUNCTION tf_loans_sync_available();

-----------------------------------------------------------------------
-- STORED PROCEDURES (do an action; run them with CALL)
-----------------------------------------------------------------------

-- Borrow a book: the triggers update books.available automatically
CREATE OR REPLACE PROCEDURE sp_borrow_book(p_member_id INT, p_book_id INT)
LANGUAGE plpgsql AS $$
  BEGIN
    IF NOT EXISTS (SELECT 1 FROM members WHERE id = p_member_id) THEN
      RAISE EXCEPTION 'Member % does not exist.', p_member_id;
    END IF;
    IF NOT EXISTS (SELECT 1 FROM books WHERE id = p_book_id) THEN
      RAISE EXCEPTION 'Book % does not exist.', p_book_id;
    END IF;

    INSERT INTO loans(member_id, book_id) VALUES (p_member_id, p_book_id);
  END;
$$;

-- Return a book
CREATE OR REPLACE PROCEDURE sp_return_book(p_book_id INT)
LANGUAGE plpgsql AS $$
  BEGIN
    UPDATE loans
      SET return_date = CURRENT_DATE
      WHERE book_id = p_book_id AND return_date IS NULL;

    IF NOT FOUND THEN
      RAISE EXCEPTION 'Book % is not currently on loan.', p_book_id;
    END IF;
  END;
$$;
