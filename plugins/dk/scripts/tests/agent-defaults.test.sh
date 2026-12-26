#!/usr/bin/env bash
# agent-defaults.test.sh — every agent file sets its own default model and effort, because nothing
# else decides them (dev-kit-core's references/model-routing.md). A missing or misspelled value makes
# the agent fall back to the session's settings without any error, so this runs on the real files.
#
# Exit 0 = all assertions passed.

set -u

ROOT="$(cd "$(dirname "$0")/../../../.." && pwd)"
FAIL=0
pass() { printf 'ok   — %s\n' "$1"; }
fail() { printf 'FAIL — %s\n' "$1"; FAIL=1; }
check() { if [ "$2" = "0" ]; then pass "$1"; else fail "$1${3:+ ($3)}"; fi; }

# Prints one line per problem in the agent file $1.
problems() {
  awk -v name="$(basename "$1")" '
    NR == 1 && $0 != "---" { print name ": no frontmatter"; exit }
    NR > 1 && $0 == "---"  { closed = 1; exit }
    /^model:/  { models++;  model = $0;  sub(/^model:[ \t]*/, "", model);   sub(/[ \t]+$/, "", model) }
    /^effort:/ { efforts++; effort = $0; sub(/^effort:[ \t]*/, "", effort); sub(/[ \t]+$/, "", effort) }
    END {
      if (models != 1 || model !~ /^(haiku|sonnet|opus)$/)
        print name ": model must be set once, to haiku, sonnet or opus (got \"" model "\")"
      if (efforts != 1 || effort !~ /^(low|medium|high)$/)
        print name ": effort must be set once, to low, medium or high (got \"" effort "\")"
      if (NR > 1 && !closed) print name ": frontmatter is not closed"
    }' "$1"
}

COUNT=0
BAD=""
for f in "$ROOT"/plugins/*/agents/*.md; do
  [ -e "$f" ] || continue
  COUNT=$((COUNT + 1))
  BAD="$BAD$(problems "$f")"
done
[ "$COUNT" -gt 0 ]; check "agent files were found" "$?"
[ -z "$BAD" ]; check "all $COUNT agents set a valid model and an effort no higher than high" "$?" "$BAD"

# The check itself must catch each kind of mistake.
WORK="$(mktemp -d)"
trap 'rm -rf "$WORK"' EXIT
expect_bad() {  # expect_bad <what> <frontmatter lines>
  printf -- '---\nname: x\n%b---\nmodel: opus\neffort: high\n' "$2" > "$WORK/x.md"
  [ -n "$(problems "$WORK/x.md")" ]; check "rejects $1" "$?"
}
expect_bad "an effort above high"  'model: opus\neffort: xhigh\n'
expect_bad "a missing effort"      'model: opus\n'
expect_bad "a missing model"       'effort: low\n'
expect_bad "a full model ID"       'model: claude-opus-5-6\neffort: medium\n'

# The agents that no risk level lowers are named in model-routing.md. They must exist and must not
# start low.
for name in security-auditor penetration-tester verifier code-review-gate; do
  f="$ROOT/plugins/dev-kit-core/agents/$name.md"
  grep -q '^model: opus$' "$f" 2>/dev/null && grep -qE '^effort: (medium|high)$' "$f"
  check "$name defaults to opus at medium or high" "$?"
done

[ "$FAIL" = 0 ] && echo "PASS — agent-defaults" || echo "FAIL — agent-defaults"
exit "$FAIL"
