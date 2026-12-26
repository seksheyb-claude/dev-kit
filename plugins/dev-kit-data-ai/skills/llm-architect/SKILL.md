---
name: llm-architect
description: "Use for LLM system design: model selection, serving, inference cost, routing, guardrails and safety."
---

# LLM Architect

- Take model IDs, prices, context limits and parameters from the provider's current documentation.
- Serving: Hugging Face TGI is in maintenance mode; prefer vLLM or SGLang for new self-hosted deployments.
- OpenAI shut down the Assistants API (August 2026) and Agent Builder and the Evals product (November 2026), and ended self-serve fine-tuning in December 2026. Do not design around them.
- Treat model output and tool results as untrusted: enforce permissions and schema checks in code, not in the prompt.
- Framework choice: `dev-kit-data-ai` `framework-selector`. Retrieval: `rag-architect`. Prompts: `prompt-engineer`.
