#!/usr/bin/env bash
# Behaviour test for plugins/dev-kit-core/scripts/review-coverage.mjs on a throwaway repository: every
# commit is in a review record or reported, and a final gate record stops holding when code changes.
#
# Usage: bash scripts/checks/review-coverage-guards.sh
set -uo pipefail
TOOL="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)/plugins/dev-kit-core/scripts/review-coverage.mjs"
TMP="$(mktemp -d)" || exit 1
trap 'rm -rf "$TMP"' EXIT
cd "$TMP" || exit 1
export GIT_AUTHOR_NAME=t GIT_AUTHOR_EMAIL=t@t GIT_COMMITTER_NAME=t GIT_COMMITTER_EMAIL=t@t GIT_CONFIG_GLOBAL=/dev/null
fail=0

commit() { mkdir -p "$(dirname "$1")"; printf '%s\n' "$2" >>"$1"; git add -A; git commit -qm "$2"; git rev-parse HEAD; }
# record <phase>/<round-n|.> <diff_base> <reviewed_sha> [complete] [P1]
record() {
  local dir="docs/milestones/v1/phases/${1%%/*}/reviews/${1#*/}"; mkdir -p "$dir"
  printf '{"diff_base":"%s","reviewed_sha":"%s","complete":%s,"counts":{"P0":0,"P1":%s}}' "$2" "$3" "${4:-true}" "${5:-0}" >"$dir/findings.json"
  git add -A; git commit -qm "docs: record $1"
}
# gate <verdict> <sha> [open_threats] [not_run] [failed_lanes]
gate() {
  mkdir -p docs/milestones/v1/reports
  printf '{"verdict":"%s","sha":"%s","open_threats":[%s],"not_run":[%s],"failed_lanes":[%s]}' "$1" "$2" "${3:-}" "${4:-}" "${5:-}" >docs/milestones/v1/reports/final-gate.json
  git add -A; git commit -qm "docs: final gate"
}
# expect <name> <js expression over the output r>
expect() {
  local out; out="$(node "$TOOL" main 2>&1)"
  if node -e 'const r=JSON.parse(process.argv[1]); process.exit(eval(process.argv[2])?0:1)' "$out" "$2" 2>/dev/null
  then echo "PASS: $1"; else echo "FAIL: $1"; sed 's/^/      /' <<<"$out"; fail=1; fi
}
subjects='r.uncovered.map((c)=>c.subject).join("|")'

git init -qb main .; root=$(commit app.js "start")
git checkout -qb feature
expect "no pipeline: no records, no gate, nothing to review" "r.finalGate.status==='none' && r.uncovered.length===0"
f1=$(commit app.js "feature work")
expect "no pipeline: the whole branch needs one review from the merge base" "r.finalGate.status==='none' && $subjects==='feature work' && r.reviewBase==='$root'"

git checkout -qb milestone/v1 main
a1=$(commit a.js "phase 1")
record 01-a/round-1 "$root" "$a1" true 1
a2=$(commit a.js "phase 1 fix"); record 01-a/round-2 "$a1" "$a2"
expect "reviewed phase: nothing uncovered, a P1 of an earlier round is closed" "!r.uncovered.length && !r.openFindings.length && r.reviewBase==='$a2'"
p2=$(commit a.js "late P2 fix")
expect "the next review starts at the last reviewed commit" "r.reviewBase==='$a2'"
b1=$(commit b.js "phase 2")
record 02-b/round-1 "$p2" "$b1"
expect "a fix between two phases' reviews is a hole" "$subjects==='late P2 fix' && r.reviewBase==='$a2'"
record 02-b/round-1 "$a2" "$b1"
expect "phase 2 reviewed from phase 1's last commit leaves no hole" "!r.uncovered.length && r.reviewBase==='$b1'"
record 02-b/round-1 "$a2" "$b1" false
expect "an incomplete review covers nothing" "$subjects==='late P2 fix|phase 2' && r.ignored.length===1"
record 02-b/round-1 "" "$b1"
expect "a record with no diff_base covers nothing" "r.uncovered.length===2 && /diff_base/.test(r.ignored[0].reason)"
record 02-b/round-1 "$a2" "$b1" true 1
expect "a P1 in the last round is open" "r.openFindings.length===1 && r.openFindings[0].P1===1"
record 02-b/round-1 "$a2" "$b1"

expect "a milestone branch with no gate record" "r.finalGate.status==='missing'"
gate BLOCKER "$b1" '"T-02-01"'
expect "BLOCKER is reported" "r.finalGate.status==='BLOCKER' && r.finalGate.open_threats[0]==='T-02-01'"
gate passed "$b1" '' '"security-auditor 02: not audited"'
expect "passed with a check that did not run is invalid" "r.finalGate.status==='invalid'"
gate passed "$b1" '' '' '"devex-review: REVISE"'
expect "passed with a failed lane is invalid" "r.finalGate.status==='invalid'"
gate BLOCKER "$b1" '' '' '"devex-review: REVISE"'
expect "a failed lane is reported" "r.finalGate.failed_lanes[0]==='devex-review: REVISE'"
gate passed 0000000000000000000000000000000000000000
expect "a sha that is not on the branch is invalid" "r.finalGate.status==='invalid'"
gate passed "$b1"
expect "the record's own commit does not make it stale" "r.finalGate.status==='passed'"
printf '{\n  "version": "1.0.0",\n  "dependencies": {}\n}\n' >package.json; git add -A; git commit -qm "manifest"
b2=$(git rev-parse HEAD); record 02-b/round-2 "$b1" "$b2"; gate passed "$b2"
sed -i.bak 's/1\.0\.0/1.1.0/' package.json; rm package.json.bak; echo 1.1.0 >VERSION; echo new >CHANGELOG.md
git add -A; git commit -qm "chore: release"; commit docs/guide.md "docs" >/dev/null; commit CLAUDE.md "docs: deploy configuration" >/dev/null
commit .dk-state "chore: state" >/dev/null; commit wiki/note.md "note" >/dev/null; commit docs/state/x.yml "state" >/dev/null
expect "state, docs, wiki, version and changelog need neither review nor gate" "r.finalGate.status==='passed' && !r.uncovered.length"
printf '{\n  "version": "1.2.0",\n  "dependencies": {"x": "1"}\n}\n' >package.json
git checkout -q package.json; pr=$(git rev-parse HEAD); commit b.js "fix pushed after the PR opened" >/dev/null
expect "a code fix after the gate makes it stale and is uncovered" "r.finalGate.status==='stale' && $subjects==='fix pushed after the PR opened'"
git reset -q --hard "$pr"; printf '{\n  "version": "1.2.0",\n  "dependencies": {"x": "1"}\n}\n' >package.json
expect "an uncommitted dependency change counts" "r.finalGate.status==='stale' && r.uncommitted[0]==='package.json'"
git checkout -q package.json

# Version-only edits in other manifests, against a dependency edit in the same file.
b3=$(git rev-parse HEAD)
bump() { # bump <file> <old> <new> <expect in uncovered: 0|1>
  git reset -q --hard "$b3"; printf '%b' "$2" >"$1"; git add -A; git commit -qm "manifest"; s=$(git rev-parse HEAD)
  record 02-b/round-3 "$b3" "$s"; git add -A; git commit -qm "docs: record"; printf '%b' "$3" >"$1"; git add -A; git commit -qm "bump $1"
  expect "$1: $5" "r.uncovered.length===$4"
}
bump pubspec.yaml 'version: 1.0.0+1\n' 'version: 1.1.0+2\n' 0 "a version bump needs no review"
bump pubspec.yaml 'dependencies:\n  x:\n    version: 1.0.0\n' 'dependencies:\n  x:\n    version: 2.0.0\n' 1 "a dependency version does"
bump App.csproj '<Version>1.0.0</Version>\n' '<Version>1.1.0</Version>\n' 0 "a version bump needs no review"
bump build.gradle 'versionCode 1\nversionName "1.0"\n' 'versionCode 2\nversionName "1.1"\n' 0 "a version bump needs no review"
bump build.gradle "implementation 'x:y:1.0'\n" "implementation 'x:y:2.0'\n" 1 "a dependency version does"
bump mix.exs '  version: "1.0.0",\n' '  version: "1.1.0",\n' 0 "a version bump needs no review"
bump app.json '{ "expo": {\n  "version": "1.0.0"\n} }\n' '{ "expo": {\n  "version": "1.1.0"\n} }\n' 0 "a version bump needs no review"
git reset -q --hard "$b3"

# A milestone that was squash-merged with an accepted P1 must not block a later one.
mkdir -p docs/milestones/v0/phases/01-a/reviews/round-3
printf '{"reviewed_sha":"%s","diff_base":"%s","complete":true,"counts":{"P0":0,"P1":1}}' 1111111111111111111111111111111111111111 "$b1" >docs/milestones/v0/phases/01-a/reviews/round-3/findings.json
expect "an open finding of another branch does not block this one" "!r.openFindings.some((f) => f.path.includes('v0'))"
rm -r docs/milestones/v0

git checkout -q main; commit app.js "main moved" >/dev/null; commit a.js "main has its own a" >/dev/null
git checkout -q milestone/v1; git merge -q main >/dev/null 2>&1
printf 'resolved by hand\n' >a.js; git add -A; git commit -qm "merge main"
expect "only the hand-made part of a base merge counts" "$subjects==='merge main' && r.uncovered[0].files.join()==='a.js' && r.finalGate.status==='stale'"

[ "$fail" -eq 0 ] && echo "review-coverage-guards: PASS" || echo "review-coverage-guards: FAIL"
exit "$fail"
