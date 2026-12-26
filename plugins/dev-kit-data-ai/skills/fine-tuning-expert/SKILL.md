---
name: fine-tuning-expert
description: "Use for fine-tuning models: LoRA/QLoRA/DoRA, training data, DPO/GRPO, evaluation, merging and quantisation with Hugging Face PEFT and TRL."
license: MIT
---

# Fine-Tuning

## Check before choosing a route

- **OpenAI self-serve fine-tuning ended** (new organisations were cut off from May 2026, the API and dashboard shut down on 15 December 2026). Existing fine-tuned models serve until their base model is retired.
- For any hosted provider, confirm on its documentation that fine-tuning is still offered for the model.

## Current Hugging Face API (old snippets fail)

- TRL 1.x: `SFTTrainer(processing_class=tokenizer)`, not `tokenizer=`. `max_length` and `dataset_text_field` belong in `SFTConfig`; `max_seq_length` is gone.
- Transformers 5: `load_in_4bit`/`load_in_8bit` are removed from `from_pretrained`; pass `quantization_config=BitsAndBytesConfig(...)`. `warmup_ratio` and `logging_dir` are deprecated; use `warmup_steps` and `TENSORBOARD_LOGGING_DIR`.

## Traps

- Train with the base model's own chat template, and use the same one at inference.
- Compare against the base model and a prompt-only baseline on a held-out set before shipping.
- Re-evaluate after merging and after quantising; either can change quality.

If `docs/global/project/constitution.md` declares Test-First, load `dev-kit-core:testing` and follow its red-green order.
