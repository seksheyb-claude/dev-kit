---
name: postgres-pro
description: Use for anything specific to PostgreSQL — slow queries and indexes, EXPLAIN, VACUUM and bloat, locks and migrations, replication and backup, JSONB, pgvector, upgrades.
license: MIT
---

# PostgreSQL Pro

Check `SELECT version()` first; advice and catalog columns differ by major.

## Versions

14 went out of support in November 2026. 15 to 19 are supported; 19 was released in November 2026.

- **15:** `PUBLIC` can no longer create in the `public` schema of new databases.
- **17:** checkpoint counters moved from `pg_stat_bgwriter` to `pg_stat_checkpointer`; `pg_stat_statements.blk_read_time` is now `shared_blk_read_time`.
- **18:** asynchronous I/O; B-tree skip scan; `uuidv7()`; `EXPLAIN ANALYZE` includes `BUFFERS`; data checksums on by default, so `pg_upgrade` from a cluster without them needs `--no-data-checksums` on the new one; MD5 passwords deprecated.
- **19:** JIT off by default; `REPACK (CONCURRENTLY)` rebuilds a bloated table without blocking reads and writes; sequence values can be logically replicated.

## Traps

- `EXPLAIN ANALYZE` runs the statement. Wrap a write in a transaction and roll back.
- A failed `CREATE INDEX CONCURRENTLY` leaves an `INVALID` index that still costs writes; drop it. It cannot run inside a transaction block, so switch off the migration tool's wrapping transaction.
- A waiting `ALTER TABLE` blocks every later query on the table. Set `lock_timeout` for migrations and retry. Add constraints as `NOT VALID`, then `VALIDATE`.
- Foreign key columns are not indexed automatically.
- `payload->>'k' = 'v'` does not use a GIN index on `payload`. Use `@>`, or an expression index.
- An inactive replication slot keeps WAL until the disk fills. Set `max_slot_wal_keep_size` and alert on slots.
- Logical replication does not carry DDL.
- One synchronous standby that goes down stops commits; use two or more with `ANY 1`.
- Long transactions and abandoned slots hold back vacuum, up to transaction ID wraparound.
- PgBouncer transaction mode loses session state (`SET`, session advisory locks, `LISTEN`); protocol-level prepared statements work from 1.21 with `max_prepared_statements` set.
- pgvector: a `vector` index takes up to 2,000 dimensions (`halfvec` 4,000). A filtered HNSW search can return fewer rows than `LIMIT` without iterative scans (`hnsw.iterative_scan`; on by default from 1.0).
