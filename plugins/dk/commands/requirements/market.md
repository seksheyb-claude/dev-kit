---
description: Market-sizing, competitive, or trends research for the milestone.
argument-hint: "[M]"
gate: auto
precondition: 'case "$(awk "/^market:/{print \$2 \$3}" docs/milestones/<M>/OPTIONS.md 2>/dev/null)" in on) true;; off) false;; *) echo "no market answer in OPTIONS.md: ask the operator" >&2; exit 2;; esac'
asks: "Is a product-direction, sizing, or competitive call genuinely open?"
---
Use the `dev-kit-core:market-researcher` agent for milestone <M>, naming its focus: market-sizing, competitive, or
trends. It can run beside the assumption-mapping skill; they write different files. It must return
before the scope gate, which reads its report. Commit the report.
Model and effort: agent defaults, adjusted for this phase's risk per $(dev-kit-core-root)/references/model-routing.md.
