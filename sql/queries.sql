-- Useful queries for the Library Management Database System
-- Run after library_management.sql in the same SQLite database.

-- 1. Display all books with their category names.
SELECT b.book_id, b.title, b.author, c.category_name,
       b.total_copies, b.available_copies
FROM books AS b
JOIN categories AS c ON c.category_id = b.category_id
ORDER BY b.title;

-- 2. Search for a book by title (change the search text as required).
SELECT book_id, title, author, available_copies
FROM books
WHERE title LIKE '%Java%';

-- 3. Show currently issued books with member details.
SELECT * FROM active_loans ORDER BY due_date;

-- 4. List overdue books.
SELECT * FROM overdue_loans ORDER BY days_overdue DESC;

-- 5. Count the number of books in each category.
SELECT c.category_name, COUNT(b.book_id) AS number_of_titles,
       COALESCE(SUM(b.total_copies), 0) AS total_copies
FROM categories AS c
LEFT JOIN books AS b ON b.category_id = c.category_id
GROUP BY c.category_id, c.category_name
ORDER BY c.category_name;

-- 6. Find members who currently have at least one active loan.
SELECT m.member_id, m.full_name, COUNT(l.loan_id) AS active_loan_count
FROM members AS m
JOIN loans AS l ON l.member_id = m.member_id
WHERE l.return_date IS NULL
GROUP BY m.member_id, m.full_name
HAVING COUNT(l.loan_id) >= 1;

-- 7. Find books that have never been borrowed (subquery).
SELECT b.book_id, b.title
FROM books AS b
WHERE NOT EXISTS (
    SELECT 1
    FROM loans AS l
    WHERE l.book_id = b.book_id
);

-- 8. Record a book issue. The trigger checks stock and reduces available_copies.
-- Replace the IDs and dates with valid values before running.
-- INSERT INTO loans (member_id, book_id, issue_date, due_date)
-- VALUES (3, 4, DATE('now'), DATE('now', '+14 days'));

-- 9. Record a book return. The trigger restores available_copies.
-- Replace 1 with the loan_id to be returned.
-- UPDATE loans SET return_date = DATE('now') WHERE loan_id = 1;

-- 10. Example transaction for a manual multi-step operation.
-- Execute the statements together; use ROLLBACK instead of COMMIT to cancel.
-- BEGIN TRANSACTION;
-- UPDATE members SET phone = '9000000099' WHERE member_id = 1;
-- UPDATE books SET title = 'Database System Concepts - Updated' WHERE book_id = 1;
-- COMMIT;
