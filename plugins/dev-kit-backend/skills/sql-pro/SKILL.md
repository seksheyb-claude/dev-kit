---
name: sql-pro
description: Use when writing or reviewing SQL, designing a schema, or porting queries between PostgreSQL, MySQL, SQL Server and Oracle. For a slow query use database-optimizer (MySQL) or postgres-pro (PostgreSQL).
license: MIT
---

# SQL Pro

The outcome is SQL that returns correct results on the project's engine and version, checked against data that includes NULLs, ties and duplicates.

## Traps that return wrong rows

- `NOT IN (subquery)` returns nothing if the subquery yields one NULL. Use `NOT EXISTS`.
- With `ORDER BY` in a window, the default frame ends at the current row's peers, so `LAST_VALUE` looks wrong and running totals jump on ties. State the frame.
- A `WHERE` condition on the right table turns a `LEFT JOIN` into an inner join; put it in `ON`.
- Joining two one-to-many tables multiplies rows and inflates sums. Aggregate each first.
- `LIMIT`/`TOP` without a unique `ORDER BY` can repeat or skip rows between pages.

## Dialect differences

- NULLs sort last ascending in PostgreSQL and Oracle, first in MySQL and SQL Server.
- String comparison is case-insensitive under the usual MySQL and SQL Server collations, case-sensitive in PostgreSQL.
- Upsert: PostgreSQL `ON CONFLICT` (19 adds `DO SELECT ... RETURNING`); MySQL `ON DUPLICATE KEY UPDATE` with a row alias (`VALUES (...) AS new`), as `VALUES()` there is deprecated; SQL Server `MERGE` needs `HOLDLOCK` to be safe under concurrency.
- MySQL has no `FULL OUTER JOIN`.
- PostgreSQL 18: `RETURNING old.*, new.*`; generated columns are virtual unless declared `STORED`.
