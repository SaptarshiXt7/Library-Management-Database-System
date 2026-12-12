# Interview Preparation Notes

Use these notes to study the database design. Be ready to explain and demonstrate the queries and triggers yourself.

## 30-second project explanation

The Library Management Database System is a relational database project built with SQLite 3. It stores book categories, books, members, and loans in separate related tables. I used primary and foreign keys, unique and check constraints to protect data integrity. I wrote SQL queries using joins, aggregate functions, grouping, and a subquery. I also created views for active and overdue loans and triggers that update available book copies when a book is issued, returned, or an active loan is deleted.

## Common questions

### Why did you use separate tables?

Separating categories, books, members, and loans reduces repeated information and makes the relationships easier to maintain.

### What is the difference between a primary key and a foreign key?

A primary key uniquely identifies a row in its own table. A foreign key refers to a key in another table and helps enforce the relationship between records.

### Why use a trigger for available copies?

It lets the database update the available-copy count automatically when an active loan is inserted, returned, or deleted. This avoids relying on every separate query to remember the stock update.

### What does the `active_loans` view do?

It joins loans with members and books and returns loans whose `return_date` is still NULL.

### How is an overdue loan identified?

The view checks for an active loan whose due date is earlier than the current date. It also calculates the number of overdue days.

### Why use an index?

An index can help SQLite find rows faster for common lookups and filtering, although indexes also use storage and add some cost to data changes.

### Why use SQLite?

SQLite is lightweight and does not need a separate database server. It is convenient for a self-contained learning project. A larger multi-user deployment may need a server database.

### What would you improve next?

I would add a user interface, member/librarian roles, fine calculation, audit history, and more automated tests. I would also review transaction boundaries for workflows involving multiple related changes.

## Practise before an interview

- Run the setup SQL in a new database.
- Explain all four tables and their relationships.
- Run the book/category JOIN and category aggregate query.
- Insert an active loan and observe the available-copy count.
- Return that loan and observe the count being restored.
- Try issuing a book with no available copies and observe the trigger error.
- Explain the difference between a view, an index, and a trigger.

## Important limitations

This repository contains a database-layer learning project. It does not contain a front-end application, login system, or fine/payment module. Do not claim these features are implemented.
