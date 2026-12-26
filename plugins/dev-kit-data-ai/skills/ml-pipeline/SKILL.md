---
name: ml-pipeline
description: Use for ML training pipelines, orchestration (Kubeflow, Airflow), experiment tracking, feature stores and data validation.
license: MIT
---

# ML Pipeline

## Removed APIs that old examples still use

- **Kubeflow Pipelines 2:** `from kfp.v2 import ...` was the preview namespace of SDK 1.x; use `from kfp import dsl`. `ContainerOp`, `create_component_from_func` and `func_to_container_op` are removed.
- **Great Expectations 1.x:** `ge.from_pandas` and the validator-style workflow are gone. Start from `great_expectations.get_context()` with batch and validation definitions.
- **MLflow 3:** `log_model(name=...)` replaces `artifact_path=`; MLflow Recipes is removed.
- **Airflow 3:** see `data-engineer`.

## Rules

- Validate schema and distribution before training, and stop the run on failure.
- A model is promoted only through a recorded evaluation gate with a rollback path.

If `docs/global/project/constitution.md` declares Test-First, load `dev-kit-core:testing` and follow its red-green order.
