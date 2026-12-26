#!/usr/bin/env bash
# dk-pre-search-wiki-hint.sh — PreToolUse(Glob|Grep|Bash). The READ end of the wiki queue.
#
# The vault holds what the code does not: the alternatives that lost, the diagnosis behind a fix, the
# incident behind a constraint, findings already dismissed. dk-session-start-orient.sh points at it
# for the next step, but searches run for hours after that, when nothing in context mentions it.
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

# No vault, or no notes in it yet: nothing to point at.
[ -n "$(dk_vault)" ] || exit 0

dk_once wiki-hint || exit 0

dk_emit PreToolUse "dk wiki: this project has a vault of reasoning that searching the code will not find:
alternatives a decision rejected and why, the diagnosis behind a fix, the incident that produced a
constraint, and findings already dismissed as false positives.

Use the \`dev-kit-core:vault-query\` skill before reconstructing a past decision, re-diagnosing a bug
or re-raising a finding. For what the code does, keep searching. One-time reminder for this session."
exit 0
