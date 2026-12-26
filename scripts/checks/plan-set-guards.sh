#!/usr/bin/env bash
# Behaviour test: every check of "the plan" sees all plans of the phase. Runs the real workflow scripts
# with agents stubbed by small readers that open only the files their prompt names.
#
# Usage: bash scripts/checks/plan-set-guards.sh
set -uo pipefail
W="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)/plugins/dev-kit-core/references/workflows"
TMP="$(mktemp -d)" || exit 1
trap 'rm -rf "$TMP"' EXIT
mkdir -p "$TMP/02-b" "$TMP/01-a"

# Requirements in three phases; phase 2 has two plans, and only the second holds REQ-3 and an open threat.
printf '# Spec\n- REQ-1 a\n- REQ-2 b\n- REQ-3 c\n- REQ-4 d\n' >"$TMP/spec.md"
printf '### Phase 1: A\n**Requirements:** REQ-1\n### Phase 2: B\n**Requirements:** REQ-2, REQ-3\n### Phase 3: C\n**Requirements:** REQ-4\n' >"$TMP/ROADMAP.md"
printf 'task REQ-1\n| T-01-01 | mitigate | closed |\n' >"$TMP/01-a/01-01-PLAN.md"
printf 'task REQ-2\n| T-02-01 | mitigate | closed |\n' >"$TMP/02-b/02-01-PLAN.md"
printf 'task REQ-3\n| T-02-02 | mitigate | open |\n' >"$TMP/02-b/02-02-PLAN.md"

cat >"$TMP/harness.mjs" <<'JS'
import { readFileSync } from 'node:fs';
const [W, T] = process.argv.slice(2);
const AsyncFunction = (async () => {}).constructor;
const parallel = (thunks) => Promise.all(thunks.map((t) => t().catch(() => null)));
const script = (name) => new AsyncFunction('args', 'agent', 'parallel', 'log', 'phase', 'workflow', readFileSync(`${W}/${name}.workflow.mjs`, 'utf8').replace(/^export const meta/m, 'const meta'));
const run = (name, args, agent) => script(name)(args, agent, parallel, () => {}, () => {}, (_, a) => run('security-gate', a, agent));

const named = (prompt, re) => [...new Set(prompt.match(re) ?? [])].map((p) => readFileSync(p, 'utf8')).join('\n');
const PLAN = new RegExp(`${T}[\\w/.-]*-PLAN\\.md`, 'g');
const ids = (text) => [...new Set(text.match(/REQ-\d/g) ?? [])];

let failed = 0;
const check = (name, ok, got) => { if (!ok) failed = 1; console.log(`${ok ? 'PASS' : `FAIL (${JSON.stringify(got)})`}: ${name}`); };
const rejects = async (name, promise, re) => { const e = await promise.then(() => null, (err) => err.message); check(name, re.test(e ?? ''), e); };

const p1 = [`${T}/01-a/01-01-PLAN.md`], p2 = [`${T}/02-b/02-01-PLAN.md`, `${T}/02-b/02-02-PLAN.md`];

// ---- plan gate
const seen = {};
const gateAgent = async (prompt, opts) => {
  if (opts.agentType === 'dev-kit-core:gate-plan-review') {
    seen.gate = prompt;
    return { engine: 'x', complexity_ok: true, severity_counts: { HIGH: 0, MEDIUM: 0, LOW: 0 }, blockers: [], waived_highs: [], gate_passed: true, next_action: 'dispatch Wave 1' };
  }
  const planned = ids(named(prompt, PLAN));
  const roadmap = /Only those IDs can be uncovered/.test(prompt) ? named(prompt, new RegExp(`${T}/ROADMAP\\.md`)) : '';
  const line = roadmap.split(/^### Phase /m).find((s) => s.startsWith('2:'));
  const missing = ids(line ?? named(prompt, new RegExp(`${T}/spec\\.md`))).filter((id) => !planned.includes(id));
  return { criticalCount: missing.length, findings: missing.map((id) => ({ id, category: 'Coverage', severity: 'CRITICAL', location: 'spec.md', summary: id })), constitutionViolations: 0 };
};
const gateArgs = { phase: '02', sddPath: 's', adrDir: 'a', specPath: `${T}/spec.md`, graphifyPath: 'none', roadmapPath: `${T}/ROADMAP.md` };
let r = await run('plan-gate', { ...gateArgs, planPath: p2 }, gateAgent);
check('requirements of other phases do not block the plan gate', r.gate_passed === true, r.analyze?.findings);
check('gate-plan-review gets every plan', p2.every((p) => seen.gate.includes(p)));
r = await run('plan-gate', { ...gateArgs, planPath: p2[0] }, gateAgent);
check("a requirement of this phase that no plan covers still blocks", r.gate_passed === false && r.analyze.findings.map((f) => f.id).join() === 'REQ-3', r.analyze.findings);
await rejects('an empty plan list is refused', run('plan-gate', { ...gateArgs, planPath: [] }, gateAgent), /planPath/);

// ---- plan review
const reviews = [];
r = await run('plan-review', { plan: [...p2].reverse(), lenses: ['eng', 'devex'] }, async (prompt) => { reviews.push(prompt); return { reportPath: 'r', verdict: 'APPROVE', completeness: '9', counts: { BLOCKER: 0, MAJOR: 0, MINOR: 0 }, topFindings: [] }; });
check('each lens reviews every plan', reviews.length === 2 && reviews.every((p) => p2.every((f) => p.includes(f))));
check('the set gets one report per lens, named after the first plan', reviews[0].includes(`${T}/02-b/reviews/02-01-PLAN.md.eng-review.md`), reviews[0]);

// ---- security gate and final gate
const audit = async (prompt, opts) => {
  if (opts.agentType !== 'dev-kit-core:security-auditor') return opts.agentType === 'dev-kit-core:compliance-auditor' ? { regimes: [], jurisdictions: [], gaps: [] } : null;
  const open = [...named(prompt, PLAN).matchAll(/\| (T-\S+) \| mitigate \| open \|/g)].map((m) => ({ id: m[1], title: 't', file: 'f' }));
  return { phaseId: 'x', securityMdPath: 's', threats: { closed: 0, open: open.length, couldNotVerify: 0, accepted: 0 }, openThreats: open, couldNotVerifyThreats: [] };
};
const phases = [{ phaseId: '01-a', phaseDir: `${T}/01-a`, threatModelPath: p1 }, { phaseId: '02-b', phaseDir: `${T}/02-b`, threatModelPath: p2 }];
r = await run('security-gate', { milestone: 'v1', phases }, audit);
check("an open threat in a phase's second plan is found", r.openThreats.map((t) => t.id).join() === 'T-02-02', r.openThreats);
const lanes = { ui: false, devex: false, compliance: true, pentest: false };
const final = (over = {}, agent = audit) => run('final-gate-lanes', { milestone: 'v1', phases, lanes, securityGateScriptPath: 'x', securityGateArgs: { milestone: 'v1', phases }, ...over }, agent);
r = await final();
check('the final gate reports it as blocking', r.blocking.open_threats.join() === '02-b T-02-02: t' && r.blocking.not_run.length === 0, r.blocking);
r = await final({ lanes: { ...lanes, devex: true } });
check('a lane that returned nothing is blocking', r.blocking.not_run.some((l) => l.startsWith('devex-review')), r.blocking);
r = await final({}, async (p, o) => (p.includes('01-a') ? null : audit(p, o)));
check('an unaudited phase is blocking', r.blocking.not_run.some((l) => l.includes('01-a')), r.blocking);
const short = [phases[0], { ...phases[1], threatModelPath: p2[0] }];
await rejects('a plan missing from the security child is refused', final({ securityGateArgs: { milestone: 'v1', phases: short } }), /02-b/);
process.exit(failed);
JS

if node "$TMP/harness.mjs" "$W" "$TMP"; then echo "plan-set-guards: PASS"; else echo "plan-set-guards: FAIL"; exit 1; fi
