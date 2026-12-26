---
name: database-optimizer
description: Use when a database is slow or locking — MySQL slow queries, indexes, InnoDB settings and upgrades, or finding the cause before the engine-specific fix. PostgreSQL detail is in postgres-pro.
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
