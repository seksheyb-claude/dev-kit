---
name: spark-engineer
description: Use for Apache Spark jobs: DataFrame/SQL pipelines, Structured Streaming, shuffle, skew and performance tuning, and upgrades to Spark 4.
license: MIT
---

# Spark

## Spark 4.x

- Java 17+ and Scala 2.13 only (JDK 8 and 11 and Scala 2.12 were dropped in 4.0). PySpark 4.3 needs Python 3.11+. Mesos support is removed.
- `spark.sql.ansi.enabled` is on: overflow and invalid casts raise. Use `try_cast`/`try_*` where null is wanted.
- `CREATE TABLE` without `USING` now uses `spark.sql.sources.default`, not Hive.
- JDBC type mappings changed for Postgres, MySQL, SQL Server, Oracle and DB2 (notably timestamps). Re-check schemas after upgrading.
- Read the SQL migration guide for each minor version on the way; 4.2 and 4.3 also change query results.

## Traps

- With adaptive execution, fix skew and partition counts from the Spark UI before adding salting.
- `df.rdd` is not available in Spark Connect.

If `docs/global/project/constitution.md` declares Test-First, load `dev-kit-core:testing` and follow its red-green order.
