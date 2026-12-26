#!/usr/bin/env bash
# dk-context.test.sh — tests for dk-context.js, the dk status line.
#
# Everything here is fixtures: a temp project with (or without) .dk-state.
# Exit 0 = all assertions passed.

HOOK="$(cd "$(dirname "$0")/.." && pwd)/dk-context.js"
FAIL=0

WORK="$(mktemp -d)"
trap 'rm -rf "$WORK"' EXIT

export TMPDIR="$WORK/tmp"
mkdir -p "$TMPDIR"

pass() { printf 'ok   — %s\n' "$1"; }
fail() { printf 'FAIL — %s\n' "$1"; FAIL=1; }

check() { # <name> <condition-result> [detail]
  if [ "$2" = "0" ]; then pass "$1"; else fail "$1${3:+ ($3)}"; fi
}

# ---------------------------------------------------------------- fixtures

PROJ="$WORK/proj"          # a live dk run
BARE="$WORK/bare"          # a repo with no .dk-state
mkdir -p "$PROJ" "$BARE"
cat > "$PROJ/.dk-state" <<'EOF'
stage: 7
mode: auto
milestone: v2
phase: 03
round: -
verdict: pass
next: "run plan:write for phase 03"
EOF

payload() { # <session-id> <cwd> [transcript]
  printf '{"session_id":"%s","cwd":"%s","transcript_path":"%s","hook_event_name":"PostToolUse","tool_name":"Bash"}' \
    "$1" "$2" "${3:-}"
}

sl_payload() { # <session-id> <cwd> <remaining-pct>
  printf '{"session_id":"%s","cwd":"%s","model":{"display_name":"Opus 5"},"context_window":{"remaining_percentage":%s,"total_tokens":1000000}}' \
    "$1" "$2" "$3"
}

# ---------------------------------------------------------------- 1. statusline

mkdir -p "$PROJ/.claude"
printf '2026-07-28T14:02:11Z\t1\tdocs/global/architecture/adr/0004-session-store.md\n' \
  > "$PROJ/.claude/dk-wiki-pending"
printf '2026-07-28T14:09:02Z\t1\tdocs/global/architecture/adr/0004-session-store.md\n' \
  >> "$PROJ/.claude/dk-wiki-pending"
printf '2026-07-28T14:11:40Z\t5\tdocs/milestones/v2/RETROSPECTIVE.md\n' \
  >> "$PROJ/.claude/dk-wiki-pending"

OUT="$(sl_payload s7 "$PROJ" 62 | node "$HOOK" --statusline 2>&1)"; RC=$?
check "statusline: renders the ctx percentage" \
  "$(echo "$OUT" | grep -q 'ctx 62%' && [ $RC -eq 0 ] && echo 0 || echo 1)" "rc=$RC out=$OUT"
check "statusline: renders model and position" \
  "$(echo "$OUT" | grep -q 'Opus 5' && echo "$OUT" | grep -q 'v2·phase 03' && echo 0 || echo 1)" "out=$OUT"
check "statusline: wiki queue counts unique paths" \
  "$(echo "$OUT" | grep -q 'wiki 2 pending' && echo 0 || echo 1)" "out=$OUT"
# ---------------------------------------------------------------- 2. statusline outside a dk run

OUT="$(sl_payload s8 "$BARE" 47 | node "$HOOK" --statusline 2>&1)"; RC=$?
check "statusline: no .dk-state → still renders model/ctx" \
  "$(echo "$OUT" | grep -q 'Opus 5' && echo "$OUT" | grep -q 'ctx 47%' && [ $RC -eq 0 ] && echo 0 || echo 1)" "rc=$RC out=$OUT"
check "statusline: no .dk-state → no position or wiki segment" \
  "$(echo "$OUT" | grep -q 'phase\|wiki' && echo 1 || echo 0)" "out=$OUT"

OUT="$(printf 'not json at all' | node "$HOOK" --statusline 2>&1)"; RC=$?
check "statusline: malformed payload → empty line, exit 0" \
  "$([ -z "$(echo "$OUT" | tr -d '[:space:]')" ] && [ $RC -eq 0 ] && echo 0 || echo 1)" "rc=$RC out=$OUT"

# ---------------------------------------------------------------- 3. nothing is said to Claude

# The former monitor guessed the window and stopped runs early. A project's settings may still call it.
printf '{"type":"assistant","message":{"usage":{"input_tokens":190000}}}\n' > "$WORK/t.jsonl"
OUT="$(payload s9 "$PROJ" "$WORK/t.jsonl" | node "$HOOK" --monitor 2>&1)"; RC=$?
check "--monitor → silent, exit 0, also at 190k tokens" "$([ -z "$OUT" ] && [ $RC -eq 0 ] && echo 0 || echo 1)" "rc=$RC out=$OUT"
OUT="$(payload s9 "$PROJ" | node "$HOOK" 2>&1)"; RC=$?
check "no mode flag → silent, exit 0" "$([ -z "$OUT" ] && [ $RC -eq 0 ] && echo 0 || echo 1)" "rc=$RC out=$OUT"
check "no hook runs it" "$(grep -q 'dk-context' "$(dirname "$HOOK")/hooks.json" && echo 1 || echo 0)"
check "it leaves no files behind" "$([ -z "$(ls -A "$TMPDIR")" ] && echo 0 || echo 1)" "$(ls -A "$TMPDIR")"

exit $FAIL
