/**
 * verify-phase — the verifier and the eval-auditor side by side, for a phase that has an AI
 * eval contract.
 * =============================================================================
 * Invoked by `plugins/dk/commands/verify/phase.md` (`/dk:verify:phase`) only when step 6 wrote
 * an AI eval contract (AI-SPEC.md) for the phase. Without one the verifier runs alone, and the
 * command dispatches it inline.
 *
 * ZERO JUDGMENT: the script dispatches, joins and reports. The agents own their procedures and
 * output formats; the caller decides what goes to `/dk:verify:remediate`. The script has no
 * filesystem or git access.
 *
 * No worktree: neither member commits, and they write different files (verifier:
 * PHASE/VERIFICATION.md and the gap plan; eval-auditor: PHASE/reviews/EVAL-REVIEW.md).
 *
 * ARGS
 * phase    string  REQUIRED. The phase id (`<NN>`).
 * branch   string  optional. Context for the verifier's report; nothing switches branches.
 * routing  object  optional. `{ verifier: {model?, effort?}, 'eval-auditor': {model?, effort?} }`,
 *                  only for a member that differs from its agent file's defaults
 *                  (references/model-routing.md).
 *
 * The shared block below starts them as `dev-kit-core:verifier` and `dev-kit-data-ai:eval-auditor`.
 *
 * RETURNS { phase, branch, verify, evalAudit, diedMembers[], blockedMembers[], notRun[] }
 * `diedMembers` returned nothing (a coverage gap). `blockedMembers` ran and returned a verdict
 * that blocks. The two are never merged.
 */

export const meta = {
  name: "verify-phase",
  description: "Phase verification with an AI eval contract: verifier and eval-auditor in parallel",
  whenToUse:
    "Called by /dk:verify:phase when the phase has an AI eval contract. Without one, the verifier is a plain inline call.",
  phases: [{ title: "Verify", detail: "verifier + eval-auditor, in parallel" }],
};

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

const PHASE_VERIFY = "Verify";

const AGENT_TYPES = { verifier: "verifier", evalAuditor: "eval-auditor" };

// Mirrors the VERIFICATION.md frontmatter in `agents/verifier.md`, plus the two paths it
// returns. `additionalProperties` stays open so an extra key never costs the verdict.
const VERIFIER_RESULT_SCHEMA = {
  type: "object",
  additionalProperties: true,
  required: ["status", "score", "app_run", "reportPath", "gaps", "human_verification"],
  properties: {
    status: { type: "string", enum: ["passed", "gaps_found", "human_needed"], description: "human_needed is not a pass." },
    score: { type: "string", description: '"N/M must-haves verified".' },
    app_run: { type: "string", enum: ["works", "broken", "not_verified", "not_applicable"] },
    reportPath: { type: "string", description: "Path to the written VERIFICATION.md." },
    gapPlanPath: { type: ["string", "null"], description: "Path to the gap plan. null when there are no gaps." },
    gaps: {
      type: "array",
      description: "Frontmatter `gaps`, missing tests included. [] when there are none.",
      items: {
        type: "object",
        additionalProperties: true,
        required: ["gap_id", "truth", "reason", "done_when", "cycles"],
        properties: {
          gap_id: { type: "string" },
          truth: { type: "string" },
          reason: { type: "string" },
          requirement: { type: "string" },
          done_when: { type: "string" },
          cycles: { type: "integer", minimum: 0, description: "Remediation cycles this gap has survived." },
        },
      },
    },
    human_verification: {
      type: "array",
      description: "[] when there are none.",
      items: {
        type: "object",
        additionalProperties: true,
        required: ["test", "expected", "why_human"],
        properties: { test: { type: "string" }, expected: { type: "string" }, why_human: { type: "string" },
          needed_before: { type: "string", enum: ["next-phase", "final-gate"] }, },
      },
    },
  },
};

// Mirrors `agents/eval-auditor.md` field for field: <step name="score_dimensions"> (the four
// statuses), <step name="audit_infrastructure"> (the five components, ok/partial/missing),
// <step name="calculate_scores"> (coverage/infra/overall + the four verdict bands) and
// <step name="write_eval_review"> (the EVAL-REVIEW.md sections). `blockers` is that agent's
// own finding classification — "an eval dimension is MISSING or a guardrail is unimplemented"
// — carried as its own array because the caller's remediation pass is defined over exactly it.
// COULD NOT DETERMINE is a first-class dimension status here, never collapsed into MISSING or
// PARTIAL, exactly as that agent's <adversarial_stance> requires.
const EVAL_AUDIT_SCHEMA = {
  type: "object",
  additionalProperties: true,
  required: ["overallScore", "verdict", "dimensions", "blockers"],
  properties: {
    overallScore: { type: "number", description: "(coverage x 0.6) + (infra x 0.4), 0-100." },
    verdict: {
      type: "string",
      enum: ["PRODUCTION READY", "NEEDS WORK", "SIGNIFICANT GAPS", "NOT IMPLEMENTED"],
      description: "The agent's own four bands (80-100 / 60-79 / 40-59 / 0-39). Never recomputed here.",
    },
    coverageScore: { type: "number", description: "covered/total x 100; total EXCLUDES COULD NOT DETERMINE." },
    infraScore: { type: "number", description: "The 5-component infrastructure score, 0-100." },
    dimensions: {
      type: "array",
      items: {
        type: "object",
        additionalProperties: true,
        required: ["dimension", "status"],
        properties: {
          dimension: { type: "string" },
          status: { type: "string", enum: ["COVERED", "PARTIAL", "MISSING", "COULD NOT DETERMINE"] },
          measurement: { type: "string", description: "Code / LLM Judge / Human." },
          finding: { type: "string" },
        },
      },
    },
    infrastructure: {
      type: "object",
      additionalProperties: true,
      description: "The five audited components, each ok/partial/missing.",
      properties: {
        tooling: { type: "string" },
        dataset: { type: "string" },
        cicd: { type: "string" },
        guardrails: { type: "string" },
        tracing: { type: "string" },
      },
    },
    blockers: {
      type: "array",
      items: { type: "string" },
      description:
        "One entry per MISSING dimension or unimplemented guardrail — the agent's BLOCKER tier. Empty array when none. PARTIAL items are its WARNING tier and do NOT belong here.",
    },
    reviewPath: { type: "string", description: "Path to the written EVAL-REVIEW.md." },
  },
};

const { phase: phaseId, branch = null } = args;

if (!phaseId) {
  throw new Error("verify-phase: args.phase is required (the phase id, `<NN>`).");
}
if (branch !== null && typeof branch !== "string") {
  throw new Error("verify-phase: args.branch, when present, must be a string branch name.");
}

function verifierPrompt() {
  return [
    `Verify phase ${phaseId}.`,
    ...(branch ? [`Branch under verification: ${branch}. Do not switch branches.`] : []),
    "Return the JSON matching the required schema, with explicit empty arrays where there is nothing to list.",
  ].join("\n");
}

function evalAuditorPrompt() {
  return [
    `Audit the evaluation coverage of phase ${phaseId} against its AI-SPEC.md evaluation plan, and write EVAL-REVIEW.md.`,
    "The caller has confirmed that the eval contract exists. Do not commit, and do not wait for a user.",
    "Return `blockers` with one entry per MISSING dimension or unimplemented guardrail, or an empty array. Keep " +
      "COULD NOT DETERMINE as its own status.",
  ].join("\n");
}

function agentOpts(agentType, schema) {
  return {
    ...(args.routing?.[agentType] ?? {}),
    label: `verify-phase:${phaseId}:${agentType}`,
    phase: PHASE_VERIFY,
    agentType,
    schema,
  };
}

const units = [
  {
    label: "verifier",
    dispatch: () => startAgent(verifierPrompt(), agentOpts(AGENT_TYPES.verifier, VERIFIER_RESULT_SCHEMA)),
    gap: "COVERAGE GAP: the verifier returned nothing. The phase is not verified. Re-run it.",
  },
  {
    label: "eval-auditor",
    dispatch: () => startAgent(evalAuditorPrompt(), agentOpts(AGENT_TYPES.evalAuditor, EVAL_AUDIT_SCHEMA)),
    gap: "COVERAGE GAP: the eval-auditor returned nothing. Eval coverage is not audited. Re-run it.",
  },
];

phase(PHASE_VERIFY);
log(`verify-phase ${phaseId}: dispatching ${units.map((u) => u.label).join(" and ")}.`);

// parallel() never rejects: a failed member comes back as null.
const results = await parallel(units.map((u) => u.dispatch));

const diedMembers = [];
units.forEach((unit, i) => {
  if (results[i]) return;
  const reason = `${unit.gap} Cause: ${whyNotRun(`verify-phase:${phaseId}:${unit.label}`)}`;
  diedMembers.push({ member: unit.label, reason });
  log(reason);
});
if (diedMembers.length === units.length) {
  throw new Error(`verify-phase: both members failed for phase ${phaseId}. Nothing was checked; re-run. ${allErrors()}`);
}

const verify = results[0] || null;
const evalAudit = results[1] || null;

const blockedMembers = [];
if (verify) {
  log(
    `verifier: ${verify.status} | ${verify.score} | app ${verify.app_run} | ${verify.gaps.length} gap(s) | ` +
      `${verify.human_verification.length} human item(s) | ${verify.reportPath}`,
  );
  if (verify.status !== "passed") blockedMembers.push({ member: "verifier", signal: verify.status });
}
if (evalAudit) {
  log(`eval-auditor: ${evalAudit.verdict} (${evalAudit.overallScore}/100) | ${evalAudit.blockers.length} BLOCKER(s)`);
  if (evalAudit.blockers.length > 0) blockedMembers.push({ member: "eval-auditor", signal: "BLOCKER" });
}

return { phase: phaseId, branch, verify, evalAudit, diedMembers, blockedMembers, notRun };
