-- Library Management System: sample data
-- Run 01_create_tables.sql first, then run this file ONCE.

INSERT INTO books(title, author, isbn, available) VALUES
  ('Python Programming Basics', 'John Smith', '1234567890', TRUE),
  ('Advanced Python', 'John Smith', '1234500001', FALSE),
  ('Data Structures in Python', 'John Smith', '1234500002', TRUE),
  ('Database Systems', 'Mary Jones', '2345678901', FALSE),
  ('SQL for Beginners', 'Mary Jones', '2345600001', TRUE),
  ('PostgreSQL in Practice', 'Mary Jones', '2345600002', TRUE),
  ('Web Design Fundamentals', 'Ibrahim Kamara', '3456789012', TRUE),
  ('HTML and CSS Essentials', 'Ibrahim Kamara', '3456700001', FALSE),
  ('Introduction to Cybersecurity', 'Aminata Bangura', '4567890123', TRUE),
  ('Network Security Basics', 'Aminata Bangura', '4567800001', FALSE),
  ('Computer Networks', 'Prince Kargbo', '5678901234', TRUE),
  ('Operating Systems', 'Prince Kargbo', '5678900001', TRUE),
  ('Software Engineering', 'Nata Catco', '6789012345', FALSE),
  ('Object-Oriented Design', 'Nata Catco', '6789000001', TRUE),
  ('Artificial Intelligence Basics', 'Sarah Conteh', '7890123456', TRUE),
  ('Digital Marketing', 'Sarah Conteh', '7890100001', TRUE),
  ('Mobile App Development', 'Alusine Turay', '8901234567', FALSE),
  ('Cloud Computing', 'Alusine Turay', '8901200001', TRUE);

INSERT INTO members(name, email, member_type, extra_info) VALUES
  ('Fatmata Sesay', 'fatmata.sesay@mail.com', 'student', 'STU001'),
  ('Mohamed Conteh', 'mohamed.conteh@mail.com', 'student', 'STU002'),
  ('Aminata Koroma', 'aminata.koroma@mail.com', 'student', 'STU003'),
  ('Ibrahim Bangura', 'ibrahim.bangura@mail.com', 'student', 'STU004'),
  ('Isatu Jalloh', 'isatu.jalloh@mail.com', 'student', 'STU005'),
  ('Abu Turay', 'abu.turay@mail.com', 'student', 'STU006'),
  ('Mr.Kamara', 'kamara@mail.com', 'staff', 'ICT'),
  ('Mrs.Koroma', 'koroma@mail.com', 'staff', 'Library'),
  ('Dr.Sesay', 'dr.sesay@mail.com', 'staff', 'Business'),
  ('Mr.Kargbo', 'kargbo@mail.com', 'staff', 'Engineering');

INSERT INTO items(title, item_type, detail) VALUES
  ('Python Basics', 'textbook', 'A.Smith'),
  ('Database Design', 'textbook', 'M.Jones'),
  ('Networking Explained', 'textbook', 'P.Kargbo'),
  ('Tech Monthly', 'magazine', '45'),
  ('Science Today', 'magazine', '12'),
  ('Business Weekly', 'magazine', '8'),
  ('Intro to AI', 'dvd', '90'),
  ('Web Design Tutorial', 'dvd', '120');

INSERT INTO loans(member_id, book_id, loan_date, return_date)
SELECT m.id, b.id, v.loan_date, v.return_date
FROM (VALUES
  ('fatmata.sesay@mail.com', '1234500001', CURRENT_DATE - 6, NULL::date),
  ('mohamed.conteh@mail.com', '2345678901', CURRENT_DATE - 4, NULL::date),
  ('aminata.koroma@mail.com', '3456700001', CURRENT_DATE - 3, NULL::date),
  ('kamara@mail.com', '4567800001', CURRENT_DATE - 8, NULL::date),
  ('koroma@mail.com', '6789012345', CURRENT_DATE - 2, NULL::date),
  ('ibrahim.bangura@mail.com', '8901234567', CURRENT_DATE - 1, NULL::date),
  ('fatmata.sesay@mail.com', '1234567890', CURRENT_DATE - 25, CURRENT_DATE - 15),
  ('isatu.jalloh@mail.com', '5678901234', CURRENT_DATE - 20, CURRENT_DATE - 12),
  ('dr.sesay@mail.com', '7890123456', CURRENT_DATE - 18, CURRENT_DATE - 9),
  ('abu.turay@mail.com', '2345600001', CURRENT_DATE - 14, CURRENT_DATE - 7)
) AS v(email, isbn, loan_date, return_date)
JOIN members m ON m.email = v.email
JOIN books b ON b.isbn = v.isbn;

UPDATE books SET available = NOT EXISTS (
  SELECT 1 FROM loans l WHERE l.book_id = books.id AND l.return_date IS NULL
);
