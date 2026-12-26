---
description: Codify a workflow this milestone repeated by hand; rehearse a failure mode nobody had rehearsed.
gate: auto
precondition: 'case "$(awk "/^followups:/{print \$2 \$3}" docs/milestones/<M>/OPTIONS.md 2>/dev/null)" in on) true;; off) false;; *) echo "no followups answer in OPTIONS.md: ask the operator" >&2; exit 2;; esac'
asks: "Run the follow-ups for this milestone: turn a workflow we kept repeating by hand into a skill, and rehearse a failure mode nobody had rehearsed?"
---
Look through this milestone's record (retrospective if written, phase summaries, postmortems) for the two
triggers below. Run the halves that have one, side by side. If neither does, say so and stop.

**A workflow repeated by hand.** Use Anthropic's `skill-creator` skill to turn it into a skill in this
project's `.claude/skills/`. If it is not installed, tell me how to add it and give me the workflow as a
short outline instead.

**An unrehearsed failure mode.** Use the chaos-engineer skill in its game-day mode to rehearse it, and
verify that the alerting and recovery you just tuned fire under it.

Commit the result on `milestone/<M>-close`.
