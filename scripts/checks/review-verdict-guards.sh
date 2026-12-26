#!/usr/bin/env bash
# Behaviour test for references/workflows/review-finders.workflow.mjs. Runs the real script with
# stubbed workflow globals and checks the roster rules, the computed next step and the prompts.
#
# Usage: bash scripts/checks/review-verdict-guards.sh
set -uo pipefail
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
TMP="$(mktemp -d)" || exit 1
trap 'rm -rf "$TMP"' EXIT

cat > "$TMP/harness.mjs" <<'JS'
import { readFileSync } from 'node:fs';
const source = readFileSync(process.argv[2], 'utf8').replace(/^export const meta/m, 'const meta');
const AsyncFunction = (async () => {}).constructor;
const workflow = new AsyncFunction('args', 'agent', 'parallel', 'log', 'phase', source);

const bare = (type) => type?.replace(/^dev-kit-core:/, '');
const sev = (o = {}) => ({ P0: 0, P1: 0, P2: 0, P3: 0, P4: 0, ...o });
const result = (counts, extra = {}) => ({ reportPath: 'r.md', severity: sev(counts), indeterminate: 0, preExisting: 0, complete: true, ...extra });

async function run(args, results) {
  const calls = [];
  const out = await workflow(
    { frozenSha: 'sha2', phaseDir: 'PHASE/', ...args },
    async (prompt, opts) => { calls.push({ prompt, opts }); const x = results[bare(opts.agentType)]; if (x instanceof Error) throw x; return x ?? null; },
    (thunks) => Promise.all(thunks.map((t) => t().catch(() => null))),
    () => {}, () => {},
  );
  return { ...out, calls };
}

let failed = 0;
async function verdict(name, args, results, expect) {
  const out = await run(args, results).catch((e) => ({ threw: e.message }));
  const wrong = Object.entries(expect).filter(([k, v]) => JSON.stringify(out[k]) !== JSON.stringify(v));
  if (wrong.length) { failed = 1; console.log(`FAIL: ${name}: ${wrong.map(([k, v]) => `${k} is ${JSON.stringify(out[k])}, expected ${JSON.stringify(v)}`).join('; ')} ${out.threw ?? ''}`); }
  else console.log(`PASS: ${name} -> ${out.nextStep}`);
  return out;
}
async function rejects(name, args, pattern) {
  let calls = 0, message = null;
  try { await workflow({ frozenSha: 's', phaseDir: 'P', ...args }, async () => { calls++; return result(); }, (t) => Promise.all(t.map((f) => f())), () => {}, () => {}); }
  catch (e) { message = e.message; }
  if (message && pattern.test(message) && calls === 0) console.log(`PASS: rejects ${name}`);
  else { failed = 1; console.log(`FAIL: ${name}: ${calls} agent call(s), error ${message}`); }
}
function check(name, ok) { if (!ok) failed = 1; console.log(`${ok ? 'PASS' : 'FAIL'}: ${name}`); }

const L = (...lenses) => lenses.map((lens) => ({ lens, inputs: lens === 'code-review-gate' ? { diffBase: 'sha0' } : {} }));
const gate = L('code-review-gate');
const G = 'code-review-gate', S = 'security-auditor';
const r2 = { round: 2, previousSha: 'sha1' };
const r3 = { round: 3, previousSha: 'sha1' };

await verdict('clean first review', { round: 1, roster: gate }, { [G]: result() },
  { nextStep: 'done', stopLoop: true, needsOperatorDecision: false, activeLenses: [], cleanLenses: [G], risk: 'normal' });
await verdict('P1 found in round 1', { round: 1, roster: gate }, { [G]: result({ P1: 1 }) },
  { nextStep: 'fix_and_recheck', stopLoop: false, blockingOpen: 1, activeLenses: [G], fullReviewLenses: [] });
await verdict('P1 fixed, re-check clean', { ...r2, roster: gate }, { [G]: result() },
  { nextStep: 'done', stopLoop: true });
await verdict('P1 still open in round 2', { ...r2, roster: gate }, { [G]: result({ P1: 1 }) }, { nextStep: 'fix_and_recheck' });
await verdict('P1 still open in round 3', { ...r3, roster: gate }, { [G]: result({ P1: 1 }) },
  { nextStep: 'ask_operator', stopLoop: false, needsOperatorDecision: true });
await verdict('P0 in round 1', { round: 1, roster: gate }, { [G]: result({ P0: 1 }) }, { nextStep: 'fix_and_recheck', blockingOpen: 1 });
await verdict('P2 only', { round: 1, roster: gate }, { [G]: result({ P2: 2 }) },
  { nextStep: 'fix_then_done', stopLoop: true, blockingOpen: 0, p2Open: 2 });
await verdict('P2 only in round 3', { ...r3, roster: gate }, { [G]: result({ P2: 1 }) }, { nextStep: 'fix_then_done', needsOperatorDecision: false });
await verdict('P3 only', { round: 1, roster: gate }, { [G]: result({ P3: 4, P4: 1 }) },
  { nextStep: 'done', advisoryOpen: 5, needsOperatorDecision: false, cleanLenses: [G] });
await verdict('pre-existing bugs only', { round: 1, roster: gate }, { [G]: result({}, { preExisting: 3 }) }, { nextStep: 'done', preExistingOpen: 3 });
await verdict('only reviewer returned nothing', { round: 1, roster: gate }, {},
  { nextStep: 'rerun', stopLoop: false, missingLenses: [G], activeLenses: [G], fullReviewLenses: [G], cleanLenses: [] });
await verdict('reviewer returned nothing in round 3', { ...r3, roster: gate }, {}, { nextStep: 'ask_operator', stopLoop: false });
await verdict('one reviewer missing, other clean', { round: 1, risk: 'high', roster: L(G, S) }, { [G]: result() },
  { nextStep: 'rerun', missingLenses: [S], cleanLenses: [G], activeLenses: [S] });
await verdict('unfinished check', { round: 1, roster: gate }, { [G]: result({}, { indeterminate: 1 }) },
  { nextStep: 'rerun', stopLoop: false, indeterminateOpen: 1, fullReviewLenses: [G] });
await verdict('unfinished check in round 3', { ...r3, roster: gate }, { [G]: result({}, { indeterminate: 1 }) }, { nextStep: 'ask_operator' });
await verdict('unfinished check with P2', { round: 1, roster: gate }, { [G]: result({ P2: 1 }, { indeterminate: 1 }) }, { nextStep: 'fix_and_recheck' });
await verdict('incomplete gate that reports zero unfinished', { round: 1, roster: gate }, { [G]: result({}, { complete: false }) }, { nextStep: 'rerun', indeterminateOpen: 1 });
await verdict('malformed counts', { round: 1, roster: gate }, { [G]: { reportPath: 'r', severity: { P0: 'none' } } }, { nextStep: 'rerun', stopLoop: false });
const high = await verdict('high-risk phase, open threat', { round: 1, risk: 'high', roster: L(G, S) },
  { [G]: result(), [S]: result({ P1: 1 }, { openThreats: 1, couldNotVerify: 0 }) },
  { nextStep: 'fix_and_recheck', activeLenses: [G, S], cleanLenses: [], risk: 'high' });
await verdict('high-risk phase, unverified threat folded into zero', { round: 1, risk: 'high', roster: L(G, S) },
  { [G]: result(), [S]: result({}, { openThreats: 0, couldNotVerify: 2 }) }, { nextStep: 'rerun', indeterminateOpen: 2 });
const ui = await verdict('UI phase, clean with items for design review', { round: 1, shippedUi: true, roster: L(G, 'design-reviewer', 'qa') },
  { [G]: result(), qa: result(), 'design-reviewer': result({}, { needsHumanReview: 2 }) }, { nextStep: 'done' });
await verdict('UI phase, app would not start', { round: 1, shippedUi: true, roster: L(G, 'design-reviewer', 'qa') },
  { [G]: result(), qa: result({}, { indeterminate: 1 }), 'design-reviewer': result() }, { nextStep: 'rerun', activeLenses: ['qa'], fullReviewLenses: [] });
const phone = { test: 'Open the list on a phone', expected: 'Every price shows', why_human: 'needs a real phone' };
await verdict('a check that needs a real phone does not hold the loop', { round: 1, risk: 'small', shippedUi: true, roster: L(G, 'qa') },
  { [G]: result(), qa: result({}, { humanChecks: [phone] }) },
  { nextStep: 'done', stopLoop: true, activeLenses: [], indeterminateOpen: 0, humanChecks: [{ lens: 'qa', ...phone }] });
await verdict('nor in round 3', { ...r3, roster: L('qa') }, { qa: result({}, { humanChecks: [phone] }) }, { nextStep: 'done', needsOperatorDecision: false });
await verdict('a reviewer that did not start is missing, with the error', { round: 1, roster: gate }, { [G]: new Error("agent type 'x' not found. Available agents: a, b") },
  { nextStep: 'rerun', missingLenses: [G], notRun: [{ label: `r1/${G}`, error: "agent type 'x' not found." }] });

await rejects('a round 4', { round: 4, previousSha: 'x', roster: gate }, /round/);
await rejects('a high-risk roster without security-auditor', { round: 1, risk: 'high', roster: gate }, /Missing: security-auditor/);
await rejects('design-reviewer on a small phase', { round: 1, risk: 'small', shippedUi: true, roster: L(G, 'design-reviewer', 'qa') }, /Not expected: design-reviewer/);
await rejects('a normal UI roster without design-reviewer', { round: 1, shippedUi: true, roster: L(G, 'qa') }, /Missing: design-reviewer/);
await rejects('a UI roster without qa', { round: 1, shippedUi: true, roster: L(G, 'design-reviewer') }, /Missing: qa/);
await rejects('a roster without code-review-gate', { round: 1, roster: L(S) }, /Missing: code-review-gate/);
await rejects('verifier as a reviewer', { round: 1, roster: L(G, 'verifier') }, /unknown lens/);
await rejects('an unknown risk', { round: 1, risk: 'hgih', roster: gate }, /risk/);
await rejects('a re-check without previousSha', { round: 2, roster: gate }, /previousSha/);

const prompt = (out, lens) => out.calls.find((c) => bare(c.opts.agentType) === lens).prompt;
check('qa is always report-only', prompt(ui, 'qa').includes('report_only: true'));
check('every reviewer gets the frozen commit', [...high.calls, ...ui.calls].every((c) => c.prompt.includes('sha2')));
const mixed = await run({ ...r2, roster: [{ lens: G }, { lens: S, scope: 'full', inputs: { threatModelPath: ['04-01-PLAN.md', '04-02-PLAN.md'] } }], routing: { [G]: { effort: 'high' } } }, { [G]: result(), [S]: result() });
check('a re-check is limited to the fixes', prompt(mixed, G).includes('sha1..sha2') && prompt(mixed, G).includes('PHASE/reviews/round-1/') && /Do not repeat your full pass/.test(prompt(mixed, G)));
check('a full review in round 2 covers the whole phase', prompt(mixed, S).includes('the whole phase') && !prompt(mixed, S).includes('sha1..sha2'));
check('routing reaches only its own lens', mixed.calls[0].opts.effort === 'high' && !('effort' in mixed.calls[1].opts));
check('the security reviewer gets every plan', prompt(mixed, S).includes('04-01-PLAN.md') && prompt(mixed, S).includes('04-02-PLAN.md'));
check('round 1 records the phase base, a re-check only the fixes', high.diffBase === 'sha0' && mixed.diffBase === 'sha1' && prompt(mixed, G).includes('diff base: sha1'));
await rejects('a code review with no diff base', { round: 1, roster: [{ lens: G }] }, /diffBase/);
process.exit(failed);
JS

if node "$TMP/harness.mjs" "$ROOT/plugins/dev-kit-core/references/workflows/review-finders.workflow.mjs"; then
  echo "review-verdict-guards: PASS"
else
  echo "review-verdict-guards: FAIL"; exit 1
fi
