---
name: database-optimizer
description: Use when a database is slow or locking, when writing or reviewing SQL or porting it between PostgreSQL, MySQL, SQL Server and Oracle, or for MySQL versions, indexes and settings. PostgreSQL detail is in postgres-pro.
license: MIT
---

# Database Optimizer

The outcome is a measured improvement: the plan and timing before, one change, the same measures after, on data of realistic size. For PostgreSQL, use `postgres-pro` for plans, indexes, vacuum and settings.

Start from total time, not the slowest single run: `pg_stat_statements` ordered by `total_exec_time`, or MySQL `performance_schema.events_statements_summary_by_digest` ordered by `SUM_TIMER_WAIT`.

## MySQL versions

8.4 and 9.7 are the LTS lines. 8.0 left standard support in April 2026; advise an upgrade.

- **8.0:** the query cache is gone; remove `query_cache_*` settings.
- **8.4:** `SHOW SLAVE STATUS`, `START SLAVE`, `CHANGE MASTER TO` and `SHOW MASTER STATUS` are removed (use the `REPLICA` / `REPLICATION SOURCE` / `SHOW BINARY LOG STATUS` forms), as is `expire_logs_days`. Changed InnoDB defaults include `innodb_io_capacity` 10000, `innodb_adaptive_hash_index` off and `innodb_change_buffering` none; re-test copied `my.cnf` values.
- **9.0:** the `mysql_native_password` server plugin is removed.
- Size the redo log with `innodb_redo_log_capacity`.

## Traps

- `EXPLAIN ANALYZE` executes the statement.
- A function or implicit type or collation conversion on an indexed column stops the index being used.
- A composite index serves equality columns first, then one range or the sort.
- In InnoDB every secondary index carries the primary key, so a wide or random key makes all of them larger.
- Before dropping an index on MySQL, make it `INVISIBLE` and watch. Usage counters reset on restart and do not include replicas.
- Deadlocks are expected under concurrency: touch rows in a fixed order, keep transactions short, retry.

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

## Running databases

- A change to a live database (settings, schema, failover, deleting data) needs the user's yes, with a rollback or restore path.
- A backup counts once it has been restored and checked.
- Operations, tuning and recovery notes go in `docs/global/ops/database/`.
