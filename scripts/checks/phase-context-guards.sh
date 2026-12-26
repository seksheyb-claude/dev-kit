#!/usr/bin/env bash
# Behaviour test: discovery works in the current milestone's phase folder although another milestone has a
# phase with the same number, and CONTEXT.md has a format, a writer and readers that name the same headings.
#
# Usage: bash scripts/checks/phase-context-guards.sh
set -uo pipefail
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
cd "$ROOT" || exit 1
C=plugins/dev-kit-core
fail=0
bad() { echo "FAIL: $1"; fail=1; }

node --input-type=module - "$C/references/workflows" <<'JS' || fail=1
import { readFileSync } from 'node:fs';
const W = process.argv[2];
const AsyncFunction = (async () => {}).constructor;
const run = (name, args, agent) => new AsyncFunction('args', 'agent', 'parallel', 'log', 'phase', readFileSync(`${W}/${name}.workflow.mjs`, 'utf8').replace(/^export const meta/m, 'const meta'))(
  args, agent, (t) => Promise.all(t.map((f) => f().catch(() => null))), () => {}, () => {});
let failed = 0;
const check = (name, ok) => { if (!ok) failed = 1; console.log(`${ok ? 'PASS' : 'FAIL'}: ${name}`); };
const phaseDir = 'docs/milestones/v2/phases/01-billing';
const map = { phase: '01', risk: 'high', calibrationTier: 'standard', roadmapPath: 'r', phaseDescription: 'd' };
const research = { phase: '01', grayAreas: [{ name: 'a', description: 'b' }], phaseContext: 'c', projectContext: 'p' };
for (const [name, args, readers] of [['discovery-map', map, ['phase-researcher', 'assumptions-analyzer']], ['discovery-research', research, ['pattern-mapper']]]) {
  const prompts = {};
  await run(name, { ...args, phaseDir }, async (p, o) => { prompts[o.agentType.replace('dev-kit-core:', '')] = p; return { grayAreasOpen: [], patternsPath: 'x' }; });
  for (const r of readers) check(`${name}: ${r} gets this milestone's folder`, prompts[r].includes(phaseDir));
  let dispatched = 0;
  const error = await run(name, args, async () => { dispatched++; return {}; }).then(() => '', (e) => e.message);
  check(`${name}: refuses to run without the folder`, /phaseDir/.test(error) && dispatched === 0);
}
process.exit(failed);
JS

grep -rnE 'milestones/\*/phases/\*?<NN>' plugins --include='*.md' --include='*.mjs' && bad "a phase folder is looked up by number across milestones"

T=$C/references/context-template.md
for h in '## Decisions' "## Claude's Discretion" '## Deferred Ideas'; do grep -qxF "$h" "$T" || bad "context-template.md has no heading $h"; done
for c in discover/phase plan/write spec/phase; do
  grep -q 'context-template.md' "plugins/dk/commands/$c.md" || bad "commands/$c.md records decisions without the CONTEXT.md format"
  grep -q 'decision_needed' "plugins/dk/commands/$c.md" || bad "commands/$c.md does not say what an unanswered decision does"
done
[ "$fail" -eq 0 ] && echo "phase-context-guards: PASS" || echo "phase-context-guards: FAIL"
exit "$fail"
