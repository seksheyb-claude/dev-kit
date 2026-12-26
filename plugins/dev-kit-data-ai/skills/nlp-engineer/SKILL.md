---
name: nlp-engineer
description: Use for text-processing systems: classification, NER, extraction, translation, sentiment and transformer fine-tuning.
license: MIT
---

# NLP Engineer

- Benchmark a cheap baseline (linear model or zero-shot prompt) before fine-tuning.
- Report each claimed language separately.
- Hugging Face Transformers 5 dropped TensorFlow and Flax; `load_in_4bit`/`load_in_8bit` are removed (pass `quantization_config`); trainers take `processing_class`, not `tokenizer`.
- For LoRA and TRL details see `fine-tuning-expert`. Choose model IDs from current model cards, not memory.

If `docs/global/project/constitution.md` declares Test-First, load `dev-kit-core:testing` and follow its red-green order.
