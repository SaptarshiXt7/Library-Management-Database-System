# Library Management Database System

A relational database learning project built with **SQLite 3** for managing books, categories, library members, and book loans. It demonstrates relational table design, data integrity constraints, joins, aggregate queries, subqueries, indexes, views, and triggers.

## Features

- Maintain book categories, book records, and library members.
- Record book issues and returns through the `loans` table.
- Enforce primary keys, foreign keys, unique values, required fields, and copy/date checks.
- Prevent an active loan when no copy is available.
- Automatically decrease available copies on issue and restore a copy on return or deletion of an active loan.
- Query active and overdue loans through reusable views.
- Practise joins, left joins, aggregate functions, `GROUP BY`, `HAVING`, and a `NOT EXISTS` subquery.

## Technology

- **Database:** SQLite 3
- **SQL:** SQLite-compatible SQL
- **Validation harness:** Python 3 standard library
- **Tools:** SQLite command-line tool or DB Browser for SQLite
- **External packages:** None required

## Repository layout

```text
Library-Management-Database-System/
├── sql/
│   ├── library_management.sql
│   └── queries.sql
├── tests/
│   └── validate_database.py
├── docs/
│   ├── PROJECT_REPORT.md
│   ├── INTERVIEW_NOTES.md
│   └── Original-Test-Results.txt
├── sample-data/
│   └── README.md
├── .gitignore
└── README.md
```

## Run the database setup

### Option 1: SQLite command line

From the repository root:

```bash
sqlite3 library_management.db < sql/library_management.sql
```

Then open the database:

```bash
sqlite3 library_management.db
```

Run example queries individually from `sql/queries.sql`.

### Option 2: DB Browser for SQLite

1. Open DB Browser for SQLite.
2. Create a new, dedicated database file.
3. Open the **Execute SQL** tab.
4. Load and execute `sql/library_management.sql`.
5. Load `sql/queries.sql` and execute the queries individually.

> **Important:** The setup script drops and recreates this project's tables, views, and triggers. Run it only in a new or dedicated database; do not run it against a database containing data you need to keep.

## Run the validation tests

Python 3 is used only for the test harness; the database project itself runs on SQLite.

```bash
python tests/validate_database.py
```

The test harness creates a temporary database, executes the SQL setup script, and verifies sample data, views, stock triggers, foreign-key enforcement, and query examples. It does not modify a database file in your working directory.

## Database design

| Table | Purpose | Relationship |
|---|---|---|
| `categories` | Stores book category names. | One category can have many books. |
| `books` | Stores ISBN, title, author, category, and copy counts. | Each book belongs to one category. |
| `members` | Stores library member details. | One member can have many loan records. |
| `loans` | Stores issue, due, and return dates. | Connects a member to a book for each lending event. |

### Views

- `active_loans`: currently issued books with member names and due dates.
- `overdue_loans`: active loans whose due dates have passed, including calculated overdue days.

### Indexes

- `idx_books_title`
- `idx_loans_member`
- `idx_loans_due_date`

### Triggers

- `trg_loans_before_insert`: blocks an active issue if the book is unavailable.
- `trg_loans_after_insert`: decreases the available copy count after an active issue.
- `trg_loans_after_return`: restores a copy when an active loan receives a return date.
- `trg_loans_after_delete`: restores a copy if an active loan is deleted.

## Documentation

- [Detailed project report](docs/PROJECT_REPORT.md)
- [Interview preparation notes](docs/INTERVIEW_NOTES.md)
- [Original validation notes](docs/Original-Test-Results.txt)

## Scope and limitations

This is a database-layer learning project. It does not include a graphical interface, login system, payment/fine processing, or production deployment. The SQL is written for SQLite 3 and may need changes for MySQL, PostgreSQL, or SQL Server. The included names and contact details are sample data; do not use real or sensitive member information for testing.

## Academic integrity

This repository is a prepared learning example. Before describing it as your own project experience, execute the scripts, review the database design and queries, practise the issue/return triggers, and ensure any submission accurately reflects your understanding and contribution.
