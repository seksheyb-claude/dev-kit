#!/usr/bin/env bash
# Test for dk-pre-search-graph-hint.sh. Exit 0 = every assertion passed.
#
# The hook cannot be exercised without a live session, so each case pipes a synthetic
# PreToolUse payload to stdin against a fixture repo in a temp dir, and asserts on stdout
# plus exit code. TMPDIR is redirected too — dk_once writes its per-session marker there,
# and a test that leaked markers into the real /tmp would pass once and fail forever after.

HOOK="$(cd "$(dirname "$0")/.." && pwd)/dk-pre-search-graph-hint.sh"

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

# fixture <name> [--no-state] [--off] [--no-graph] → prints the repo path
fixture() {
  local name="$1"; shift
  local dir="$WORK/repos/$name" state=1 flag="" graph=1
  for a in "$@"; do
    case "$a" in
      --no-state) state="" ;;
      --off) flag=1 ;;
      --no-graph) graph="" ;;
    esac
  done
  mkdir -p "$dir"
  [ -n "$state" ] && printf 'next: discover:map\n' > "$dir/.dk-state"
  [ -n "$state" ] && [ -n "$flag" ] && printf 'graphify: off\n' >> "$dir/.dk-state"
  [ -n "$graph" ] && { mkdir -p "$dir/docs/state/graphs"; printf '{"nodes":[]}' > "$dir/docs/state/graphs/graph.json"; }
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

# 1. Not a dk project — invariant 1.
assert_silent "no .dk-state → silent, exit 0" "$(payload "$(fixture nostate --no-state)" s1)"

# 2. Kill switch — invariant 3.
assert_silent "graphify: off → silent, exit 0" "$(payload "$(fixture off --off)" s2)"

# 3. Unparseable payload — invariant 2.
assert_silent "malformed JSON stdin → silent, exit 0" '{"session_id": "s3", cwd'
assert_silent "empty stdin → silent, exit 0" ''

# 4. Nothing to point at.
assert_silent "no graph.json → silent, exit 0" "$(payload "$(fixture nograph --no-graph)" s4)"

# 5. Happy path, then the once-per-session suppression that is the whole point of the hook.
HAPPY="$(fixture happy)"
assert_emits "first Glob with a graph → emits the report hint" \
  "$(payload "$HAPPY" sess-A)" "docs/state/graphs/GRAPH_REPORT.md"
assert_emits "emitted envelope is a PreToolUse hookSpecificOutput" \
  "$(payload "$HAPPY" sess-B)" '"hookEventName":"PreToolUse"'
assert_silent "second identical call, same session → silent" "$(payload "$HAPPY" sess-A)"
assert_silent "third call, same session, Grep instead of Glob → still silent" \
  "$(payload "$HAPPY" sess-A Grep)"

# 6. The marker is per-session, so a new session (e.g. after /clear) gets told again.
assert_emits "different session id → emits again" \
  "$(payload "$HAPPY" sess-C)" "docs/state/graphs/GRAPH_REPORT.md"

# Bash searches. Current Claude Code searches through Bash on macOS/Linux/WSL.
bash_payload() { # <cwd> <session_id> <command>
  CWD="$1" SID="$2" CMD="$3" node -e '
    process.stdout.write(JSON.stringify({
      session_id: process.env.SID,
      cwd: process.env.CWD,
      hook_event_name: "PreToolUse",
      tool_name: "Bash",
      tool_input: { command: process.env.CMD }
    }));'
}

BASHFIX="$(fixture bashcalls)"
n=0
# Silent cases share ONE session, so the assertion after them proves none used up the marker.
while IFS= read -r cmd; do
  assert_silent "Bash non-search silent: $cmd" "$(bash_payload "$BASHFIX" bash-quiet "$cmd")"
done <<'CMDS'
ls -la
npm test
npm test | grep FAIL
git log --oneline | grep fix
ps aux | rg node | head
npm run build 2>&1 | grep -i error
command -v rg
grep --version
echo "run grep -r foo ."
git commit -m "fix: find the race; grep was wrong"
grep -q x <<< "$value"
find . -name '*.pyc' -delete
CMDS
assert_silent "Bash non-search silent: heredoc body" \
  "$(bash_payload "$BASHFIX" bash-quiet $'cat > notes.md <<\'EOF\'\ngrep -r foo .\nEOF')"
assert_emits "non-search calls left the marker unused" \
  "$(bash_payload "$BASHFIX" bash-quiet 'grep -rn TODO src')" "docs/state/graphs/GRAPH_REPORT.md"
assert_silent "Bash search, same session → once only" \
  "$(bash_payload "$BASHFIX" bash-quiet 'rg TODO')"

while IFS= read -r cmd; do
  n=$((n + 1))
  assert_emits "Bash search fires: $cmd" "$(bash_payload "$BASHFIX" "bash-hit-$n" "$cmd")" "docs/state/graphs/GRAPH_REPORT.md"
done <<'CMDS'
grep -r foo .
rg "createSession" src/
find . -name '*.ts'
cd web && grep -rn useAuth src | head -20
git grep -n TODO
git -C api grep handler
LC_ALL=C /usr/bin/grep -R x .
git ls-files | xargs grep -l foo
files=$(find src -type f)
if grep -q x package.json; then echo y; fi
ls; rg foo 2>/dev/null
CMDS
assert_emits "Bash search fires: after a heredoc" \
  "$(bash_payload "$BASHFIX" bash-hd $'cat > a <<EOF\nhi\nEOF\nrg foo')" "docs/state/graphs/GRAPH_REPORT.md"

# The milestone's graph setting.
OPT="$(fixture options)"
printf 'milestone: v2\nphase: 02\n' >> "$OPT/.dk-state"
mkdir -p "$OPT/docs/milestones/v2"
printf '### Phase 1: A\n### Phase 2: B\n### Phase 2.1: C\n' > "$OPT/docs/milestones/v2/ROADMAP.md"
assert_emits "no OPTIONS.md → as before" "$(payload "$OPT" opt-none)" "GRAPH_REPORT.md"
options() { printf 'market: off\ngraph: %s\n' "$1" > "$OPT/docs/milestones/v2/OPTIONS.md"; }
options off; assert_silent "graph: off → silent" "$(payload "$OPT" opt-off)"
[ ! -e "$TMPDIR/dk-graph-hint-opt-off" ]; if [ $? -eq 0 ]; then report ok "silent for off leaves the marker unused"; else report fail "silent for off leaves the marker unused"; fi
options on; assert_emits "same session, graph: on → emits" "$(payload "$OPT" opt-off)" "GRAPH_REPORT.md"
options compare
assert_silent "compare, second phase → off" "$(payload "$OPT" opt-cmp-2)"
sed -i.bak 's/^phase: 02/phase: 2.1/' "$OPT/.dk-state"
assert_emits "compare, third phase → on" "$(payload "$OPT" opt-cmp-3)" "GRAPH_REPORT.md"
printf 'market: off\n' > "$OPT/docs/milestones/v2/OPTIONS.md"
assert_silent "OPTIONS.md without a graph line → off" "$(payload "$OPT" opt-noline)"

printf '\n%d passed, %d failed\n' "$PASS" "$FAIL"
[ "$FAIL" -eq 0 ]
