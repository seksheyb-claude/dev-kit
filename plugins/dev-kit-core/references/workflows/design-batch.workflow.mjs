/**
 * design-batch — initial-build fan-out for design-html's Batch Mode.
 *
 * Invoked by `skills/design-html/SKILL.md` ("Batch Mode (initial builds only)") whenever
 * the user asks for 2 or more pages in one request. One page = one Step-3 page-builder
 * subagent = one Claude Design project/file it writes.
 *
 * THIS SCRIPT CONTAINS ZERO JUDGMENT. Step 0 (design system check, model choice), Step 1
 * (per-page Implementation Spec), and Step 2 (layout strategy) all happen in the
 * orchestrator's turn before this call; each `args.pages[]` entry's `prompt` is that
 * output, fully rendered, verbatim — the script never authors or patches prompt text. The
 * script only fans the pre-rendered prompts out in parallel and collects what comes back.
 *
 * ── WHO TOUCHES screens.json ─────────────────────────────────────────────────────────
 * `.claude/design/screens.json` is the one shared mutable file every design-html
 * invocation upserts, and it has exactly one writer per run: the orchestrating skill,
 * serially, after this script returns — never a dispatched subagent, and never this
 * script (it has no filesystem access at all; see the authoring-checklist ban below).
 * Every page-builder subagent is told, in its rendered prompt, to skip that upsert. The
 * skill performs every upsert for the whole batch in one pass over the returned
 * `results[]`, after the join.
 *
 * ── args contract ────────────────────────────────────────────────────────────────────
 * {
 *   pages: [                          REQUIRED, minimum 2 entries (design-html's own
 *                                     routing rule sends exactly 1 page inline instead).
 *     {
 *       name:   string                REQUIRED. Screen name, e.g. "landing-page" — used
 *                                     as the agent label and echoed back for the
 *                                     screens.json upsert.
 *       prompt: string                REQUIRED. The fully-rendered Step-3 subagent prompt
 *                                     for this page — Implementation Spec, layout
 *                                     strategy, claude_design_system_id, existing project
 *                                     id if evolving, Claude Design workflow instructions,
 *                                     the AI-slop blacklist, and the report-back
 *                                     instruction (project_id, path(s), open_url, model
 *                                     used). Passed through untouched.
 *       agentType: string             optional. Defaults to the default workflow agent.
 *     }
 *   ]
 *   operatorModel: string             optional. The model the operator chose at design-html
 *                                     Step 0, forwarded verbatim to every page so the whole
 *                                     batch renders under one chosen model.
 * }
 *
 * Returns: { results[], dropped[] } — see the bottom of this file.
 *
 * MODEL AND EFFORT. The page builder has no agent file, so this script holds its default,
 * sonnet / medium. `args.routing?.['page-builder']` (optional `{model?, effort?}`) overrides it,
 * and `operatorModel` overrides both (references/model-routing.md). When a page names an
 * `agentType`, that agent's own file sets the default instead.
 */

export const meta = {
  name: 'design-batch',
  description:
    'Dispatches one Step-3 page-builder subagent per page for design-html Batch Mode initial builds, all bound to the same design system and (optionally) the same operator-chosen model. Every page writes its own file; no subagent touches screens.json.',
  whenToUse:
    'Called by the design-html skill Batch Mode when the user asks for 2 or more pages in one request. A single-page request is dispatched inline with a plain Agent call instead.',
  phases: [{ title: 'Batch build', detail: 'one page-builder per page, all in parallel' }],
}

// --- plugin agents: this block is the same in every script that names one (workflow-agent-guards.sh) ---
// A plugin agent starts only under `<plugin>:<name>`. Keys, labels and records keep the bare name; startAgent
// adds the prefix. It also keeps the reason when an agent does not start, which parallel() turns into null.
const PLUGIN_AGENTS = {
  "dev-kit-core": `
    accessibility-tester advisor-researcher assumptions-analyzer code-review-gate codebase-mapper
    compliance-auditor debugger dependency-manager design-reviewer doc-classifier doc-synthesizer
    doc-verifier domain-researcher gate-automation gate-plan-review gate-reverse-engineer health-reporter
    incident-responder market-researcher pattern-mapper penetration-tester performance-engineer
    phase-researcher plan-reviewer planner project-researcher qa research-synthesizer retro roadmapper
    security-auditor ui-checker ui-researcher verifier`,
  "dev-kit-data-ai": `
    ai-researcher eval-auditor eval-planner framework-selector`,
};
function qualifiedAgent(name) {
  const plugin = Object.keys(PLUGIN_AGENTS).find((p) => PLUGIN_AGENTS[p].split(/\s+/).includes(name));
  return name && plugin ? `${plugin}:${name}` : name;
}
const notRun = [];
async function startAgent(prompt, opts) {
  let error = "no result returned (skipped, or it died after retries)";
  try {
    const result = await agent(prompt, opts.agentType ? { ...opts, agentType: qualifiedAgent(opts.agentType) } : opts);
    if (result) return result;
  } catch (e) {
    error = String(e?.message ?? e).split(" Available agents:")[0];
  }
  notRun.push({ label: opts.label, error });
  log(`NOT RUN: ${opts.label}: ${error}`);
  return null;
}
const whyNotRun = (label) => notRun.findLast((n) => n.label === label)?.error ?? "no result returned";
const allErrors = () => notRun.map((n) => `${n.label}: ${n.error}`).join("; ");
// --- end of the shared block ---

// Mirrors design-html SKILL.md Step 3's "report back" contract field for field:
// `project_id`, path(s) written, `open_url` (never `serve_url`), and `model used`.
const PAGE_RESULT_SCHEMA = {
  type: 'object',
  required: ['project_id', 'paths', 'open_url', 'model_used'],
  properties: {
    project_id: { type: 'string', description: 'the Claude Design project id this page was written into' },
    paths: {
      type: 'array',
      items: { type: 'string' },
      description: 'every path written for this page (the .dc.html deliverable and any support files)',
    },
    open_url: {
      type: 'string',
      description:
        'the durable Claude Design open URL for this page — never a short-lived serve_url; SKILL Step 4 treats a serve_url here as the subagent having ignored instructions',
    },
    model_used: { type: 'string', description: 'the model the subagent actually ran under, for the always-dispatch policing check in SKILL Step 4' },
  },
}

const pages = Array.isArray(args.pages) ? args.pages : []
const operatorModel = typeof args.operatorModel === 'string' && args.operatorModel.length > 0 ? args.operatorModel : undefined

// Eager validation — throws before any dispatch, never partway through the fan-out.
if (pages.length < 2) {
  throw new Error(
    'args.pages must contain 2 or more entries — design-html routes exactly 1 page to a plain inline Agent call instead of this script (README §1).',
  )
}
const malformed = pages.filter((p) => !p || typeof p.name !== 'string' || !p.name || typeof p.prompt !== 'string' || !p.prompt)
if (malformed.length > 0) {
  throw new Error(
    `${malformed.length} page(s) missing a required name or prompt — every page's Implementation Spec and prompt are rendered in the orchestrator's turn (design-html Steps 0-3) before this call.`,
  )
}

log(
  `design-batch: ${pages.length} page(s) — ${pages.map((p) => p.name).join(', ')}. ${operatorModel ? `Operator-chosen model: ${operatorModel} (forwarded to every page).` : 'No operatorModel passed — pages use the default model.'} screens.json is not touched by this script or any dispatched subagent; the skill upserts it for the whole batch after this run returns.`,
)

const opts = (page) => {
  const built = {
    ...(page.agentType ? { agentType: page.agentType } : { model: 'sonnet', effort: 'medium' }),
    ...(args.routing?.['page-builder'] ?? {}),
    label: page.name,
    phase: 'Batch build',
    schema: PAGE_RESULT_SCHEMA,
  }
  // The operator's choice outranks everything else.
  if (operatorModel) built.model = operatorModel
  return built
}

phase('Batch build')
const raw = await parallel(pages.map((page) => () => startAgent(page.prompt, opts(page))))

const results = raw
  .map((r, i) => (r ? { name: pages[i].name, ...r } : null))
  .filter(Boolean)

const dropped = raw
  .map((r, i) => (r ? null : { name: pages[i].name, error: whyNotRun(pages[i].name) }))
  .filter(Boolean)

// A dropped page is NOT a built page. Silence here would read as full batch coverage.
for (const d of dropped) {
  log(
    `COVERAGE GAP: page "${d.name}" returned no usable result: ${d.error}. It may have been built but failed to report, or it may not have been built at all. It will NOT be upserted into screens.json, and it is not safe to hand to the user as done. Verify with list_files before re-dispatching (inline or in a smaller batch).`,
  )
}

log(
  `Done: ${results.length}/${pages.length} page(s) built, ${dropped.length} dropped. Next: the skill upserts .claude/design/screens.json for every entry in results[], then runs Step 4's refinement loop one page at a time (explicitly serial and human — never parallelised).`,
)

return {
  // One entry per page that returned a valid result — project_id, paths, open_url,
  // model_used, plus the page name for the screens.json upsert key.
  results,
  // Pages with no usable result at all. Distinct from a page that returned a BLOCKED-style
  // status inside its own prose (this contract has no such status field to conflate with —
  // a page either reports the full contract or it is dropped).
  dropped,
}
