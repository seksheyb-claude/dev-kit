---
description: Pre-mortem or red-team of the spec, after the scope gate.
gate: auto
precondition: case "$(grep '^premortem:' docs/milestones/<M>/OPTIONS.md 2>/dev/null | tr -d '[:space:]')" in premortem:on) true;; premortem:off) false;; *) (exit 2);; esac
asks: "Is this spec unusually high-stakes — new architecture, a security/payments/auth surface, or a bet-the-company scope call?"
---
Use the the-fool skill in pre-mortem or red-team mode against the spec and the posture that
spec-review-cpo locked. If it changes the spec, run the scope gate again.
