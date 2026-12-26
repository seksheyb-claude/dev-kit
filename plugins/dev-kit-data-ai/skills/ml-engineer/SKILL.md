---
name: ml-engineer
description: Use for training, deploying, serving, optimising and monitoring machine learning models.
---

# ML Engineer

- MLflow 3: log models with `name=`, not `artifact_path=`. MLflow Recipes is removed. `mlflow.models.evaluate` no longer takes `baseline_model` (use `mlflow.validate_evaluation_results`); GenAI evaluation is `mlflow.genai.evaluate`.
- Hugging Face Text Generation Inference is in maintenance mode; its maintainers recommend vLLM, SGLang, llama.cpp or MLX.
- Check that features are computed the same way in training and in serving, and keep a rollback path for every model release.
