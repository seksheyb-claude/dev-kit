#!/usr/bin/env bash
# Test for dk-vault.mjs, including the full capture path through the wiki hooks.
# Every case runs in a throwaway project. Exit 0 = all assertions passed.

set -u
HERE="$(cd "$(dirname "$0")/.." && pwd)"
HOOKS="$(cd "$HERE/../hooks" && pwd)"
export PATH="$HERE:$PATH"
W="$(mktemp -d)"; trap 'rm -rf "$W"' EXIT
export TMPDIR="$W/tmp"; mkdir -p "$TMPDIR"
export GIT_CONFIG_GLOBAL=/dev/null GIT_CONFIG_SYSTEM=/dev/null
FAILED=0
check() { if [ "$2" = "$3" ]; then echo "ok   $1"; else echo "FAIL $1 — expected [$2] got [$3]"; FAILED=1; fi; }
has()   { case "$OUT" in *"$2"*) echo "ok   $1" ;; *) echo "FAIL $1 — output lacks [$2]: $OUT"; FAILED=1 ;; esac; }
lacks() { case "$OUT" in *"$2"*) echo "FAIL $1 — output has [$2]"; FAILED=1 ;; *) echo "ok   $1" ;; esac; }

ADR=docs/global/architecture/adr/0004-session-store.md
project() { # project <name> — a dk project with one ADR; cds into it
  mkdir -p "$W/$1/$(dirname "$ADR")" "$W/$1/.claude"; cd "$W/$1" || exit 2
  echo 'stage: 4' > .dk-state; echo '# ADR' > "$ADR"
}
note() { # note <file> <type> <scope> <status> <source> [body]
  mkdir -p wiki
  { printf -- '---\ntype: %s\nscope: %s\nstatus: %s\n' "$2" "$3" "$4"
    [ -n "$5" ] && printf 'source: %s\n' "$5"
    printf -- '---\n\n# Note\n\n%s\n' "${6:-Reasoning.}"; } > "wiki/$1"
}
queue() { printf '2026-07-28T14:02:11Z\t%s\t%s\n' "$1" "$2" >> .claude/dk-wiki-pending; }
waiting() { grep -c '[^[:space:]]' .claude/dk-wiki-pending; }
vault() { OUT="$(dk-vault.mjs "$@" 2>&1)"; RC=$?; }
hook() { # hook <script> <event> [file_path] [session]
  OUT="$(EVT="$2" FP="${3:-}" SID="${4:-s1}" node -e '
    const e = process.env, o = { session_id: e.SID, cwd: process.cwd(), hook_event_name: e.EVT };
    if (e.FP) { o.tool_name = "Write"; o.tool_input = { file_path: e.FP }; }
    process.stdout.write(JSON.stringify(o));' | bash "$HOOKS/$1")"; RC=$?
}

# --- init
project init
vault init; check "init exits 0" 0 "$RC"
[ -f wiki/index.md ]; check "init writes the index" 0 "$?"
echo mine > wiki/index.md; vault init; check "init never overwrites" mine "$(cat wiki/index.md)"
vault check; check "index-only vault: exit 3" 3 "$RC"; has "index-only vault says so" "NO NOTES CHECKED"; lacks "never reads as a pass" "PASS"
mkdir "$W/init/sub"; cd "$W/init/sub"; vault check; check "finds the root from a subdirectory" 3 "$RC"

project foreignvault; mkdir -p wiki; echo x > wiki/hot.md; vault init
[ ! -e wiki/index.md ]; check "init adds nothing to an existing vault" 0 "$?"

project novault; vault check; check "no vault: exit 3" 3 "$RC"
vault; check "no command: exit 2" 2 "$RC"
vault saved; check "saved without a note: exit 2" 2 "$RC"
vault check --all; check "unknown option: exit 2" 2 "$RC"

# --- the capture path, starting with no vault at all
project capture
hook dk-post-write-wiki-queue.sh PostToolUse "$PWD/$ADR"
check "first artifact is queued with no wiki/" 1 "$(waiting)"
hook dk-stop-wiki-drain.sh Stop; has "Stop asks for it" "$ADR"
hook dk-stop-wiki-drain.sh Stop; check "unchanged artifact is not asked for again" "" "$OUT"
vault init
note session-store.md 1 project active "$ADR"
hook dk-post-write-wiki-queue.sh PostToolUse "$PWD/wiki/session-store.md"
check "clearing from the hook is silent" "" "$OUT"
check "writing the note clears the entry" 0 "$(waiting)"
hook dk-stop-wiki-drain.sh Stop "" s2; check "saved entry is not asked for in a new session" "" "$OUT"
hook dk-session-start-orient.sh SessionStart "" s3; lacks "nor at SessionStart" "Unsaved"
sleep 1; hook dk-post-write-wiki-queue.sh PostToolUse "$PWD/$ADR"
hook dk-stop-wiki-drain.sh Stop; has "a later change is asked for" "$ADR"

project off; echo 'wiki: off' >> .dk-state; queue 1 "$ADR"
hook dk-stop-wiki-drain.sh Stop; check "wiki: off: drain is silent" "" "$OUT"
note n.md 1 project active "$ADR"
hook dk-post-write-wiki-queue.sh PostToolUse "$PWD/wiki/n.md"; check "wiki: off: queue untouched" 1 "$(waiting)"

# --- saved
project saved
queue 1 "$ADR"; queue 5 docs/milestones/v2/RETROSPECTIVE.md; queue 1 "$ADR"
note a.md 1 project active "$ADR"
vault check wiki/a.md; check "check never touches the queue" 3 "$(waiting)"
vault saved wiki/a.md; check "saved exits 0" 0 "$RC"
check "saved clears every line for the path, and only that path" 1 "$(waiting)"
grep -q RETROSPECTIVE .claude/dk-wiki-pending; check "unsaved entry kept" 0 "$?"
queue 6 docs/x.md; check "entries still append after a clear" 2 "$(waiting)"

project savedbad; queue 1 "$ADR"
note a.md 1 project active "$ADR" "See [[nowhere]]."
vault saved wiki/a.md; check "failing note: exit 1" 1 "$RC"; check "failing note clears nothing" 1 "$(waiting)"
vault saved wiki/none.md; check "missing note: exit 1" 1 "$RC"; check "missing note clears nothing" 1 "$(waiting)"
note a.md 1 project active ""; vault saved wiki/a.md; check "saving without a source: exit 1" 1 "$RC"
printf 'no frontmatter\n' > wiki/a.md; vault saved wiki/a.md; check "saving without a type: exit 1" 1 "$RC"
cd "$W/savedbad/docs"; vault saved ../wiki/a.md; has "note path relative to the cwd" "missing \`type\`"

project multi; mkdir -p docs/state/debug/resolved; echo x > docs/state/debug/resolved/bug.md
queue 1 "$ADR"; queue 2 docs/state/debug/bug.md
mkdir wiki; printf -- '---\ntype: 2 # post-mortem\nscope: project\nstatus: active\nsource:\n  - %s\n  - docs/state/debug/bug.md\n---\n' "$ADR" > wiki/m.md
vault saved wiki/m.md; check "source list and a debug file moved to resolved/ pass" 0 "$RC"; check "both entries cleared" 0 "$(waiting)"

# --- skip
project skip; REVIEW=docs/milestones/v2/phases/03-auth/reviews/REVIEW.md
queue 6 "$REVIEW"; queue 1 "$ADR"; queue 6 "$REVIEW"
vault skip "$REVIEW"; check "skip exits 0" 0 "$RC"; has "skip names it" "skipped: $REVIEW"
check "skip clears every line for the path, and only that path" 1 "$(waiting)"
[ ! -e wiki ]; check "skip writes no vault or note" 0 "$?"
hook dk-stop-wiki-drain.sh Stop; lacks "a skipped artifact is not asked for" "$REVIEW"
hook dk-post-write-wiki-queue.sh PostToolUse "$PWD/$REVIEW"
check "a later edit queues it again" 2 "$(waiting)"
hook dk-stop-wiki-drain.sh Stop "" s2; has "and it is asked for again" "$REVIEW"
vault skip docs/none.md "$PWD/$ADR"; check "unknown artifact: exit 1" 1 "$RC"; has "and is named" "docs/none.md: not in the queue"
check "the known one is still skipped, given as an absolute path" 1 "$(waiting)"
mkdir sub; cd sub; vault skip "../$REVIEW"; cd ..; check "path relative to the cwd" 0 "$(waiting)"
vault skip; check "skip without an artifact: exit 2" 2 "$RC"

# --- field and link checks over a whole vault
project fields
note good.md 1 v2/phase-03 active "$ADR" 'See [[Good#Note|this]], [[old]], `[[code]]` and [[sub/page]].'
note old.md 3 v2 "superseded-by [[good]]" "$ADR"
mkdir -p wiki/sub; printf -- '---\ntype: concept\n---\n[[gone]]\n' > wiki/sub/page.md; echo '[[also gone]]' > wiki/log.md
note legacy.md 1 project active ""
vault check; check "valid vault: exit 0" 0 "$RC"; has "foreign notes are not counted" "PASS: 3 note(s)"
note b1.md 7 project active "$ADR";        vault check; has "type out of range" "type must be 1-6"
note b1.md 1 "v2/phase-02.1" active "$ADR";  vault check; lacks "an inserted phase is a valid scope" "scope must be"
note b1.md 1 "v2 phase 3" active "$ADR";   vault check; has "bad scope" "scope must be"
note b1.md 1 project done "$ADR";          vault check; has "bad status" "status must be"
note b1.md 1 project "superseded-by [[nope]]" "$ADR"; vault check; has "superseded target missing" "superseded by a note that does not exist"
note b1.md 1 project active ../secret.md;  vault check; has "source outside the project" "source must be a path"
printf -- '---\ntype: 1\n---\n' > wiki/b1.md; vault check; has "missing scope" 'missing `scope`'; has "missing status" 'missing `status`'
check "problems: exit 1" 1 "$RC"

# --- archived sources
project archive; SRC=docs/milestones/v2/RETROSPECTIVE.md; mkdir -p docs/milestones/v2; echo r > "$SRC"
G="git -c user.name=t -c user.email=t@t -c commit.gpgsign=false"
$G init -q; $G add -A; $G commit -qm one
note r.md 5 v2 active "$SRC"
mkdir -p docs/archive; mv docs/milestones/v2 docs/archive/v2
vault check; check "source moved, not yet committed: exit 0" 0 "$RC"; has "and is reported as archived" "archived: wiki/r.md"
$G add -A; $G commit -qm two; vault check; check "source moved and committed: exit 0" 0 "$RC"
note typo.md 5 v2 active docs/milestones/v2/RETRO.md
vault check; check "source git never saw: exit 1" 1 "$RC"; has "and is named" "typo.md: source file not found"
rm wiki/typo.md
git clone -q --depth 1 "file://$PWD" "$W/shallow"; cd "$W/shallow"; vault check
check "shallow clone: exit 0" 0 "$RC"; has "shallow clone reports it unverified" "unverified:"

exit $FAILED
