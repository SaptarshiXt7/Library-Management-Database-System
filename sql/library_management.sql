-- Library Management Database System
-- Database: SQLite 3
-- Run from the repository root:
-- sqlite3 library_management.db < sql/library_management.sql

PRAGMA foreign_keys = ON;

-- Start from a clean database so the script can be run more than once.
-- IMPORTANT: This removes the project's existing tables and their data.
DROP VIEW IF EXISTS overdue_loans;
DROP VIEW IF EXISTS active_loans;
DROP TRIGGER IF EXISTS trg_loans_before_insert;
DROP TRIGGER IF EXISTS trg_loans_after_insert;
DROP TRIGGER IF EXISTS trg_loans_after_return;
DROP TRIGGER IF EXISTS trg_loans_after_delete;
DROP TABLE IF EXISTS loans;
DROP TABLE IF EXISTS members;
DROP TABLE IF EXISTS books;
DROP TABLE IF EXISTS categories;

CREATE TABLE categories (
    category_id INTEGER PRIMARY KEY AUTOINCREMENT,
    category_name TEXT NOT NULL UNIQUE
);

CREATE TABLE books (
    book_id INTEGER PRIMARY KEY AUTOINCREMENT,
    isbn TEXT NOT NULL UNIQUE,
    title TEXT NOT NULL,
    author TEXT NOT NULL,
    category_id INTEGER NOT NULL,
    total_copies INTEGER NOT NULL CHECK (total_copies >= 0),
    available_copies INTEGER NOT NULL CHECK (
        available_copies >= 0 AND available_copies <= total_copies
    ),
    FOREIGN KEY (category_id) REFERENCES categories(category_id)
);

CREATE TABLE members (
    member_id INTEGER PRIMARY KEY AUTOINCREMENT,
    full_name TEXT NOT NULL,
    email TEXT NOT NULL UNIQUE,
    phone TEXT,
    join_date TEXT NOT NULL DEFAULT (DATE('now'))
);

CREATE TABLE loans (
    loan_id INTEGER PRIMARY KEY AUTOINCREMENT,
    member_id INTEGER NOT NULL,
    book_id INTEGER NOT NULL,
    issue_date TEXT NOT NULL,
    due_date TEXT NOT NULL,
    return_date TEXT,
    CHECK (DATE(due_date) >= DATE(issue_date)),
    CHECK (return_date IS NULL OR DATE(return_date) >= DATE(issue_date)),
    FOREIGN KEY (member_id) REFERENCES members(member_id),
    FOREIGN KEY (book_id) REFERENCES books(book_id)
);

-- An active loan can only be created when at least one copy is available.
CREATE TRIGGER trg_loans_before_insert
BEFORE INSERT ON loans
WHEN NEW.return_date IS NULL
BEGIN
    SELECT CASE
        WHEN (SELECT available_copies FROM books WHERE book_id = NEW.book_id) IS NULL
        THEN RAISE(ABORT, 'Book does not exist')
        WHEN (SELECT available_copies FROM books WHERE book_id = NEW.book_id) < 1
        THEN RAISE(ABORT, 'No copies currently available')
    END;
END;

-- Reduce available stock when a book is issued.
CREATE TRIGGER trg_loans_after_insert
AFTER INSERT ON loans
WHEN NEW.return_date IS NULL
BEGIN
    UPDATE books
    SET available_copies = available_copies - 1
    WHERE book_id = NEW.book_id;
END;

-- Restore stock when an active loan is marked as returned.
CREATE TRIGGER trg_loans_after_return
AFTER UPDATE OF return_date ON loans
WHEN OLD.return_date IS NULL AND NEW.return_date IS NOT NULL
BEGIN
    UPDATE books
    SET available_copies = available_copies + 1
    WHERE book_id = NEW.book_id;
END;

-- Restore stock if an active loan record is deleted.
CREATE TRIGGER trg_loans_after_delete
AFTER DELETE ON loans
WHEN OLD.return_date IS NULL
BEGIN
    UPDATE books
    SET available_copies = available_copies + 1
    WHERE book_id = OLD.book_id;
END;

CREATE INDEX idx_books_title ON books(title);
CREATE INDEX idx_loans_member ON loans(member_id);
CREATE INDEX idx_loans_due_date ON loans(due_date);

INSERT INTO categories (category_name) VALUES
    ('Database'),
    ('Programming'),
    ('Software Engineering');

INSERT INTO books (isbn, title, author, category_id, total_copies, available_copies) VALUES
    ('978-0073523323', 'Database System Concepts', 'Abraham Silberschatz', 1, 5, 5),
    ('978-0134685991', 'Effective Java', 'Joshua Bloch', 2, 3, 3),
    ('978-0132350884', 'Clean Code', 'Robert C. Martin', 3, 2, 2),
    ('978-0262033848', 'Introduction to Algorithms', 'Thomas H. Cormen', 2, 4, 4);

INSERT INTO members (full_name, email, phone, join_date) VALUES
    ('Aarav Sen', 'aarav.sen@example.com', '9000000001', '2026-10-10'),
    ('Mira Das', 'mira.das@example.com', '9000000002', '2026-10-15'),
    ('Rohan Roy', 'rohan.roy@example.com', '9000000003', '2026-11-01');

-- Sample loan records. Triggers automatically adjust available_copies.
INSERT INTO loans (member_id, book_id, issue_date, due_date, return_date) VALUES
    (1, 1, '2026-12-01', '2026-12-08', NULL),
    (2, 2, '2026-12-05', '2026-12-19', NULL),
    (1, 3, '2026-11-20', '2026-11-27', '2026-12-01');

-- View: all books that are currently issued.
CREATE VIEW active_loans AS
SELECT
    l.loan_id,
    m.full_name AS member_name,
    b.title AS book_title,
    l.issue_date,
    l.due_date
FROM loans AS l
JOIN members AS m ON m.member_id = l.member_id
JOIN books AS b ON b.book_id = l.book_id
WHERE l.return_date IS NULL;

-- View: active loans whose due date has passed.
CREATE VIEW overdue_loans AS
SELECT
    l.loan_id,
    m.full_name AS member_name,
    b.title AS book_title,
    l.due_date,
    CAST(JULIANDAY('now') - JULIANDAY(l.due_date) AS INTEGER) AS days_overdue
FROM loans AS l
JOIN members AS m ON m.member_id = l.member_id
JOIN books AS b ON b.book_id = l.book_id
WHERE l.return_date IS NULL
  AND DATE(l.due_date) < DATE('now');

-- Useful verification queries. Run separately as needed:
-- SELECT * FROM books ORDER BY title;
-- SELECT * FROM active_loans;
-- SELECT * FROM overdue_loans;
