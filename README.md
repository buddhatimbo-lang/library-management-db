# Library Management System – PostgreSQL Back-End

Database Systems final project (DCOMP114), Limkokwing University Sierra Leone.
This repository holds the PostgreSQL database that is the back-end of our OOP 1 Library Management System (Python / PyQt6).

## Group members
- Alhaji W. Timbo, Ibrahim Orda Bangura, Rahshidatu A M. Kamara, Francess Elizabeth Blandshard, Alie Badara Jalloh

## About the database
Database name: `library_final` (PostgreSQL 18, managed with pgAdmin 4). It has four tables:

| Table | Purpose |
|---|---|
| `members` | Students and staff who borrow books (unique email) |
| `books` | Library books (unique ISBN, `available` flag) |
| `loans` | Which member borrowed which book, with loan and return dates |
| `items` | Textbooks, magazines and DVDs |

The design is in Third Normal Form. `loans` links `members` and `books` (one-to-many from each). The physical model is in `docs/physical_model.png`.

## Main features
- Primary keys, foreign keys (`ON DELETE CASCADE`), unique and check constraints
- Views: `v_available_books`, `v_current_loans`, `v_member_loans`
- Indexes on the foreign-key and search columns
- Functions: `fn_member_open_loans`, `fn_is_book_available`
- Stored procedures: `sp_borrow_book`, `sp_return_book`
- Triggers: refuse a loan for a book already on loan; keep `books.available` correct automatically
- Transactions with `COMMIT`, `ROLLBACK` and `SAVEPOINT`

## Setup
1. Install PostgreSQL and pgAdmin 4.
2. Create an empty database named `library_final`.
3. Open the Query Tool on it and run the scripts in `sql/` in this order:
   1. `01_create_tables.sql`
   2. `02_sample_data.sql` (run once only)
   3. `03_views_indexes.sql`
   4. `04_functions_procedures_triggers.sql`
4. Optional: run `05_queries_and_transactions.sql` (demo queries) and `06_testing.sql` (tests).

## How it supports the OOP 1 application
The PyQt6 application connects to `library_final` on `localhost`, port `5432`, using `psycopg2`. Table and column names match what the application uses, so its forms and buttons run insert, update and delete operations directly on these tables.

## Repository contents
- `docs/` – physical model, full project report, test and result screenshots
- `sql/` – database scripts
- `testing/` – database testing results
