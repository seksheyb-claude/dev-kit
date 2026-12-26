/**
 * review-finders — one round of the phase review: send the read-only reviewers to one frozen
 * commit, put their results on one severity ladder, and compute what happens next.
 *
 * Invoked by `skills/code-review-protocol/SKILL.md` for EVERY round, including a round with a
 * single reviewer: the verdict is computed here, so no round may bypass it. That makes this
 * script an exception to the "one unit goes inline" rule in `README.md` §1.
 *
 * ARGS
 *   frozenSha    string   REQUIRED. The commit every reviewer reads. Reviewers on different trees
 *                         produce findings that cannot be merged.
 *   phaseDir     string   REQUIRED. The phase directory (`PHASE/`), passed on as a path.
 *   round        integer  REQUIRED, 1..3. The first review is round 1.
 *   roster       array    REQUIRED, 1+ entries of { lens, inputs?, scope? }.
 *     lens                "code-review-gate" | "design-reviewer" | "qa" | "security-auditor"
 *     inputs              code-review-gate { branch, diffBase, priorRoundsGlob }  diffBase is a
 *                                          commit SHA; a re-check gets previousSha in its place
 *                         qa               { appUrl }
 *                         security-auditor { threatModelPath }  every plan file of the phase, as an
 *                                          array; a plain string is accepted for one plan
 *                         design-reviewer  { uiSpecPath }
 *     scope               "full" | "recheck". Default: full in round 1, recheck afterwards. Use
 *                         "full" after round 1 only for a lens in the previous `fullReviewLenses`.
 *   previousSha  string   REQUIRED when any entry has scope "recheck": the previous round's
 *                         frozenSha, so that previousSha..frozenSha is exactly the fixes.
 *   risk         string   optional, "small" | "normal" | "high". Default "normal".
 *   shippedUi    boolean  optional, default false. True when the phase shipped UI.
 *   routing      object   optional, { <lens>: {model?, effort?} }, only for a lens that differs
 *                         from its agent file's defaults (references/model-routing.md).
 *
 * ROUND 1 ROSTER, checked before dispatch
 *   code-review-gate always; qa exactly when the phase shipped UI; design-reviewer exactly when it
 *   shipped UI and risk is normal or high; security-auditor exactly when risk is high. Later rounds
 *   take the previous `activeLenses`.
 *
 * VERDICT (`nextStep`)
 *   P0/P1 open, round < 3                   fix_and_recheck
 *   unfinished check or missing lens,
 *     round < 3                             rerun, or fix_and_recheck when P2 is also open
 *   any of the above in round 3             ask_operator
 *   only P2 open                            fix_then_done — fixed, but starts no round
 *   nothing above P3                        done
 * P3, P4 and pre-existing problems are listed and never change the verdict. Neither does a check that
 * needs a real device, a real network or a person: it goes into `humanChecks`, and verification asks for it.
 *
 * ZERO JUDGMENT: risk, roster, inputs, routing and triage are the caller's. The totals are not
 * deduplicated across lenses, so they serve as a stop signal and not as a worklist.
 *
 * `qa` and `design-reviewer` always get `report_only: true`, with no argument to change it: in full
 * mode they write and commit, which would change the tree the others are reading. No lens needs worktree isolation,
 * because each writes only its own report.
 *
 * Lenses keep their bare names here and in the records. The shared block below starts `dev-kit-core:<lens>`.
 */

export const meta = {
  name: "review-finders",
  description:
    "One round of the phase review: read-only reviewers on one frozen commit, one severity ladder, and a computed next step. Triage and fixing stay with the caller.",
  whenToUse: "Called by the code-review-protocol skill for every round of a phase review.",
  phases: [{ title: "Find", detail: "all rostered reviewers in parallel, read-only, on the frozen commit" }],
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

const PHASE_TITLE = "Find";
const MAX_ROUNDS = 3;
const RISKS = ["small", "normal", "high"];
const SCOPES = ["full", "recheck"];
const LENSES = ["code-review-gate", "design-reviewer", "qa", "security-auditor"];

// The only copy of the mapping: buildPrompt() sends it verbatim.
const SEVERITY_MAPPING = {
  "code-review-gate": [
    "`severity` is your `counts`, unchanged.",
    "`indeterminate` = changed files or areas you could not read and judge; at least 1 when `complete` is false.",
  ],
  qa: [
    "Critical -> P0, High -> P1, Medium -> P2, Low -> P3.",
    "`indeterminate` = other flows you could not exercise; at least 1 when you could not run the app or had no browser.",
  ],
  "design-reviewer": [
    "BLOCKER -> P1, WARNING -> P2, BELOW BAR -> P3.",
    "`indeterminate` = pillars you could not score at all. Items marked `needs_human_review` go in `needsHumanReview` only: the milestone design review settles them.",
  ],
  "security-auditor": [
    "Each OPEN threat -> P0 with a demonstrated exploit path, else P1.",
    "A finding that is not OPEN: Critical -> P0, High -> P1, Medium -> P2, Low -> P3, Info -> P4.",
    "COULD_NOT_VERIFY -> `indeterminate`, never a severity.",
  ],
};

const COUNTS = {
  type: "object",
  required: ["P0", "P1", "P2", "P3", "P4"],
  properties: {
    P0: { type: "integer" },
    P1: { type: "integer" },
    P2: { type: "integer" },
    P3: { type: "integer" },
    P4: { type: "integer" },
  },
};

// Native fields mirror each agent's own output contract. Extra keys are allowed: a stray key must
// not cost a whole reviewer.
function lensSchema(native) {
  return {
    type: "object",
    required: ["reportPath", "severity", "indeterminate", "preExisting", "humanChecks", ...Object.keys(native)],
    properties: {
      reportPath: { type: "string", description: "Path to the report this lens wrote." },
      severity: { ...COUNTS, description: "Open problems this change added, on the shared ladder." },
      indeterminate: { type: "integer", description: "Checks this lens could not finish." },
      preExisting: { type: "integer", description: "Problems that were there before the change. Listed, never blocking." },
      humanChecks: {
        type: "array",
        description: "Checks only a person can do, on a real device or a real network. Empty when there are none.",
        items: {
          type: "object",
          required: ["test", "expected", "why_human"],
          properties: { test: { type: "string" }, expected: { type: "string" }, why_human: { type: "string" } },
        },
      },
      ...native,
    },
  };
}

const LENS_SCHEMAS = {
  "code-review-gate": lensSchema({
    findingsPath: { type: "string", description: "Path to the canonical findings.json." },
    complete: { type: "boolean", description: "The findings.json `complete` value." },
    counts: COUNTS,
  }),
  qa: lensSchema({
    issuesFound: { type: "integer" },
    healthScore: { type: "string", description: "The weighted health score as the agent reports it." },
  }),
  "security-auditor": lensSchema({
    openThreats: { type: "integer" },
    couldNotVerify: { type: "integer", description: "Threats that could not be verified. Not cleared." },
  }),
  "design-reviewer": lensSchema({
    findings: { type: "integer" },
    needsHumanReview: { type: "integer", description: "Items left for the milestone design review." },
  }),
};

const { frozenSha, phaseDir, round, previousSha, risk = "normal", shippedUi = false, roster: rawRoster } = args;

// Validation runs before any dispatch, so a malformed call costs no agents.
const fail = (message) => {
  throw new Error(`review-finders: ${message}`);
};
if (!frozenSha) fail("`frozenSha` is required — the commit every reviewer reads.");
if (!phaseDir) fail("`phaseDir` is required — reviewers derive their report paths from it.");
if (!Number.isInteger(round) || round < 1 || round > MAX_ROUNDS) {
  fail(`\`round\` must be an integer from 1 to ${MAX_ROUNDS} (got ${JSON.stringify(round)}). After round ${MAX_ROUNDS} the operator decides.`);
}
if (!RISKS.includes(risk)) fail(`\`risk\` must be one of ${RISKS.join(", ")} (got ${JSON.stringify(risk)}).`);
if (typeof shippedUi !== "boolean") fail(`\`shippedUi\` must be a boolean (got ${JSON.stringify(shippedUi)}).`);
if (!Array.isArray(rawRoster) || rawRoster.length === 0) fail("`roster` must be a non-empty array of { lens, inputs, scope } entries.");

const roster = rawRoster.map((entry) => {
  if (!LENSES.includes(entry?.lens)) fail(`unknown lens ${JSON.stringify(entry?.lens)}. Valid lenses: ${LENSES.join(", ")}.`);
  const scope = entry.scope ?? (round === 1 ? "full" : "recheck");
  if (!SCOPES.includes(scope)) fail(`"${entry.lens}" has scope ${JSON.stringify(scope)}; use ${SCOPES.join(" or ")}.`);
  if (round === 1 && scope !== "full") fail(`"${entry.lens}" cannot re-check in round 1; there is nothing to re-check.`);
  return { lens: entry.lens, inputs: entry.inputs || {}, scope };
});
const names = roster.map((entry) => entry.lens);
if (new Set(names).size !== names.length) {
  fail(`a lens is listed more than once (${names.join(", ")}). Two runs of one lens write the same report.`);
}
if (roster.some((entry) => entry.scope === "recheck") && !previousSha) {
  fail("`previousSha` is required for a re-check — previousSha..frozenSha is what gets re-checked.");
}
if (round === 1) {
  const expected = ["code-review-gate"];
  if (shippedUi && risk !== "small") expected.push("design-reviewer");
  if (shippedUi) expected.push("qa");
  if (risk === "high") expected.push("security-auditor");
  const absent = expected.filter((lens) => !names.includes(lens));
  const extra = names.filter((lens) => !expected.includes(lens));
  if (absent.length > 0 || extra.length > 0) {
    fail(
      `the round 1 roster for risk ${risk}, shippedUi ${shippedUi} is ${expected.join(", ")}.` +
        (absent.length > 0 ? ` Missing: ${absent.join(", ")}.` : "") +
        (extra.length > 0 ? ` Not expected: ${extra.join(", ")}.` : ""),
    );
  }
}

// Where a reviewer's diff starts. The record keeps it, and the ship step adds the records up.
const baseOf = (entry) => (entry.scope === "recheck" ? previousSha : entry.inputs.diffBase);
const gateEntry = roster.find((entry) => entry.lens === "code-review-gate");
const diffBase = (gateEntry ? baseOf(gateEntry) : previousSha) ?? null;
if (gateEntry && !diffBase) fail("code-review-gate needs `inputs.diffBase` — the commit its diff starts from.");

const PROMPT_INPUTS = {
  "code-review-gate": (i) => [
    `- round: ${round}`,
    ...(i.branch ? [`- branch: ${i.branch}`] : []),
    `- diff base: ${diffBase}`,
    ...(i.priorRoundsGlob ? [`- prior rounds: ${i.priorRoundsGlob}`] : []),
  ],
  qa: (i) => [...(i.appUrl ? [`- app URL: ${i.appUrl}`] : []), "- report_only: true"],
  "security-auditor": (i) => (i.threatModelPath?.length ? [`- threat model, one register per plan: ${[].concat(i.threatModelPath).join(", ")}`] : []),
  "design-reviewer": (i) => [...(i.uiSpecPath ? [`- UI spec: ${i.uiSpecPath}`] : []), "- report_only: true"],
};

// Inputs, scope and the shared counting rules only. `agents/<lens>.md` owns the procedure.
function buildPrompt(entry) {
  const scope =
    entry.scope === "full"
      ? "Scope: the whole phase."
      : `Scope: a re-check. The fixes are ${previousSha}..${frozenSha}; the previous round's findings are in ${phaseDir.replace(/\/+$/, "")}/reviews/round-${round - 1}/ and in your own last report. Check that each P0-P2 finding is fixed, finish the checks your last report lists as unfinished, then review the fixes and the code they touch. Do not repeat your full pass: no other pages, flows or files. Count only what is open now.`;
  return [
    `You are a reviewer in round ${round} of a phase review. Review the tree at commit ${frozenSha} and nothing else.`,
    "",
    "Inputs:",
    `- frozen SHA: ${frozenSha}`,
    `- phase dir: ${phaseDir}`,
    `- phase risk: ${risk}`,
    ...PROMPT_INPUTS[entry.lens](entry.inputs),
    "",
    scope,
    "",
    "Return these on top of your own fields:",
    "- `severity`: { P0, P1, P2, P3, P4 } — integer counts of open problems that this phase's change added. If you cannot tell whether a problem is older than the change, count it here.",
    "- `preExisting`: integer — problems that were there before the change. List them briefly in your report, apart from the rest.",
    "- `humanChecks`: array of { test, expected, why_human } — checks that need a real device, a real network or a person, so that nobody could do them here. Empty when there are none. They do not hold the review: verification asks a person. Never count them in `indeterminate`.",
    "- `indeterminate`: integer — other checks you could not finish. Never report an unfinished check as a zero.",
    "Your mapping:",
    ...SEVERITY_MAPPING[entry.lens].map((rule) => `- ${rule}`),
    "",
    "Report a problem only when you can say concretely how it fails. Finding nothing is a valid result.",
    "Read-only: write your own report at your own path, and change, fix or commit nothing else. Other reviewers are reading this tree. You are non-interactive.",
  ].join("\n");
}

function buildOpts(entry) {
  return {
    ...(args.routing?.[entry.lens] ?? {}),
    label: `r${round}/${entry.lens}`,
    phase: PHASE_TITLE,
    agentType: entry.lens,
    schema: LENS_SCHEMAS[entry.lens],
  };
}

phase(PHASE_TITLE);
log(
  `Round ${round} of ${MAX_ROUNDS}, risk ${risk}, commit ${frozenSha}: ${roster.map((e) => `${e.lens} (${e.scope})`).join(", ")}.`,
);
if (args.risk === undefined) log("`risk` was not given; using normal.");

const raw = await parallel(roster.map((entry) => () => startAgent(buildPrompt(entry), buildOpts(entry))));

// An unreadable count is one unfinished check, never a zero. A native field that shows unfinished
// work wins over a lower `indeterminate`.
function normalize(result) {
  const count = (value) => (Number.isInteger(value) && value >= 0 ? value : null);
  const ladder = ["P0", "P1", "P2", "P3", "P4"].map((key) => count(result.severity?.[key]));
  const reported = count(result.indeterminate);
  const malformed = reported === null || ladder.includes(null);
  const [p0, p1, p2, p3, p4] = ladder.map((value) => value ?? 0);
  const native = Math.max(result.complete === false ? 1 : 0, count(result.couldNotVerify) ?? 0);
  return {
    blocking: p0 + p1,
    p2,
    advisory: p3 + p4,
    preExisting: count(result.preExisting) ?? 0,
    indeterminate: Math.max(reported ?? 0, native) + (malformed ? 1 : 0),
    malformed,
  };
}

const lenses = [];
const missingLenses = [];
const cleanLenses = [];
const activeLenses = [];
const fullReviewLenses = [];
const humanChecks = [];
const totals = { blocking: 0, p2: 0, advisory: 0, preExisting: 0, indeterminate: 0 };

roster.forEach(({ lens }, i) => {
  const result = raw[i];
  if (!result) {
    missingLenses.push(lens);
    activeLenses.push(lens);
    fullReviewLenses.push(lens);
    log(`COVERAGE GAP: "${lens}" returned nothing in round ${round}: ${whyNotRun(`r${round}/${lens}`)}. It did not review this commit and is not clean.`);
    return;
  }
  lenses.push({ lens, ...result });
  const rollup = normalize(result);
  Object.keys(totals).forEach((key) => (totals[key] += rollup[key]));
  if (rollup.malformed) log(`MALFORMED COUNTS from "${lens}": treated as an unfinished check, not as clean.`);
  // An incomplete code review covers nothing for the ship step, so it starts over from the same base. Any
  // other lens only finishes the checks it left open.
  if (rollup.malformed || (lens === "code-review-gate" && rollup.indeterminate > 0)) fullReviewLenses.push(lens);
  if (Array.isArray(result.humanChecks)) humanChecks.push(...result.humanChecks.map((check) => ({ lens, ...check })));
  (rollup.blocking + rollup.p2 + rollup.indeterminate > 0 ? activeLenses : cleanLenses).push(lens);
  log(
    `${lens}: P0/P1 ${rollup.blocking}, P2 ${rollup.p2}, P3/P4 ${rollup.advisory}, pre-existing ${rollup.preExisting}, unfinished ${rollup.indeterminate}` +
      (result.needsHumanReview > 0 ? `, ${result.needsHumanReview} left for the milestone design review` : "") +
      (result.humanChecks?.length > 0 ? `, ${result.humanChecks.length} left for a person at verification` : "") +
      ` | ${result.reportPath}`,
  );
});

const unfinished = totals.indeterminate > 0 || missingLenses.length > 0;
let nextStep;
if (totals.blocking > 0 || unfinished) {
  if (round >= MAX_ROUNDS) nextStep = "ask_operator";
  else nextStep = totals.blocking + totals.p2 > 0 ? "fix_and_recheck" : "rerun";
} else {
  nextStep = totals.p2 > 0 ? "fix_then_done" : "done";
}

// Every fix gets a code review, whoever asked for it: the round's record counts its commits as reviewed.
if (nextStep === "fix_and_recheck" && !activeLenses.includes("code-review-gate")) {
  activeLenses.unshift("code-review-gate");
  const at = cleanLenses.indexOf("code-review-gate");
  if (at >= 0) cleanLenses.splice(at, 1);
}

log(
  `Round ${round} result: ${nextStep}. P0/P1 ${totals.blocking}, P2 ${totals.p2}, P3/P4 ${totals.advisory}, pre-existing ${totals.preExisting}, unfinished ${totals.indeterminate}, missing ${missingLenses.length}. Triage comes next; findings it dismisses can lower this verdict.`,
);

return {
  round,
  frozenSha,
  // Goes into findings.json as `diff_base`, beside `reviewed_sha`.
  diffBase,
  risk,
  // Each returned reviewer's own report, unmerged.
  lenses,
  // Reviewers that returned nothing. Never clean.
  missingLenses,
  // No P0-P2 and nothing unfinished: not sent out again. code-review-gate leaves this list when fixes follow.
  cleanLenses,
  // The next round's roster, when there is one.
  activeLenses,
  // The part of activeLenses that still owes a full review: missing, unreadable, or an incomplete code review.
  fullReviewLenses,
  // { lens, test, expected, why_human }. Not open work for this loop: they go into findings.json as
  // `human_checks`, and verification asks for each once.
  humanChecks,
  // { label, error } for every reviewer that did not start or returned nothing.
  notRun,
  // P0 + P1.
  blockingOpen: totals.blocking,
  p2Open: totals.p2,
  // P3 + P4.
  advisoryOpen: totals.advisory,
  preExistingOpen: totals.preExisting,
  indeterminateOpen: totals.indeterminate,
  // done | fix_then_done | fix_and_recheck | rerun | ask_operator
  nextStep,
  // No further review round is needed. P2 fixes may still be due: see nextStep.
  stopLoop: nextStep === "done" || nextStep === "fix_then_done",
  // Round limit reached with P0/P1 open, an unfinished check or a missing reviewer.
  needsOperatorDecision: nextStep === "ask_operator",
};
