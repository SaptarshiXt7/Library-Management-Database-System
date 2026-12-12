# Library Management Database System

**Project type:** Relational database application / SQL learning project  
**Database:** SQLite 3  
**Main subject:** Database design and SQL query development

## 1. Project overview

The Library Management Database System organises information about books, categories, library members, and lending activity. It stores book details, keeps member records, records issue and return dates, and provides queries for current and overdue loans.

The project addresses a common record-keeping problem: when book and loan information is maintained manually, searching for a book, identifying an overdue loan, or keeping available-copy counts accurate can become difficult. A relational database separates related information into tables and uses keys and constraints to maintain consistency.

## 2. Objectives

- Store book, category, and member information in separate related tables.
- Record book issues and returns.
- Retrieve information using joins, filters, aggregates, and subqueries.
- Protect data quality with primary keys, foreign keys, unique rules, and check constraints.
- Automate available-copy updates through triggers.
- Simplify frequently used reports through views.

## 3. Database design

| Table | Purpose | Important fields |
|---|---|---|
| `categories` | Book category names | `category_id`, `category_name` |
| `books` | Book catalogue and copy counts | `book_id`, `isbn`, `title`, `author`, `category_id`, `total_copies`, `available_copies` |
| `members` | Library members | `member_id`, `full_name`, `email`, `phone`, `join_date` |
| `loans` | Issue and return history | `loan_id`, `member_id`, `book_id`, `issue_date`, `due_date`, `return_date` |

One category can contain many books. One member can have multiple loan records over time. The `loans` table connects a member and a book for each lending event.

### Data integrity rules

- Primary keys uniquely identify records.
- Foreign keys link books to categories and loans to valid members and books.
- Unique constraints prevent duplicate category names, ISBNs, and member email addresses.
- Not-null constraints require essential fields.
- Check constraints prevent negative or inconsistent copy counts and invalid issue/due/return date order.

## 4. SQL features applied

The setup script uses DDL to create tables, indexes, views, and triggers. DML statements insert the sample data. The separate query file demonstrates:

- `SELECT`, `WHERE`, `ORDER BY`, and `LIKE` for retrieving and searching records.
- `JOIN` and `LEFT JOIN` for combining related tables.
- Aggregate functions such as `COUNT` and `SUM`.
- `GROUP BY` and `HAVING` for grouped summaries.
- A `NOT EXISTS` subquery to find books that have never been borrowed.
- Example insert/update statements for issuing and returning books.
- A commented transaction example using `BEGIN`, `COMMIT`, and `ROLLBACK`.

## 5. Views, indexes, and triggers

### Views

`active_loans` presents all current loans with member and book names. `overdue_loans` shows active loans whose due dates are before the current date and calculates the number of overdue days.

### Indexes

Indexes are created for book titles, loan member IDs, and loan due dates to support common lookup and reporting operations.

### Triggers

A before-insert trigger prevents an active loan if a book is unavailable. An after-insert trigger decreases its available-copy count. When an active loan receives a return date, a trigger restores one available copy. Another trigger restores a copy if an active loan row is deleted.

## 6. How to run

1. Install SQLite 3 or DB Browser for SQLite.
2. Create a new, dedicated database for the project.
3. Execute `sql/library_management.sql` to create and seed the database.
4. Execute individual examples from `sql/queries.sql`.
5. Run `python tests/validate_database.py` to perform the automated checks in a temporary database.

**Warning:** The setup script drops and recreates the project's tables, views, and triggers. Do not execute it against a database whose existing records must be retained.

## 7. Verification

The validation harness checks successful setup, sample record counts, active and overdue views, book-copy reduction on issue, copy restoration on return, copy restoration when an active loan is deleted, rejection of unavailable stock, foreign-key enforcement, and key query results. It creates a temporary database so the tracked SQL files remain unchanged.

## 8. Limitations and future improvements

This project covers the database layer only; it has no user interface, authentication, role management, fine calculation, or audit history. It uses SQLite-specific syntax. Future work could add a front-end application, librarian/member roles, fine and payment tables, audit records, and a JDBC-connected Java application.

## 9. Conclusion

The project demonstrates how SQL can be used to model a small library workflow. It combines relational table design, integrity constraints, joins, aggregate queries, subqueries, indexes, views, and triggers. It provides a practical foundation for understanding how a relational database can store and maintain connected records.
