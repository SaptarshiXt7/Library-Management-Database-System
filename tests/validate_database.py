"""Integration checks for the Library Management SQLite project."""
from pathlib import Path
import sqlite3
import tempfile

ROOT = Path(__file__).resolve().parents[1]
SETUP_SQL = ROOT / "sql" / "library_management.sql"
QUERIES_SQL = ROOT / "sql" / "queries.sql"


def expect_integrity_error(connection, sql, parameters=()):
    try:
        connection.execute(sql, parameters)
    except sqlite3.IntegrityError:
        return
    raise AssertionError(f"Expected an integrity error for: {sql}")


def main():
    setup = SETUP_SQL.read_text(encoding="utf-8")
    query_text = QUERIES_SQL.read_text(encoding="utf-8")

    with tempfile.TemporaryDirectory(prefix="library-db-test-") as temp_dir:
        db_path = Path(temp_dir) / "test.db"
        connection = sqlite3.connect(db_path)
        try:
            connection.execute("PRAGMA foreign_keys = ON")
            connection.executescript(setup)

            assert connection.execute("PRAGMA integrity_check").fetchone()[0] == "ok"
            assert connection.execute("SELECT COUNT(*) FROM categories").fetchone()[0] == 3
            assert connection.execute("SELECT COUNT(*) FROM books").fetchone()[0] == 4
            assert connection.execute("SELECT COUNT(*) FROM members").fetchone()[0] == 3
            assert connection.execute("SELECT COUNT(*) FROM loans").fetchone()[0] == 3
            assert connection.execute("SELECT COUNT(*) FROM active_loans").fetchone()[0] == 2
            assert connection.execute("SELECT COUNT(*) FROM overdue_loans").fetchone()[0] == 1
            never_borrowed_at_start = connection.execute(
                "SELECT b.title FROM books b WHERE NOT EXISTS (SELECT 1 FROM loans l WHERE l.book_id = b.book_id)"
            ).fetchall()
            assert len(never_borrowed_at_start) == 1
            print("PASS: schema, sample data, integrity check, and initial NOT EXISTS result")

            before = connection.execute(
                "SELECT available_copies FROM books WHERE book_id = 4"
            ).fetchone()[0]
            cursor = connection.execute(
                "INSERT INTO loans (member_id, book_id, issue_date, due_date) VALUES (?, ?, DATE('now'), DATE('now', '+14 days'))",
                (3, 4),
            )
            new_loan_id = cursor.lastrowid
            after_issue = connection.execute(
                "SELECT available_copies FROM books WHERE book_id = 4"
            ).fetchone()[0]
            assert after_issue == before - 1
            print("PASS: issuing a book decreases available copies")

            connection.execute(
                "UPDATE loans SET return_date = DATE('now') WHERE loan_id = ?",
                (new_loan_id,),
            )
            after_return = connection.execute(
                "SELECT available_copies FROM books WHERE book_id = 4"
            ).fetchone()[0]
            assert after_return == before
            print("PASS: returning a book restores available copies")

            # Delete a test loan and ensure its available copy is restored.
            cursor = connection.execute(
                "INSERT INTO loans (member_id, book_id, issue_date, due_date) VALUES (?, ?, DATE('now'), DATE('now', '+14 days'))",
                (2, 4),
            )
            delete_loan_id = cursor.lastrowid
            connection.execute("DELETE FROM loans WHERE loan_id = ?", (delete_loan_id,))
            after_delete = connection.execute(
                "SELECT available_copies FROM books WHERE book_id = 4"
            ).fetchone()[0]
            assert after_delete == before
            print("PASS: deleting an active loan restores available copies")

            # Book 3 has two available copies in the seed data. Issue both copies,
            # then verify that a third active loan is rejected by the trigger.
            connection.execute(
                "INSERT INTO loans (member_id, book_id, issue_date, due_date) VALUES (2, 3, DATE('now'), DATE('now', '+7 days'))"
            )
            connection.execute(
                "INSERT INTO loans (member_id, book_id, issue_date, due_date) VALUES (3, 3, DATE('now'), DATE('now', '+7 days'))"
            )
            expect_integrity_error(
                connection,
                "INSERT INTO loans (member_id, book_id, issue_date, due_date) VALUES (1, 3, DATE('now'), DATE('now', '+7 days'))",
            )
            print("PASS: trigger rejects an issue when no copy is available")

            expect_integrity_error(
                connection,
                "INSERT INTO loans (member_id, book_id, issue_date, due_date) VALUES (999, 4, DATE('now'), DATE('now', '+7 days'))",
            )
            print("PASS: foreign-key enforcement rejects an unknown member")

            # Execute corresponding query patterns against the temporary database.
            assert "JOIN categories" in query_text
            assert "GROUP BY" in query_text
            assert "NOT EXISTS" in query_text
            joined_books = connection.execute(
                "SELECT b.title, c.category_name FROM books b JOIN categories c ON c.category_id = b.category_id ORDER BY b.title"
            ).fetchall()
            category_totals = connection.execute(
                "SELECT c.category_name, COUNT(b.book_id) FROM categories c LEFT JOIN books b ON b.category_id = c.category_id GROUP BY c.category_id, c.category_name"
            ).fetchall()
            never_borrowed = connection.execute(
                "SELECT b.title FROM books b WHERE NOT EXISTS (SELECT 1 FROM loans l WHERE l.book_id = b.book_id)"
            ).fetchall()
            assert len(joined_books) == 4
            assert len(category_totals) == 3
            assert len(never_borrowed) == 0
            print("PASS: JOIN, LEFT JOIN with aggregation, and NOT EXISTS query checks")

            print("\nAll 7 validation groups passed.")
        finally:
            connection.close()


if __name__ == "__main__":
    main()
