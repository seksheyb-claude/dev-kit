#!/usr/bin/env bash
# Behaviour test for what stops the final gate: a lane that ran and failed is blocking, like an open threat,
# and the design lane does not stop on files that the other lanes write beside it.
#
# Usage: bash scripts/checks/final-gate-guards.sh
set -uo pipefail
C="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)/plugins/dev-kit-core"
TMP="$(mktemp -d)" || exit 1
trap 'rm -rf "$TMP"' EXIT
fail=0

cat >"$TMP/harness.mjs" <<'JS'
import { readFileSync } from 'node:fs';
const W = process.argv[2];
const AsyncFunction = (async () => {}).constructor;
const parallel = (thunks) => Promise.all(thunks.map((t) => t().catch(() => null)));
const run = (name, args, agent) => new AsyncFunction('args', 'agent', 'parallel', 'log', 'phase', 'workflow', readFileSync(`${W}/${name}.workflow.mjs`, 'utf8').replace(/^export const meta/m, 'const meta'))(
  args, agent, parallel, () => {}, () => {}, (_, a) => run('security-gate', a, agent));
let failed = 0;
const check = (name, ok, got) => { if (!ok) failed = 1; console.log(`${ok ? 'PASS' : `FAIL (${JSON.stringify(got)})`}: ${name}`); };

const clean = {
  'security-auditor': { result: 'SECURED', threats: { closed: 1, open: 0, couldNotVerify: 0, accepted: 0 }, openThreats: [], couldNotVerifyThreats: [] },
  'design-reviewer': { targetUrl: 'http://x', findings: [], fixes: {}, carriedForward: {}, blockedTasks: [] },
  devex: { gatePassed: true, verdict: 'APPROVE', dimensions: [], findings: [] },
  'compliance-auditor': { regimes: [], jurisdictions: [], criticalFindings: 0, gaps: [] },
  'accessibility-tester': { violations: [{ severity: 'serious' }], couldNotDetermine: [] },
  'penetration-tester': { scopeConfirmed: true, findings: [{ id: 'P0', title: 't', severity: 'low', confirmation: 'Confirmed' }], testsNotCompleted: [] },
};
const phases = ['01-a', '02-b'].map((id) => ({ phaseId: id, phaseDir: id, threatModelPath: [`${id}/PLAN.md`] }));
const gate = async (over = {}) => (await run('final-gate-lanes', {
  milestone: 'v1', phases, lanes: { ui: true, devex: true, compliance: true, pentest: true }, pentestAuthorization: 'ticket',
  securityGateScriptPath: 'x', securityGateArgs: { milestone: 'v1', phases },
}, async (p, o) => { const lane = o.agentType?.replace(/^dev-kit-core:/, '') ?? 'devex'; const x = over[lane]; if (x instanceof Error) throw x; return { ...clean[lane], ...(typeof x === 'function' ? x(p) : x) }; })).blocking;
const blocks = async (name, over, list, re) => { const b = await gate(over); check(name, b[list].some((l) => re.test(l)), b); };

const b = await gate();
check('clean lanes block nothing', !b.open_threats.length && !b.failed_lanes.length && !b.not_run.length, b);
await blocks('devex gatePassed false', { devex: { gatePassed: false, verdict: 'REVISE' } }, 'failed_lanes', /devex.*REVISE/);
await blocks('a critical compliance finding', { 'compliance-auditor': { criticalFindings: 2 } }, 'failed_lanes', /compliance.*2 critical/);
await blocks('a critical accessibility violation', { 'accessibility-tester': { violations: [{ severity: 'critical' }] } }, 'failed_lanes', /accessibility.*1 critical/);
await blocks('a main task that cannot be completed on screen', { 'design-reviewer': { blockedTasks: [{ task: 'pay', where: '/cart', why: 'no button at 375px' }] } }, 'failed_lanes', /design-reviewer: cannot pay/);
let designPrompt = '';
await gate({ 'design-reviewer': (p) => { designPrompt = p; return {}; } });
check('the design lane is told to fix only what blocks a main task', /Fix only what stops a main user task/.test(designPrompt), designPrompt);
const taste = await gate({ 'design-reviewer': { designScore: 'F', findings: [{ id: 'F1', impact: 'high' }] } });
check('a low design score or a taste finding does not block', !taste.failed_lanes.length, taste);
const pt = (o) => ({ 'penetration-tester': o });
await blocks('a confirmed high finding of the penetration test', pt({ findings: [{ id: 'P1', title: 'idor', severity: 'high', confirmation: 'Confirmed' }] }), 'open_threats', /P1: idor/);
await blocks('a severe finding nobody could confirm', pt({ findings: [{ id: 'P2', title: 'x', severity: 'critical', confirmation: 'Needs Verification' }] }), 'not_run', /P2/);
await blocks('a penetration test without confirmed scope', pt({ scopeConfirmed: false }), 'not_run', /scope/);
await blocks('a penetration test that did not complete', pt({ testsNotCompleted: [{ area: 'api', reason: 'blocked' }] }), 'not_run', /api/);
await blocks('an auditor that could audit nothing', { 'security-auditor': (p) => (p.includes('01-a') ? { result: 'ESCALATE' } : {}) }, 'not_run', /01-a: not audited/);
await blocks('a lane that did not start, with the error', { 'design-reviewer': new Error('agent type not found') }, 'not_run', /design-reviewer: agent type not found/);
process.exit(failed);
JS
node "$TMP/harness.mjs" "$C/references/workflows" || fail=1

# The clean-tree check of design-reviewer.md, run as written.
check=$(sed -n '/^\*\*Clean tree/,/^The excluded/p' "$C/agents/design-reviewer.md" | grep '^git status')
[ -n "$check" ] || { echo "FAIL: no clean-tree command in design-reviewer.md"; exit 1; }
mkdir -p "$TMP/repo"; cd "$TMP/repo" || exit 1
git init -q .; mkdir -p src docs/milestones/v1/phases/01-a; echo a >src/app.js; echo p >docs/milestones/v1/phases/01-a/01-01-PLAN.md
git add -A; git -c user.name=t -c user.email=t@t commit -qm start
expect() { local out; out=$(eval "$check"); if [ "$out" = "$2" ]; then echo "PASS: $1"; else echo "FAIL: $1: $out"; fail=1; fi; }
put() { mkdir -p "$(dirname "$1")"; echo x >>"$1"; }
put docs/milestones/v1/phases/01-a/reviews/SECURITY.md
put docs/milestones/v1/reports/security/2026.json
put docs/milestones/v1/phases/01-a/reports/automation/r.json
put docs/state/journal/01-a.md
expect "files the other lanes and the pipeline write do not stop the design lane" ""
put docs/milestones/v1/phases/01-a/01-01-PLAN.md; put src/reviews/a.js
expect "a changed plan or source file does" " M docs/milestones/v1/phases/01-a/01-01-PLAN.md
?? src/reviews/a.js"

[ "$fail" -eq 0 ] && echo "final-gate-guards: PASS" || echo "final-gate-guards: FAIL"
exit "$fail"
