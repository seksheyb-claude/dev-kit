#!/usr/bin/env bash
# dk-pre-search-wiki-hint.sh — PreToolUse(Glob|Grep|Bash). The READ end of the wiki queue.
#
# The vault's write end is fully wired — dk-post-write-wiki-queue.sh queues the artifact,
# dk-stop-wiki-drain.sh captures the reasoning behind it, dk-session-start-orient.sh backstops
# what slipped. Nothing read it back. A vault that is only ever written to is a cost with no
# return, and the six note types exist precisely because that content is NOT recoverable from
# the repo: the alternatives that lost, the diagnosis behind a fix, the incident behind a
# constraint, a finding already dismissed as a false positive.
#
# WHY a search hook rather than a command step, exactly as dk-pre-search-graph-hint.sh argues:
# dk-session-start-orient.sh already names the note types the NEXT step could use, but that
# sentence dies with the turn it lands in. Searches (Glob, Grep, or grep/rg/find through Bash)
# then run constantly through steps 8-10
# — build waves, debug, the review loop — hours later, on the far side of a /clear. By then
# nothing in context says a vault exists, so the agent re-derives from source what somebody
# already wrote down. That is the gap a command step cannot cover and a tool-triggered hook can.
#
# Advisory only: never blocks a search, never rewrites it. Fires at most ONCE per session, for
# the same reason as the graph hint — the same sentence on every one of dozens of searches is
# pollution and gets tuned out.
#
# Contracts: ../CONTRACTS.md — "The six note types", "The read path".

. "$(dirname "$0")/lib/dk-common.sh"

dk_read_search_stdin
dk_guard
dk_is_search || exit 0
dk_flag_off wiki && exit 0

# No vault, or a vault with no notes in it yet, means nothing to point at. Silence, not a "you
# should build one" nudge — a search is the wrong moment to sell a capture layer the operator has
# not opted into.
[ -n "$(dk_vault)" ] || exit 0

dk_once wiki-hint || exit 0

# Two retrieval paths, and the hint must name the one that is actually provisioned — an agent
# told to run retrieve.py against a vault with no chunk index gets exit 10 and a wasted turn.
if dk_retrieve_ready; then
  HOW="Query it with \`python3 docs/state/wiki-tools/scripts/retrieve.py \"<your question>\" --top 5\`
(chunk-level; add --no-rerank when ollama is not running). Each hit carries absolute_path back to
the note."
  # Drift is normal — the drain writes notes every session, the index rebuilds on demand — but the
  # failure is silent, so it has to be said rather than left for the reader to notice.
  if dk_retrieve_stale; then
    HOW="$HOW
Notes have landed since the index was built, so it will not return them. Re-run
\`dk-wiki-retrieve-setup.sh\` from the dk plugin's bin/ (idempotent, seconds) before trusting a
miss as an absence."
  fi
else
  HOW="Query it with the \`claude-obsidian:wiki-query\` skill, scoped to the note types above
rather than as a whole-vault pull."
fi

dk_emit PreToolUse "dk wiki: this project has a vault, and it holds what the repo cannot — the
alternatives a decision rejected and why they lost, the diagnosis behind a fix, the incident that
produced a constraint, and findings already dismissed as false positives. Grep finds none of that:
it is reasoning, not code, and it was written down because it does not survive in the artifacts.

$HOW

Check it before reconstructing a past decision, re-diagnosing a fixed bug, or re-raising a finding.
For questions purely about what the code does, keep searching — that is what the graph and grep are
for. One-time reminder for this session."
exit 0
