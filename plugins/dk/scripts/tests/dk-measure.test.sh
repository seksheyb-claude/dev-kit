#!/usr/bin/env bash
# Test for dk-measure.mjs. Every case runs in a throwaway project with its own transcript folder.
# Exit 0 = all assertions passed.

set -u
HERE="$(cd "$(dirname "$0")/.." && pwd)"
export PATH="$HERE:$PATH"
W="$(mktemp -d)"; trap 'rm -rf "$W"' EXIT
W="$(cd "$W" && pwd -P)"
export CLAUDE_CONFIG_DIR="$W/claude"
export GIT_CONFIG_GLOBAL=/dev/null GIT_CONFIG_SYSTEM=/dev/null
FAILED=0
check() { if [ "$2" = "$3" ]; then echo "ok   $1"; else echo "FAIL $1 — expected [$2] got [$3]"; FAILED=1; fi; }
has()   { case "$OUT" in *"$2"*) echo "ok   $1" ;; *) echo "FAIL $1 — output lacks [$2]: $OUT"; FAILED=1 ;; esac; }
run()   { OUT="$(dk-measure.mjs "$@" 2>&1)"; RC=$?; }
field() { # field <phase> <dotted.path> — from the recorded line
  node -e '
    const lines = require("fs").readFileSync("docs/state/baselines/phase-metrics.jsonl", "utf8").trim().split("\n").map(JSON.parse);
    let v = lines.find((l) => l.phase === process.argv[1]);
    for (const k of process.argv[2].split(".")) v = v?.[k];
    process.stdout.write(JSON.stringify(v));' "$1" "$2"
}

P="$W/proj"; M=docs/milestones/v1
mkdir -p "$P/src" "$P/$M/phases/01-base" "$P/$M/phases/02-auth" "$P/$M/phases/02.1-fix" "$P/$M/phases/03-gone" "$P/$M/phases/04-old"
cd "$P" || exit 2
git init -q . && git config user.email t@example.invalid && git config user.name t
cat > "$M/ROADMAP.md" <<'MD'
# Roadmap
- [ ] **Phase 1: Base** - x
## Phase Details
### Phase 1: Base
**Risk:** small — little
### Phase 2: Auth
**Goal:** sign in
**Risk:** high — authentication
### Phase 2.1: Fix
**Risk:** normal — a fix
### Phase 3: Gone
**Risk:** normal — x
### Phase 4: Old
**Goal:** no risk line
MD

# t.js writes transcripts. Each line of its input: <file> <minute> <kind> [json]
cat > "$W/t.js" <<'JS'
const fs = require('fs'), path = require('path');
const [root, base] = process.argv.slice(2);
const dir = path.join(base, 'projects', root.replace(/[^A-Za-z0-9]/g, '-'));
let n = 0;
const at = (min) => new Date(Date.UTC(2030, 0, 1, 0, min)).toISOString();
const put = (file, entry) => {
  const p = path.join(dir, file);
  fs.mkdirSync(path.dirname(p), { recursive: true });
  fs.appendFileSync(p, JSON.stringify({ uuid: `${file}-${n++}`, cwd: root, ...entry }) + '\n');
};
const usage = (k) => ({ input_tokens: k, output_tokens: 10 * k, cache_read_input_tokens: 100 * k, cache_creation_input_tokens: 1000 * k });
module.exports = {
  say: (file, min, text) => put(file, { type: 'user', timestamp: at(min), origin: { kind: 'human' }, message: { role: 'user', content: text } }),
  cmd: (file, min, name, a) => module.exports.say(file, min, `<command-name>${name}</command-name>\n<command-args>${a}</command-args>`),
  // one message over one line per block, as Claude Code writes it
  act: (file, min, id, k, ...tools) => [{ type: 'text', text: 'SECRET-TEXT' }, ...tools].forEach((b) =>
    put(file, { type: 'assistant', timestamp: at(min), message: { id, model: 'm', usage: usage(k), content: [b] } })),
  use: (name, input, id) => ({ type: 'tool_use', id: id ?? `t${n++}`, name, input }),
  meta: (file, o) => fs.writeFileSync(path.join(dir, file), JSON.stringify(o)),
};
JS
gen() { node -e '
  const [root, lib, body] = process.argv.slice(1);
  process.argv = [process.argv[0], "t", root, process.env.CLAUDE_CONFIG_DIR];
  const { say, cmd, act, use, meta } = require(lib);
  new Function("say", "cmd", "act", "use", "meta", "R", body)(say, cmd, act, use, meta, root);' "$P" "$W/t.js" "$1"; }

# Session s1: unrelated work, then phase 2 (spec), then a milestone command that ends it.
# Session s2: work on phase 1, then phase 2 (build and verification).
gen '
  say("s1.jsonl", 0, "unrelated question");
  act("s1.jsonl", 1, "u1", 500, use("Read", { file_path: R + "/src/other.js" }));
  cmd("s1.jsonl", 10, "/dk:spec:phase", "v1 02 001");
  act("s1.jsonl", 11, "a1", 1, use("Read", { file_path: R + "/src/a.js" }), use("Bash", { command: "cat src/b.js src/a.js | head -5" }),
      use("Bash", { command: "grep -rn login src/ 2>/dev/null" }), use("Bash", { command: "sed -n \"1,5p\" src/d.js" }),
      use("Read", { file_path: "/etc/hosts" }),
      // reading another phase, or naming it in the text of a file, is not working on it
      use("Bash", { command: "cat docs/milestones/v1/phases/01-base/SUMMARY.md 2>/dev/null" }),
      use("Bash", { command: "cat > /tmp/notes <<\"EOF\"\nsee docs/milestones/v1/phases/01-base/\nEOF" }),
      use("Write", { file_path: "/tmp/demo/docs/milestones/v1/phases/01-base/PLAN.md" }),
      use("Bash", { command: "mkdir -p /tmp/demo/docs/milestones/v1/phases/01-base" }));
  act("s1.jsonl", 12, "a2", 2, use("Agent", { prompt: "research for docs/milestones/v1/phases/02-auth/" }, "toolu_1"));
  say("s1/subagents/agent-1.jsonl", 0, "context copied from the parent");
  act("s1/subagents/agent-1.jsonl", 13, "sub1", 3, use("Read", { file_path: R + "/src/c.js" }), use("Read", { file_path: R + "/src/a.js" }));
  meta("s1/subagents/agent-1.meta.json", { toolUseId: "toolu_1" });
  act("s1.jsonl", 15, "a3", 4, use("Write", { file_path: R + "/docs/milestones/v1/phases/02-auth/SPEC.md", content: "x" }));
  cmd("s1.jsonl", 40, "/dk:close:operate", "");
  act("s1.jsonl", 41, "u2", 500, use("Bash", { command: "cat src/zzz.js" }));
  say("s2.jsonl", 100, "fix phase one");
  act("s2.jsonl", 101, "u3", 500, use("Write", { file_path: R + "/docs/milestones/v1/phases/01-base/01-01-SUMMARY.md" }));
  cmd("s2.jsonl", 110, "/dk:build:waves", "02");
  act("s2.jsonl", 111, "a4", 5, use("Edit", { file_path: R + "/src/a.js" }));
  act("s2.jsonl", 112, "a5", 6, use("Read", { file_path: R + "/src/late.js" }));
  say("s2.jsonl", 114, "looks good, verify it");
  act("s2.jsonl", 115, "a6", 7, use("Bash", { command: "dk-measure.mjs phase v1 02" }));
'
# Two rounds: the class that comes back counts once.
R2="$M/phases/02-auth/reviews"; mkdir -p "$R2/round-1" "$R2/round-2"
cat > "$R2/round-1/findings.json" <<'J'
{"counts":{"P0":1,"P1":1},"blockers":[{"class":"SQL injection","severity":"P0","files":["a"]},{"class":"missing check","severity":"P1"},{"class":"slow","severity":"P2"}]}
J
cat > "$R2/round-2/findings.json" <<'J'
{"counts":{"P0":0,"P1":2},"blockers":[{"class":"Missing check","severity":"P1"},{"class":"race","severity":"P1"}]}
J
# First report had gaps; the committed first version is what counts.
V="$M/phases/02-auth/VERIFICATION.md"
cat > "$V" <<'MD'
---
status: gaps_found
gaps:
  - gap_id: G1
    missing: ["a"]
    artifacts:
      - {path: "x", issue: "y"}
  - gap_id: G2
validation_gaps:
  - {gap_id: G2, gap_type: no_test_file}
  - {gap_id: G3, gap_type: no_test_file}
---
MD
GIT_AUTHOR_DATE=2030-01-01T00:20:00Z git add -A >/dev/null; GIT_AUTHOR_DATE=2030-01-01T00:20:00Z git commit -qm one
printf -- '---\nstatus: passed\nre_verification: {previous_status: "gaps_found"}\ngaps: []\n---\n' > "$V"
mkdir -p docs/state/graphs; echo '{}' > docs/state/graphs/graph.json
printf 'graph: on\n' > "$M/OPTIONS.md"

run phase v1 2; check "phase exits 0" 0 "$RC"
check "phase is written as the folder writes it" '"02"' "$(field 02 phase)"
check "risk from the roadmap" '"high"' "$(field 02 risk)"
check "graph from OPTIONS.md" '"on"' "$(field 02 graph)"
# s1: minute 10 to 15; s2: minute 110 to 115.
check "start is the prompt that began the phase" '"2030-01-01T00:10:00.000Z"' "$(field 02 started)"
check "end is the last event" '"2030-01-01T01:55:00.000Z"' "$(field 02 ended)"
check "elapsed is wall clock" 105 "$(field 02 elapsed_min)"
check "active leaves out the pause between sessions" 10 "$(field 02 active_min)"
# messages a1 a2 sub1 a3 a4 a5 a6 = 1+2+3+4+5+6+7 = 28, each once
check "each message counted once" '{"input":28,"output":280,"cache_read":2800,"cache_write":28000}' "$(field 02 tokens)"
check "agents started" 1 "$(field 02 agents)"
check "files opened before the first edit: a b c d and the summary" 5 "$(field 02 files_before_first_edit)"
check "P0 across rounds" 1 "$(field 02 p0)"
check "P1 across rounds" 2 "$(field 02 p1)"
check "review rounds" 2 "$(field 02 review_rounds)"
check "gaps of the first verification" 3 "$(field 02 gaps_first_verification)"
check "nothing unmeasured" '[]' "$(field 02 notes)"
grep -qE 'SECRET|src/|\.js' docs/state/baselines/phase-metrics.jsonl; check "no transcript text or file name is stored" 1 $?

run phase v1 02; check "rerun keeps one line for the phase" 1 "$(wc -l < docs/state/baselines/phase-metrics.jsonl | tr -d ' ')"

# No transcript, no records.
run phase v1 3; check "missing transcript exits 0" 0 "$RC"
check "missing transcript: tokens are null" null "$(field 03 tokens)"
check "missing transcript: agents are null" null "$(field 03 agents)"
check "no review: P0 is null, not zero" null "$(field 03 p0)"
check "no report: gaps are null" null "$(field 03 gaps_first_verification)"
has "missing transcript is explained" "no local transcript"
check "second phase added" 2 "$(wc -l < docs/state/baselines/phase-metrics.jsonl | tr -d ' ')"

# The folder was committed long before anything the transcripts show.
echo x > "$M/phases/04-old/CONTEXT.md"; git add "$M/phases/04-old"
GIT_AUTHOR_DATE=2029-12-01T00:00:00Z git commit -qm old
gen 'cmd("s3.jsonl", 200, "/dk:verify:phase", "04"); act("s3.jsonl", 201, "o1", 9);'
run phase v1 4
check "partial transcripts: tokens are null" null "$(field 04 tokens)"
check "partial transcripts: start is null" null "$(field 04 started)"
check "no risk line: null" null "$(field 04 risk)"
has "partial transcripts are explained" "do not reach back"

# A dispatched agent with no transcript; one verification only; no edit.
gen '
  cmd("s4.jsonl", 300, "/dk:verify:phase", "2.1");
  act("s4.jsonl", 301, "g1", 1, use("Agent", { prompt: "verify" }, "toolu_lost"));
'
printf -- '---\nstatus: passed\nscore: 2/2\n---\n' > "$M/phases/02.1-fix/VERIFICATION.md"
run phase v1 2.1
check "lost agent: still counted" 1 "$(field 02.1 agents)"
check "lost agent: tokens are null" null "$(field 02.1 tokens)"
check "a passed first report has zero gaps" 0 "$(field 02.1 gaps_first_verification)"
check "decimal phase reads its own risk" '"normal"' "$(field 02.1 risk)"

run phase v1 9; check "unknown phase: exit 2" 2 "$RC"
run phase v1; check "usage: exit 2" 2 "$RC"

# --- graph
g() { run graph v1 "$1"; echo "$RC $OUT"; }
check "graph on" "0 on" "$(g 2)"
printf 'graph: compare\n' > "$M/OPTIONS.md"
check "compare skips the small phase 1 and alternates over the rest" "off on off on off" "$(for p in 1 2 2.1 3 04; do dk-measure.mjs graph v1 $p; done | paste -sd' ' -)"
printf 'graph: on | off | compare\n' > "$M/OPTIONS.md"; check "an unfilled template is off" "0 off" "$(g 2)"
rm "$M/OPTIONS.md"; check "no OPTIONS.md is off" "0 off" "$(g 2)"
printf 'graph: on\n' > "$M/OPTIONS.md"; echo 'graphify: off' > .dk-state; check "graphify: off wins" "0 off" "$(g 2)"
rm .dk-state

# --- report
run report v1; check "report exits 0" 0 "$RC"
has "report lists the groups by risk" "By risk"
has "too few phases to compare" "too few to compare"
node -e '
  const fs = require("fs"), f = "docs/state/baselines/phase-metrics.jsonl";
  const line = (milestone, phase, graph, active) => JSON.stringify({ milestone, phase, risk: "normal", graph, elapsed_min: 9, active_min: active,
    tokens: null, agents: 1, p0: 0, p1: 0, review_rounds: 1, gaps_first_verification: 0, files_before_first_edit: 5, notes: [] });
  fs.writeFileSync(f, [line("v0", "01", "on", 10), line("v0", "02", "on", 20), line("v1", "05", "on", 30),
    line("v0", "03", "off", 40), line("v1", "06", "off", 50), line("v1", "07", "off", 60), line("v2", "08", "off", 999)].join("\n") + "\n");'
run report v1
has "earlier milestones join the comparison" "normal: 3 on, 3 off"
has "medians per group" "off    9            50"
run report v0; has "later milestones do not" "normal: 2 on, 1 off: too few to compare"
run report v7; has "nothing measured" "No phases of v7"

[ "$FAILED" = 0 ] && echo "all assertions passed" || echo FAILURES
exit "$FAILED"
