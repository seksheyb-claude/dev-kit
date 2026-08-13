#!/usr/bin/env bash
# Test for dk-pre-search-wiki-hint.sh. Exit 0 = every assertion passed.
#
# The hook cannot be exercised without a live session, so each case pipes a synthetic
# PreToolUse payload to stdin against a fixture repo in a temp dir, and asserts on stdout
# plus exit code. TMPDIR is redirected too — dk_once writes its per-session marker there,
# and a test that leaked markers into the real /tmp would pass once and fail forever after.

HOOK="$(cd "$(dirname "$0")/.." && pwd)/dk-pre-search-wiki-hint.sh"

WORK="$(mktemp -d)"
trap 'rm -rf "$WORK"' EXIT
export TMPDIR="$WORK/markers"
mkdir -p "$TMPDIR"

PASS=0
FAIL=0

report() { # <ok|fail> <name> [detail]
  if [ "$1" = ok ]; then
    PASS=$((PASS + 1)); printf 'ok   %s\n' "$2"
  else
    FAIL=$((FAIL + 1)); printf 'FAIL %s%s\n' "$2" "${3:+ — $3}"
  fi
}

# fixture <name> [--no-state] [--off] [--no-vault] [--empty-vault] [--retrieve] → repo path
fixture() {
  local name="$1"; shift
  local dir="$WORK/repos/$name" state=1 flag="" vault=1 pages=1 retrieve=""
  for a in "$@"; do
    case "$a" in
      --no-state) state="" ;;
      --off) flag=1 ;;
      --no-vault) vault="" ;;
      --empty-vault) pages="" ;;
      --retrieve) retrieve=1 ;;
    esac
  done
  mkdir -p "$dir"
  [ -n "$state" ] && printf 'next: build:waves\n' > "$dir/.dk-state"
  [ -n "$state" ] && [ -n "$flag" ] && printf 'wiki: off\n' >> "$dir/.dk-state"
  if [ -n "$vault" ]; then
    mkdir -p "$dir/wiki"
    [ -n "$pages" ] && printf -- '---\ntype: 1\nstatus: active\n---\n\nRedis over LISTEN/NOTIFY.\n' \
      > "$dir/wiki/session-store.md"
  fi
  if [ -n "$retrieve" ]; then
    mkdir -p "$dir/docs/state/wiki-tools/.vault-meta/bm25"
    printf '{"docs":1}' > "$dir/docs/state/wiki-tools/.vault-meta/bm25/index.json"
  fi
  printf '%s' "$dir"
}

payload() { # <cwd> <session_id> [tool_name]
  CWD="$1" SID="$2" TOOL="${3:-Glob}" node -e '
    process.stdout.write(JSON.stringify({
      session_id: process.env.SID,
      cwd: process.env.CWD,
      hook_event_name: "PreToolUse",
      tool_name: process.env.TOOL,
      tool_input: { pattern: "**/*.ts" }
    }));'
}

run() { OUT="$(printf '%s' "$1" | bash "$HOOK" 2>/dev/null)"; RC=$?; }

assert_silent() { # <name> <payload>
  run "$2"
  if [ -n "$OUT" ]; then report fail "$1" "expected no output, got: $OUT"
  elif [ "$RC" -ne 0 ]; then report fail "$1" "expected exit 0, got $RC"
  else report ok "$1"; fi
}

assert_emits() { # <name> <payload> <substring>
  run "$2"
  if [ "$RC" -ne 0 ]; then report fail "$1" "expected exit 0, got $RC"
  # `--` because an expected substring may itself start with a dash.
  elif ! printf '%s' "$OUT" | grep -qF -- "$3"; then report fail "$1" "output missing '$3': ${OUT:-<empty>}"
  else report ok "$1"; fi
}

assert_lacks() { # <name> <payload> <substring>
  run "$2"
  if [ "$RC" -ne 0 ]; then report fail "$1" "expected exit 0, got $RC"
  elif printf '%s' "$OUT" | grep -qF -- "$3"; then report fail "$1" "output should not contain '$3'"
  else report ok "$1"; fi
}

# 1. Not a dk project — invariant 1.
assert_silent "no .dk-state → silent, exit 0" "$(payload "$(fixture nostate --no-state)" s1)"

# 2. Kill switch — invariant 3. Shares `wiki: off` with the queue hooks by contract.
assert_silent "wiki: off → silent, exit 0" "$(payload "$(fixture off --off)" s2)"

# 3. Unparseable payload — invariant 2.
assert_silent "malformed JSON stdin → silent, exit 0" '{"session_id": "s3", cwd'
assert_silent "empty stdin → silent, exit 0" ''

# 4. Nothing to point at — the two ordinary no-vault states, not defensive edge cases.
assert_silent "no wiki/ directory → silent, exit 0" \
  "$(payload "$(fixture novault --no-vault)" s4)"
assert_silent "wiki/ exists but holds no notes yet → silent, exit 0" \
  "$(payload "$(fixture emptyvault --empty-vault)" s5)"

# 5. Happy path, unprovisioned: the skill is the read path until setup-retrieve.sh has run.
HAPPY="$(fixture happy)"
assert_emits "first Glob with a populated vault → emits the hint" \
  "$(payload "$HAPPY" sess-A)" "claude-obsidian:wiki-query"
assert_emits "hint says what the vault holds that grep cannot find" \
  "$(payload "$HAPPY" sess-B)" "rejected"
assert_emits "emitted envelope is a PreToolUse hookSpecificOutput" \
  "$(payload "$HAPPY" sess-C)" '"hookEventName":"PreToolUse"'

# 6. Once per session — the whole point of the hook. An execution wave searches dozens of times.
assert_silent "second identical call, same session → silent" "$(payload "$HAPPY" sess-A)"
assert_silent "third call, same session, Grep instead of Glob → still silent" \
  "$(payload "$HAPPY" sess-A Grep)"

# 7. The marker is per-session, so a new session (e.g. after /clear) gets told again.
assert_emits "different session id → emits again" \
  "$(payload "$HAPPY" sess-D)" "claude-obsidian:wiki-query"

# 8. Provisioned: feature detection picks the chunk-level path and drops the skill fallback.
# Naming both would leave the agent to guess, and the skill re-reads whole pages.
PROV="$(fixture provisioned --retrieve)"
assert_emits "provisioned vault names retrieve.py" \
  "$(payload "$PROV" sess-E)" "docs/state/wiki-tools/scripts/retrieve.py"
assert_lacks "provisioned vault drops the wiki-query fallback" \
  "$(payload "$PROV" sess-F)" "claude-obsidian:wiki-query"

# 9. Staleness. Drift is the normal state — the drain writes notes every session and the index
# rebuilds on demand — and the failure is silent, so the hint has to name it.
STALE="$(fixture stale --retrieve)"
touch -d '2020-01-01' "$STALE/docs/state/wiki-tools/.vault-meta/bm25/index.json"
assert_emits "a note newer than the index → hint says to rebuild" \
  "$(payload "$STALE" sess-G)" "Re-run"
assert_emits "stale hint still names the query command" \
  "$(payload "$STALE" sess-H)" "retrieve.py"

FRESH="$(fixture fresh --retrieve)"
touch "$FRESH/docs/state/wiki-tools/.vault-meta/bm25/index.json"
assert_lacks "an index newer than every note → no rebuild noise" \
  "$(payload "$FRESH" sess-I)" "Re-run"

printf '\n%d passed, %d failed\n' "$PASS" "$FAIL"
[ "$FAIL" -eq 0 ]
