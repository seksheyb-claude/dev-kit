---
name: prompt-engineer
description: Use when writing, refactoring or evaluating prompts and system prompts, designing structured outputs, or migrating prompts to a newer model.
license: MIT
---

# Prompt Engineer

For Claude, read Anthropic's current guidance before writing; it changes with each model, and each current model has its own page:
<https://platform.claude.com/docs/en/build-with-claude/prompt-engineering/claude-prompting-best-practices>
Take model IDs and parameters from <https://platform.claude.com/docs/en/models/overview> and the API docs. For other providers, use their documentation.

## Write

- Say what you want and why. Give the context a new colleague would need; a reason lets the model generalise where a bare rule does not.
- A one-sentence role is enough. Do not write an invented persona.
- Calm wording. "CRITICAL", "you MUST" and "if in doubt, use the tool" now cause over-triggering.
- Say what to do rather than what to avoid.
- Do not pad with generic must/must-not lists, invented targets, fixed "analyse, design, implement, test" steps or output templates nobody reads. For reasoning, a general instruction usually beats a hand-written step plan.
- Separate instructions, documents and inputs with XML tags. Put long documents first and the question last.
- Examples steer strongly: a few, varied, in `<example>` tags.
- State scope: whether to act or only advise, and which actions need approval.

## API changes that break old prompts (Claude)

- A prefilled last assistant turn returns 400 from the 4.6 models on. Use structured outputs, or ask for the format.
- `budget_tokens` returns 400 from the 4.7 models on. Use adaptive thinking and `output_config.effort`; thinking is on by default on Claude 5 models, so leave room in `max_tokens` and read content blocks by `type`.
- Do not ask the model to write its reasoning out (for example in `<thinking>` tags) on models with safety classifiers; it may decline.
- Append assistant turns unchanged, thinking blocks included.

## Test

Build the test cases from real inputs and failures, change one thing at a time, and re-run them on every model change. Remove instructions that no longer change the result.
