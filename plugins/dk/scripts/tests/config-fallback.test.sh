#!/usr/bin/env bash
# config-fallback.test.sh — keeps alive the fallback that dropping the vendored config relies on.
#
# `/dk:bootstrap:init` no longer copies `complexity.config.json` into `.claude/bin/`, and
# `dk-converge` removes copies that carry no project content. Both rest on one claim: with no
# project config present, the scorer falls through to the plugin's own and gives the SAME result.
# If that ever stopped holding, removing a config would silently change routing everywhere — the
# quiet version of the outage this whole change is about.
#
# So: run the scorer twice over the same plan — once with a project config that is byte-identical to
# the plugin's, once with none at all — and require identical output.
#
# It also checks that old project copies, from before and after the retired model router, still work.
#
# Exit 0 = all assertions passed.

set -u

ROOT="$(cd "$(dirname "$0")/../../../.." && pwd)"
DK_BIN="$ROOT/plugins/dk/scripts"
PLUGIN_CONFIG="$DK_BIN/complexity.config.json"

WORK="$(mktemp -d)"
trap 'rm -rf "$WORK"' EXIT

FAIL=0
pass() { printf 'ok   — %s\n' "$1"; }
fail() { printf 'FAIL — %s\n' "$1"; FAIL=1; }
check() { if [ "$2" = "0" ]; then pass "$1"; else fail "$1${3:+ ($3)}"; fi; }

export PATH="$DK_BIN:$PATH"

# ---------------------------------------------------------------------------
# A plan with two tracks of different shapes, so a config difference would show up somewhere.
# ---------------------------------------------------------------------------
mk_plan() {
  cat > "$1" <<'EOF'
# Phase 04 plan

## Parallel Execution Map

| Wave | Track | Plan | Depends On | Files Owned | Model | Effort |
| 1 | track-auth-model | 04-01 | none | `src/auth/user.ts` | sonnet | high |
| 2 | track-docs | 04-02 | 04-01 | `docs/readme.md` | haiku | low |

**Track complexity**
- `track-auth-model` — complexity: files: src/auth/user.ts; novelty: high; logic: medium; ambiguity: low; tests: new
- `track-docs` — complexity: files: docs/readme.md; novelty: low; logic: low; ambiguity: low; tests: none
EOF
}

# with = a project config byte-identical to the plugin's; without = nothing vendored
mkdir -p "$WORK/with/.claude/bin" "$WORK/without"
cp "$PLUGIN_CONFIG" "$WORK/with/.claude/bin/complexity.config.json"
for d in with without; do
  mk_plan "$WORK/$d/plan.md"
done

run_in() {  # run_in <dir> <cmd...> — runs in that dir; the CALLER decides what to capture.
  ( cd "$WORK/$1" && shift && "$@" )
}

# The scorer reports which config it loaded, and that path legitimately differs between the two
# runs — it is the one field that MUST differ. Strip it so the comparison is about the decision.
strip_config_path() { sed -E 's#("config": ")[^"]*#\1<path>#; s#^config: [^ ]+#config: <path>#'; }

# ---------------------------------------------------------------------------
# 1. Same output with and without a project config, on both the human and the --json path.
# ---------------------------------------------------------------------------
for mode in "--json" ""; do
  # shellcheck disable=SC2086
  S_WITH="$(run_in with complexity-score.mjs plan.md $mode 2>/dev/null | strip_config_path)"
  # shellcheck disable=SC2086
  S_WITHOUT="$(run_in without complexity-score.mjs plan.md $mode 2>/dev/null | strip_config_path)"
  [ "$S_WITH" = "$S_WITHOUT" ]
  check "complexity-score.mjs${mode:+ $mode}: identical output with and without a project config" "$?" \
    "$(diff <(printf '%s\n' "$S_WITH") <(printf '%s\n' "$S_WITHOUT") | head -20)"
done

# The --gate verdict must match too — that is the one that fails a plan.
run_in with complexity-score.mjs plan.md --gate --json >/dev/null 2>&1;    G_WITH=$?
run_in without complexity-score.mjs plan.md --gate --json >/dev/null 2>&1; G_WITHOUT=$?
[ "$G_WITH" = "$G_WITHOUT" ]
check "complexity-score.mjs --gate: identical exit code with and without a project config" "$?" \
  "with=$G_WITH without=$G_WITHOUT"

# ---------------------------------------------------------------------------
# 2. No warning when no project config is present. An absent config is
#    the desired state now, so it must be silent — a warning here would train operators to "fix" it
#    by vendoring a copy, which is the behavior that broke three projects.
# ---------------------------------------------------------------------------
NOISE="$(run_in without complexity-score.mjs plan.md --json 2>&1 >/dev/null)"
[ -z "$NOISE" ]
check "complexity-score.mjs is silent on stderr with no project config" "$?" "$NOISE"

# ---------------------------------------------------------------------------
# 3. Old project copies still score, silently and with the same verdict: one from before the model
#    router, which lacks its keys, and one from dk 2.1.0, which carries them.
# ---------------------------------------------------------------------------
for era in pre-router router; do
  mkdir -p "$WORK/$era/.claude/bin"
  mk_plan "$WORK/$era/plan.md"
  node -e '
    const fs = require("fs");
    const cfg = JSON.parse(fs.readFileSync(process.argv[1], "utf8"));
    if (process.argv[3] === "router") {
      const all = ["low", "medium", "high", "xhigh", "max"];
      cfg.effortParamSupport = { haiku: all, sonnet: all, opus: all, agent: [] };
      cfg.onInexpressibleEffort = "prompt-text";
      cfg.agents = { "security-auditor": { effortFloor: "high" } };
    }
    fs.writeFileSync(process.argv[2], JSON.stringify(cfg, null, 2));
  ' "$PLUGIN_CONFIG" "$WORK/$era/.claude/bin/complexity.config.json" "$era"

  ERR="$(run_in "$era" complexity-score.mjs plan.md --json 2>&1 >/dev/null)"; RC=$?
  check "$era config: complexity-score.mjs still runs" "$RC" "$ERR"
  [ -z "$ERR" ]
  check "$era config: complexity-score.mjs is silent about it" "$?" "$ERR"
  OUT="$(run_in "$era" complexity-score.mjs plan.md --json | strip_config_path)"
  [ "$OUT" = "$(run_in without complexity-score.mjs plan.md --json | strip_config_path)" ]
  check "$era config: same result as the plugin's config" "$?"
done

echo
if [ "$FAIL" = "0" ]; then echo "all assertions passed"; else echo "FAILURES"; fi
exit "$FAIL"
