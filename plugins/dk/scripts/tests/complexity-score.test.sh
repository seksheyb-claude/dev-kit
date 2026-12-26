#!/usr/bin/env bash
# complexity-score.test.sh — fixture tests for complexity-score.mjs.
#
# The scorer's whole value is that it disagrees with the planner when the planner is wrong, so
# these fixtures are built around under-declaration: a track that trims an enum, a track that
# omits a created file, a track that touches a critical path. A scorer that passes everything is
# indistinguishable from no scorer, which is the state S1 describes.
#
# Exit 0 = all assertions passed.

SCORER="$(cd "$(dirname "$0")/.." && pwd)/complexity-score.mjs"
FAIL=0

WORK="$(mktemp -d)"
trap 'rm -rf "$WORK"' EXIT
cd "$WORK" || exit 2      # cwd matters: the scorer looks for .claude/bin/ and calibration here

pass() { printf 'ok   — %s\n' "$1"; }
fail() { printf 'FAIL — %s\n' "$1"; FAIL=1; }
check() { if [ "$2" = "0" ]; then pass "$1"; else fail "$1${3:+ ($3)}"; fi; }

# Runs the scorer, capturing stdout+stderr and the exit code into $OUT / $RC.
run() { OUT="$(node "$SCORER" "$@" 2>&1)"; RC=$?; }

# --------------------------------------------------------------- fixtures

plan_header() {
  cat <<'EOF'
## Parallel Execution Map

| Wave | Track | Plan | Depends On | Files Owned | Model | Effort |
|------|-------|------|------------|-------------|-------|--------|
EOF
}

# 1. A correct plan: every declared tier equals the computed tier.
cat > clean.md <<'EOF'
## Parallel Execution Map

| Wave | Track | Plan | Depends On | Files Owned | Model | Effort |
|------|-------|------|------------|-------------|-------|--------|
| 1 | track-copy | 01-01 | none | `src/copy/en.json` | haiku | low |
| 1 | track-list | 01-02 | none | `src/ui/List.tsx`, `src/ui/Row.tsx` | sonnet | medium |

**Track complexity**

- `track-copy` — complexity: files: src/copy/en.json; novelty: none; logic: low; ambiguity: low; tests: existing
- `track-list` — complexity: files: src/ui/List.tsx, src/ui/Row.tsx; novelty: low; logic: medium; ambiguity: medium; tests: new
EOF

# 2. Under-declaration by trimmed enum: novelty:high must force opus via the capability floor.
cat > under-enum.md <<'EOF'
## Parallel Execution Map

| Wave | Track | Plan | Depends On | Files Owned | Model | Effort |
|------|-------|------|------------|-------------|-------|--------|
| 1 | track-greenfield | 01-01 | none | `src/engine/plan.ts` | sonnet | medium |

**Track complexity**

- `track-greenfield` — complexity: files: src/engine/plan.ts; novelty: high; logic: medium; ambiguity: low; tests: new
EOF

# 3. Under-declaration by critical path: nothing in the enums is high, but the files are auth.
cat > under-critical.md <<'EOF'
## Parallel Execution Map

| Wave | Track | Plan | Depends On | Files Owned | Model | Effort |
|------|-------|------|------------|-------------|-------|--------|
| 1 | track-login | 01-01 | none | `src/auth/session.ts` | sonnet | low |

**Track complexity**

- `track-login` — complexity: files: src/auth/session.ts; novelty: low; logic: low; ambiguity: low; tests: existing
EOF

# 4. Over-declaration: safe, must warn but not fail the gate.
cat > over.md <<'EOF'
## Parallel Execution Map

| Wave | Track | Plan | Depends On | Files Owned | Model | Effort |
|------|-------|------|------------|-------------|-------|--------|
| 1 | track-rename | 01-01 | none | `src/util/fmt.ts` | opus | high |

**Track complexity**

- `track-rename` — complexity: files: src/util/fmt.ts; novelty: none; logic: low; ambiguity: low; tests: existing
EOF

# 5. Missing signal bullet entirely.
cat > no-signals.md <<'EOF'
## Parallel Execution Map

| Wave | Track | Plan | Depends On | Files Owned | Model | Effort |
|------|-------|------|------------|-------------|-------|--------|
| 1 | track-orphan | 01-01 | none | `src/a.ts` | sonnet | medium |
EOF

# 6. File lists disagree — the signature of a back-filled signal block.
cat > file-mismatch.md <<'EOF'
## Parallel Execution Map

| Wave | Track | Plan | Depends On | Files Owned | Model | Effort |
|------|-------|------|------------|-------------|-------|--------|
| 1 | track-drift | 01-01 | none | `src/a.ts`, `src/b.ts`, `src/c.ts` | haiku | low |

**Track complexity**

- `track-drift` — complexity: files: src/a.ts; novelty: none; logic: low; ambiguity: low; tests: existing
EOF

# 7. `inherit` in the Model column is a legitimate planner choice, not a mismatch.
cat > inherit.md <<'EOF'
## Parallel Execution Map

| Wave | Track | Plan | Depends On | Files Owned | Model | Effort |
|------|-------|------|------------|-------------|-------|--------|
| 1 | track-inherit | 01-01 | none | `src/engine/x.ts` | inherit | high |

**Track complexity**

- `track-inherit` — complexity: files: src/engine/x.ts; novelty: high; logic: high; ambiguity: high; tests: new
EOF

# 8. Blast radius: three tracks depend on 01-01, which must lift its own risk.
cat > blast.md <<'EOF'
## Parallel Execution Map

| Wave | Track | Plan | Depends On | Files Owned | Model | Effort |
|------|-------|------|------------|-------------|-------|--------|
| 1 | track-core | 01-01 | none | `src/core.ts` | haiku | low |
| 2 | track-a | 01-02 | 01-01 | `src/a.ts` | haiku | low |
| 2 | track-b | 01-03 | 01-01 | `src/b.ts` | haiku | low |
| 2 | track-c | 01-04 | 01-01 | `src/c.ts` | haiku | low |

**Track complexity**

- `track-core` — complexity: files: src/core.ts; novelty: none; logic: low; ambiguity: low; tests: existing
- `track-a` — complexity: files: src/a.ts; novelty: none; logic: low; ambiguity: low; tests: existing
- `track-b` — complexity: files: src/b.ts; novelty: none; logic: low; ambiguity: low; tests: existing
- `track-c` — complexity: files: src/c.ts; novelty: none; logic: low; ambiguity: low; tests: existing
EOF

# 9. No map at all.
printf '# Just a plan\n\nNo map here.\n' > nomap.md

# 10. Effort ceiling: a maximum-risk track computes to high, and a declared xhigh/max passes only
# when the signal bullet names it in operator-effort.
ceiling_plan() {   # $1 = file, $2 = declared effort, $3 = extra signal text
  cat > "$1" <<EOF
## Parallel Execution Map

| Wave | Track | Plan | Depends On | Files Owned | Model | Effort |
|------|-------|------|------------|-------------|-------|--------|
| 1 | track-nuke-session | 01-01 | none | \`src/auth/destroy_session.ts\` | opus | $2 |

**Track complexity**

- \`track-nuke-session\` — complexity: files: src/auth/destroy_session.ts; novelty: low; logic: medium; ambiguity: high; tests: none$3
EOF
}
ceiling_plan top.md high ''
ceiling_plan unnamed.md max ''
ceiling_plan named.md max '; operator-effort: max'
ceiling_plan named-under.md high '; operator-effort: max'
ceiling_plan named-bad.md high '; operator-effort: extreme'

# --------------------------------------------------------------- assertions

run clean.md --gate --json
check "clean plan passes the gate" "$([ "$RC" = 0 ] && echo 0 || echo 1)" "rc=$RC"
check "clean plan reports complexity_ok true" "$(grep -q '"complexity_ok": true' <<<"$OUT" && echo 0 || echo 1)"

run under-enum.md --gate
check "trimmed enum fails the gate" "$([ "$RC" = 1 ] && echo 0 || echo 1)" "rc=$RC"
check "trimmed enum names the capability floor" "$(grep -q 'capability floor: novelty' <<<"$OUT" && echo 0 || echo 1)"

run under-critical.md --gate
check "critical path fails the gate" "$([ "$RC" = 1 ] && echo 0 || echo 1)" "rc=$RC"
check "critical path names the effort floor" "$(grep -q 'critical-path floor' <<<"$OUT" && echo 0 || echo 1)"

run over.md --gate --json
check "over-declaration does NOT fail the gate" "$([ "$RC" = 0 ] && echo 0 || echo 1)" "rc=$RC"
check "over-declaration is reported as a warning" "$(grep -q '"warnings"' <<<"$OUT" && grep -q 'above computed' <<<"$OUT" && echo 0 || echo 1)"

run no-signals.md --gate
check "missing signals fails the gate" "$([ "$RC" = 1 ] && echo 0 || echo 1)" "rc=$RC"
check "missing signals says so" "$(grep -q 'missing complexity signals' <<<"$OUT" && echo 0 || echo 1)"

run file-mismatch.md --gate --json
check "file-list divergence is flagged" "$(grep -q 'disagrees with Files Owned' <<<"$OUT" && echo 0 || echo 1)"

run inherit.md --gate --json
check "inherit is not a model mismatch" "$(grep -q '"model": true' <<<"$OUT" && echo 0 || echo 1)"

run blast.md --json
check "blast radius raises the depended-on track's risk" \
  "$(node -e '
     const d = JSON.parse(require("fs").readFileSync(0,"utf8"));
     const core = d.tracks.find(t => t.track === "track-core");
     const leaf = d.tracks.find(t => t.track === "track-a");
     process.exit(core.factors.blast > 0 && core.risk > leaf.risk ? 0 : 1);
   ' <<<"$OUT" && echo 0 || echo 1)"

run nomap.md
check "a plan with no map exits 2" "$([ "$RC" = 2 ] && echo 0 || echo 1)" "rc=$RC"

run missing-file.md
check "a missing plan file exits 2" "$([ "$RC" = 2 ] && echo 0 || echo 1)" "rc=$RC"

run top.md --gate --json
check "a maximum-risk track computes to high" "$([ "$RC" = 0 ] && grep -q '"effort": "high"' <<<"$OUT" && echo 0 || echo 1)" "rc=$RC"

run unnamed.md --gate --json
check "a declared max with no operator-effort fails the gate" "$([ "$RC" = 1 ] && echo 0 || echo 1)" "rc=$RC"
check "the ceiling blocker says what is missing" "$(grep -q 'does not name it in operator-effort' <<<"$OUT" && echo 0 || echo 1)"

run named.md --gate --json
check "an operator-named max passes the gate" "$([ "$RC" = 0 ] && echo 0 || echo 1)" "rc=$RC"
check "an operator-named max is surfaced as a warning" "$(grep -q 'confirm the operator named it' <<<"$OUT" && echo 0 || echo 1)"

run named-under.md --gate
check "declaring below the operator-named effort fails the gate" "$([ "$RC" = 1 ] && echo 0 || echo 1)" "rc=$RC"

run named-bad.md --gate
check "an unknown operator-effort fails the gate" "$([ "$RC" = 1 ] && echo 0 || echo 1)" "rc=$RC"

run
check "no plan argument exits 2" "$([ "$RC" = 2 ] && echo 0 || echo 1)" "rc=$RC"

# Invalid config must exit 2, not score against nonsense.
mkdir -p .claude/bin
echo '{ "modelBands": [], "effortBands": [] }' > .claude/bin/complexity.config.json
run clean.md
check "an invalid config exits 2" "$([ "$RC" = 2 ] && echo 0 || echo 1)" "rc=$RC"

echo '{ not json' > .claude/bin/complexity.config.json
run clean.md
check "an unparseable config exits 2" "$([ "$RC" = 2 ] && echo 0 || echo 1)" "rc=$RC"
rm -rf .claude

# A config copied by an early dk version, with different bands and none of the later keys, still runs.
mkdir -p .claude/bin
cat > .claude/bin/complexity.config.json <<'EOF'
{
  "sensitivePaths": {
    "critical": ["**/auth/**", "**/payments/**", "**/billing/**", "**/security/**", "**/*secret*", "**/*credential*", "**/*token*"],
    "sensitive": ["**/migrations/**", "**/infra/**", "**/terraform/**", "**/db/**", "**/.github/workflows/**"],
    "adjacent": ["**/api/**", "**/middleware/**"]
  },
  "reversibility": {
    "destructive": ["**/*drop*", "**/*destroy*", "**/*delete*", "**/*backfill*", "**/*purge*"],
    "schema": ["**/migrations/**", "**/*schema*"]
  },
  "modelBands": [
    { "min": 0, "max": 3, "model": "haiku" },
    { "min": 4, "max": 7, "model": "sonnet" },
    { "min": 8, "max": 12, "model": "opus" }
  ],
  "effortBands": [
    { "min": 0, "max": 3, "effort": "low" },
    { "min": 4, "max": 7, "effort": "medium" },
    { "min": 8, "max": 12, "effort": "high" }
  ],
  "capabilityFloors": [
    { "signal": "novelty", "atLeast": "high", "model": "opus" },
    { "signal": "logic", "atLeast": "high", "model": "opus" },
    { "signal": "ambiguity", "atLeast": "high", "model": "opus" }
  ],
  "effortFloors": [
    { "signal": "ambiguity", "atLeast": "high", "effort": "high" },
    { "signal": "ambiguity", "atLeast": "medium", "effort": "medium" },
    { "signal": "logic", "atLeast": "medium", "effort": "medium" }
  ],
  "criticalEffortFloor": "high",
  "haikuFileBumpThreshold": 5
}
EOF
run clean.md --gate --json
check "a legacy config still runs" "$([ "$RC" = 0 ] && echo 0 || echo 1)" "rc=$RC"
check "a legacy config still reports complexity_ok true for a clean plan" "$(grep -q '"complexity_ok": true' <<<"$OUT" && echo 0 || echo 1)"
rm -rf .claude

# A corrupt calibration file must fail loudly rather than score with it silently ignored.
echo '{ not json' > complexity-calibration.json
run clean.md
check "a corrupt calibration file exits 2" "$([ "$RC" = 2 ] && echo 0 || echo 1)" "rc=$RC"
rm -f complexity-calibration.json

# A valid calibration file must be applied and hashed.
cat > complexity-calibration.json <<'EOF'
{ "calibratedSprints": ["s1"],
  "pathAdjustments": [{ "glob": "src/copy/**", "risk": 2, "capability": 0, "reason": "defect history" }] }
EOF
run clean.md --json
check "a valid calibration file is hashed" "$(grep -q '"calibrationHash": "' <<<"$OUT" && echo 0 || echo 1)"
check "a matching adjustment is applied and attributed" "$(grep -q '"appliedAdjustments"' <<<"$OUT" && grep -q 'defect history' <<<"$OUT" && echo 0 || echo 1)"
rm -f complexity-calibration.json

# --------------------------------------------------------------- the whole plan set

# set_plans <wave of 02-02> <depends_on of 02-02> <its map file> <its frontmatter file>
set_plans() {
  cat > 02-01-PLAN.md <<EOF
---
plan: 01
wave: 1
depends_on: []               # plan IDs
files_modified: [src/ui/List.tsx, src/ui/Row.tsx]
---
## Parallel Execution Map

| Wave | Track | Plan | Depends On | Files Owned | Model | Effort |
|------|-------|------|------------|-------------|-------|--------|
| 1 | track-list | 02-01 | none | \`src/ui/List.tsx\`, \`src/ui/Row.tsx\` | sonnet | medium |
| $1 | track-page | 02-02 | ${2:-none} | \`$3\` | sonnet | medium |

- \`track-list\` — complexity: files: src/ui/List.tsx, src/ui/Row.tsx; novelty: low; logic: medium; ambiguity: medium; tests: new
- \`track-page\` — complexity: files: $3; novelty: low; logic: medium; ambiguity: medium; tests: new
EOF
  printf -- '---\nplan: 02\nwave: %s\ndepends_on: [%s]\nfiles_modified:\n  - %s\n---\n> Parallel Execution Map: `02-01-PLAN.md`\n' "$1" "$2" "$4" > 02-02-PLAN.md
}
gate_set() { run 02-*-PLAN.md --gate; }
expect() { check "$1" "$([ "$RC" = "$2" ] && grep -q -- "$3" <<<"$OUT" && echo 0 || echo 1)" "rc=$RC: $(grep '!!' <<<"$OUT")"; }

set_plans 2 02-01 src/ui/Row.tsx src/ui/Row.tsx; gate_set
expect "a shared file in different waves passes" 0 ""
set_plans 1 "" src/ui/Row.tsx src/ui/Row.tsx; gate_set
expect "two plans sharing a file in one wave fail" 1 "share src/ui/Row.tsx in wave 1"
set_plans 1 "" src/ui/Page.tsx src/ui/Row.tsx; gate_set
expect "a file the second plan declares and the map omits fails" 1 "02-02: files_modified and Files Owned disagree on src/ui/Row.tsx"
set_plans 1 02-01 src/ui/Page.tsx src/ui/Page.tsx; gate_set
expect "a dependency in the same wave fails" 1 "depends on 2-1"
set_plans 2 02-07 src/ui/Page.tsx src/ui/Page.tsx; gate_set
expect "a dependency on a missing plan fails" 1 "2-7, which does not exist"
set_plans 2 01-03 src/ui/Page.tsx src/ui/Page.tsx; gate_set
expect "a dependency on an earlier phase passes" 0 ""
run 02-01-PLAN.md --gate
expect "one plan of several passes with a warning" 0 "lists plan 02-02, which was not given"
printf -- '---\nwave: 1\n---\n' > 02-03-PLAN.md; gate_set
expect "a plan in no map fails" 1 "02-03 is in no Parallel Execution Map"
printf -- '---\nwave: 1\ngap_closure: true\n---\n' > 02-03-PLAN.md; gate_set
expect "a gap plan needs no map" 0 ""
rm -f 02-*-PLAN.md
# A large mechanical change: one plan, whose wave 2 rows wait for its own wave 1 row.
one_plan() { # one_plan <wave of the adapter> <wave of the unit>
  printf -- '---\nplan: 01\nwave: 1\nfiles_modified: [src/adapter.ts, src/a.ts]\n---\n## Parallel Execution Map\n\n| Wave | Track | Plan | Depends On | Files Owned | Model | Effort |\n|---|---|---|---|---|---|---|\n| %s | track-adapter | 02-01 | none | `src/adapter.ts` | sonnet | medium |\n| %s | track-a | 02-01 | 02-01 | `src/a.ts` | sonnet | medium |\n\n- `track-adapter` — complexity: files: src/adapter.ts; novelty: low; logic: medium; ambiguity: medium; tests: new\n- `track-a` — complexity: files: src/a.ts; novelty: low; logic: medium; ambiguity: medium; tests: new\n' "$1" "$2" > 02-01-PLAN.md
}
one_plan 1 2; run 02-01-PLAN.md --gate
expect "later rows of one plan may depend on its earlier rows" 0 ""
one_plan 1 1; run 02-01-PLAN.md --gate
expect "but not on rows in the same wave" 1 "depends on its own plan"
rm -f 02-*-PLAN.md

[ "$FAIL" = 0 ] && echo "PASS — complexity-score.mjs" || echo "FAIL — complexity-score.mjs"
exit "$FAIL"
