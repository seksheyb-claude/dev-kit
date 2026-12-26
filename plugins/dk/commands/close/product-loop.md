---
description: Close the loop back to step 1's assumption bank with real usage evidence.
gate: auto
precondition: 'case "$(awk "/^product-loop:/{print \$2 \$3}" docs/milestones/<M>/OPTIONS.md 2>/dev/null)" in on) true;; off) false;; *) echo "no product-loop answer in OPTIONS.md: ask the operator" >&2; exit 2;; esac'
asks: "Run the product loop for this milestone? It needs user-facing changes with usage data behind them."
---
Close the loop back to step 1's assumption bank with real evidence, using the product lane
(`dev-kit-product`; if it is not loaded, enable it and stop: it loads in a new session). If there is
no usage data yet, say so and stop; do not estimate it.

In order, each feeding the next: ab-test-analysis on any experiment this milestone ran, then
cohort-analysis, then growth-loops. Then set the Status of each assumption in this milestone's
research/ASSUMPTIONS.md to `validated`, `invalidated` or `unknown`, with the evidence. If step 1 wrote no
such file, mark the spec's own Assumptions instead and say so. The result is input to the next milestone's scope.
Commit it on `milestone/<M>-close`.
