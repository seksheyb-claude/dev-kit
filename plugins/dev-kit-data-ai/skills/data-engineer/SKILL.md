---
name: data-engineer
description: Use for data pipelines, ETL/ELT, warehouses and lakehouses, streaming and orchestration (Airflow, Spark, Kafka).
---

# Data Engineer

## Airflow 3 (from 2.x)

- Author with `airflow.sdk` (`DAG`, `dag`, `task`, `Asset`); old import paths are deprecated.
- Task code can no longer open metadata-database sessions or use ORM models. Use the task context, the REST API (`/api/v2`; `/api/v1` is gone) or the Python client.
- Removed: SubDAGs, SLAs (replaced by Deadline Alerts), SequentialExecutor, and context keys such as `execution_date`, `next_execution_date` and `prev_execution_date`.
- Changed defaults, both silent: `catchup` is now False, and cron schedules use `CronTriggerTimetable`, so the data interval differs.
- `xcom_pull()` without `task_ids` now reads only the current task.

## Spark

Spark 4.0 turned ANSI SQL on: overflow, invalid casts and similar now raise instead of returning null. See `spark-engineer`.
