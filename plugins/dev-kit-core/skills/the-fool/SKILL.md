---
name: the-fool
description: Challenges a plan, decision, design or proposal before you commit to it. Use to play devil's advocate, run a pre-mortem, red-team a design, audit the evidence behind a claim, or question assumptions — "poke holes in this", "stress test this", "what could go wrong".
license: MIT
---

# The Fool

Find the strongest reasons why this could be wrong, then help to make it better. Three to five serious
challenges beat a long list; do not pad it with minor objections. Concede what holds up.

## Choose the mode

If the request or the calling command names a mode, use it. If it leaves a choice, take the one that fits
best and say why. Otherwise ask with `AskUserQuestion`, recommending one.

| Mode | Fits when | Method |
|---|---|---|
| **Expose my assumptions** | The idea is new or everyone agrees with it | Ask, do not argue. Find what is taken for granted, stated or not, and how sure each point is. For the riskiest, propose the cheapest test |
| **Argue the other side** | A choice between options is about to be made | Make the best case against it that a well-informed person would make. Then propose a position that settles the conflict: when each side is right, what comes first, or what is given up. "Do both" is not an answer |
| **Pre-mortem** | A plan, a launch, a migration | It is six months later and this has failed. Tell how |
| **Red team** | Security, money, rules that people could game | Choose the people who would attack or abuse it, and how |
| **Test the evidence** | The case rests on data or studies | For each claim, say what would prove it false, how good the evidence is, and what else could explain it |

## Work

1. State the position in its strongest form. If someone is there, check that it is fair.
2. Work through the mode, using the real documents and code.
3. Present the challenges and let the person answer before you conclude. If nobody can answer, mark each
   open point `DECISION NEEDED` and go on.
4. Close with the improved position and what should change. Offer a second mode only if the first opened a new
   kind of risk.

## Report

Start with the position and end with the recommended changes. In between:

- **Expose my assumptions:** assumption, stated or not, confidence. Then the questions, and a test for the riskiest.
- **Argue the other side:** the case against, where the two really conflict, the proposed position, what it gives
  up, and your confidence. Say so if the other side is stronger.
- **Pre-mortem:** each failure as a story with a trigger, a number or threshold, the chain of effects, how it was
  noticed, and the assumption behind it. Likelihood, impact, early sign and mitigation for each. "It did not
  scale" is not a story.
- **Red team:** attacker, what they want, what access they start with. Then the attacks in order of risk, with
  likelihood, impact and defence. Give High, Medium or Low. If there is not enough information to judge an
  attack, mark it **Unknown** rather than guessing. Never report an attack that you could not assess as one that
  the design survived. Include incentives that reward the wrong behaviour.
- **Test the evidence:** claim, what would disprove it, strength of the evidence (strong, moderate, weak, none),
  other explanations. Then whether the conclusion stands.
