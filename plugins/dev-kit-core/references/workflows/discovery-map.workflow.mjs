/**
 * discovery-map — Discovery wave 1, sized by the phase's risk level.
 *
 * Invoked by `plugins/dk/commands/discover/phase.md`, which then runs wave 2 in the same step. The
 * caller passes the level:
 *
 *   normal  what this phase needs: the `phase-researcher` when it needs outside knowledge, and
 *           `codebase-mapper`s when the repo is large and this part is unmapped. The caller says
 *           which, through `research` and `mapperFoci`
 *   high    the fixed set of 6: four `codebase-mapper`s (tech/arch/quality/concerns), the
 *           `assumptions-analyzer`, and the `phase-researcher`
 *
 * `small` skips discovery, so it never reaches this script and is rejected. A single unit, whether
 * a normal phase needs only one or one dropped unit is re-run, is an inline Agent call.
 *
 * -----------------------------------------------------------------------------
 * args contract
 * -----------------------------------------------------------------------------
 *   phase             string   REQUIRED. Phase number/id (e.g. "03"), used in log lines and in
 *                               the assumptions-analyzer prompt.
 *   phaseDir          string   REQUIRED. This milestone's folder for the phase, created by the caller.
 *                               Phase numbers repeat in every milestone, so an agent that looks for
 *                               the folder by number alone can pick an older one.
 *   risk              string   "normal" | "high". Selects the roster. Absent means "high": a
 *                               caller that forgets it gets the full set, never a silently
 *                               reduced one.
 *   mapperFoci        string[] `normal` only, default []. The focuses to map, from "tech",
 *                               "arch", "quality" and "concerns". "arch" answers where new code
 *                               belongs. Ignored on `high`, which always maps all four.
 *   research          boolean  `normal` only, default true. False leaves the phase-researcher out.
 *                               Ignored on `high`, which always runs it.
 *   calibrationTier   string   REQUIRED. One of assumptions-analyzer's/phase-researcher's tiers
 *                               ("full_maturity" | "standard" | "minimal_decisive"). The CALLER
 *                               (`commands/discover/phase.md`) is the one that reads CLAUDE.md's
 *                               Discovery Calibration section and defaults a missing/blank
 *                               section to "standard" — that defaulting rule lives in the
 *                               command, not here. This script passes whatever string it is
 *                               handed straight through with zero interpretation.
 *   roadmapPath       string   REQUIRED. Path to the milestone's ROADMAP.md. Used only by the
 *                               phase-researcher dispatch (see the STRUCTURAL ISOLATION note
 *                               below) — never read from disk by this script itself.
 *   phaseDescription  string   REQUIRED. The phase's description/goal text (should already
 *                               carry its own phase number/name identifier, since the
 *                               phase-researcher prompt builder below accepts no separate
 *                               `phase` parameter — see STRUCTURAL ISOLATION).
 *   milestone         string   optional. Milestone id `<M>`, e.g. "M2". Passed to the
 *                               assumptions-analyzer only, so it can locate
 *                               `docs/milestones/<M>/ROADMAP.md` and any prior phase
 *                               `CONTEXT.md` files itself, per its own documented Process step
 *                               1-2. Omitted entirely when absent — the agent still runs, it
 *                               just has to resolve `<M>` on its own.
 *   scopePaths        string[] optional. Repo-relative path prefixes to scope exploration to —
 *                               threaded through to every codebase-mapper dispatch as that
 *                               agent's own documented `--paths` hint (the incremental-remap
 *                               path used by the post-execute codebase-drift gate). Omitted
 *                               entirely when absent, which is codebase-mapper's own default
 *                               (whole-repo scan).
 *
 * -----------------------------------------------------------------------------
 * DESIGN RATIONALE — why `high` has a fixed roster
 * -----------------------------------------------------------------------------
 * On `high` the caller cannot drop a unit, by accident or otherwise: `mapperFoci` and `research` are
 * ignored. On `normal` the caller sizes the wave to the phase, and `notDispatched` names every unit
 * that was left out, so a smaller wave is always visible.
 *
 * STRUCTURAL ISOLATION (the phase-researcher / codebase-map problem). The codebase-mapper
 * agents in THIS SAME WAVE are rewriting `docs/global/codebase/{STACK,ARCHITECTURE,...}.md` —
 * the very documents the phase-researcher would normally be free to read for context. If the
 * phase-researcher read them mid-wave, it could read a half-written map (a mapper agent still
 * mid-Write, or one that already returned while another is still exploring) and cite it as
 * ground truth. The fix is not a runtime warning telling the phase-researcher "don't read the
 * map" — model instructions are exactly the kind of thing that gets skipped under context
 * pressure. The fix is structural: `buildResearcherPrompt(roadmapPath, phaseDescription, phaseDir)` below
 * takes exactly those three parameters and closes over nothing else — no `scopePaths`, no
 * `milestone`, no reference to `docs/global/codebase/` — so there is no code path by which this
 * script could thread map content, or even a map *path*, into that prompt. It is structurally
 * impossible for this dispatch to leak the map, not merely instructed not to.
 *
 * `grayAreasOpen` in the phase-researcher's returned schema (below) is not cosmetic: it is the
 * exact list Discovery wave 2 (`discovery-research.workflow.mjs`, dispatched by
 * the same `commands/discover/phase.md`) needs to fan its advisor-researchers out over, one per gray
 * area. The caller passes `research.grayAreasOpen` from this script's return straight into that
 * wave's args — this script's return shape is that handoff's input contract, not just a report.
 *
 * ZERO JUDGMENT LIVES HERE. The risk level, what a normal phase needs, the calibration-tier default, the
 * roadmap path, and the phase description are all decided by the CALLER
 * (`commands/discover/phase.md`, which reads CLAUDE.md's Discovery Calibration section). Folding
 * the assumptions and the phase-relevant map findings into the phase's CONTEXT.md is also the
 * caller's job — explicitly, per its own routing note — never this script's. This script only
 * dispatches that level's roster, classifies what came back, and returns a worklist.
 *
 * ISOLATION: NONE of these dispatches uses `isolation:'worktree'`. All are read/analyze
 * agents; only the codebase-mappers write anything at all (their own Write tool to
 * `docs/global/codebase/*.md`, one distinct document set per focus — tech/arch/quality/concerns
 * never touch the same file), and none of them makes a git commit. There is no concurrent
 * mutation of a shared branch or shared file to isolate, so a worktree would only buy
 * provisioning latency for nothing.
 *
 * AGENTS. Each agent's own `.md` file owns its procedure and output contract; the prompts carry only its
 * inputs. The shared block below starts them as `dev-kit-core:<name>`.
 *
 * Returns: { phase, risk, mappers, assumptions, research, notDispatched, missingUnits } — see the
 * bottom of this file. A `null` `assumptions` or `research` was either not asked for at this risk
 * level (named in `notDispatched`, not a gap) or dropped (named in `missingUnits`, COVERAGE GAP
 * logged); `mappers` only ever contains units that actually returned.
 *
 * MODEL AND EFFORT. Each agent's file sets its default. `args.routing` (optional, `{model, effort}`
 * per agent type: `codebase-mapper`, `assumptions-analyzer`, `phase-researcher`) carries only the values
 * that `references/model-routing.md` changes for this phase; an absent entry means the default.
 */

export const meta = {
  name: "discovery-map",
  description:
    "Discovery wave 1, sized by phase risk: normal runs the phase-researcher and the codebase-mappers the caller asks for; high runs four codebase-mappers (tech/arch/quality/concerns), the assumptions-analyzer, and the phase-researcher. One parallel fan-out; the fold stays with the caller.",
  whenToUse:
    "Phase risk is high, or normal with 2 or more units to run. A small phase skips discovery. A single unit is an inline Agent call.",
  phases: [
    { title: "Discovery fan-out", detail: "normal: the units the caller asks for; high: 4 mappers + assumptions-analyzer + phase-researcher" },
  ],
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

const PHASE_TITLE = "Discovery fan-out";

// A fixed roster, so there is no override in `args`.
const AGENT_TYPES = {
  mapper: "codebase-mapper",
  assumptions: "assumptions-analyzer",
  research: "phase-researcher",
};

const FOCI = ["tech", "arch", "quality", "concerns"];

// Mirrors codebase-mapper's own "## Mapping Complete" confirmation format field-for-field
// (agents/codebase-mapper.md, <step name="return_confirmation">): **Focus:** and the
// **Documents written:** bullet list. `additionalProperties` left open so a stray extra key
// never costs the whole unit.
const MAPPER_SCHEMA = {
  type: "object",
  additionalProperties: true,
  required: ["focus", "documentsWritten"],
  properties: {
    focus: { type: "string", description: "Verbatim focus area, one of tech/arch/quality/concerns." },
    documentsWritten: {
      type: "array",
      items: { type: "string" },
      description: "Repo-relative paths under docs/global/codebase/ actually written this run.",
    },
  },
};

// Mirrors assumptions-analyzer's <output_format> field-for-field (agents/assumptions-analyzer.md):
// each "### [Area Name]" block's Assumption/Why this way/If wrong/Confidence bullets become one
// `assumptions[]` entry; the "## Needs External Research" list becomes `needsExternalResearch`.
// `additionalProperties` left open so a stray extra key never costs the whole unit.
const ASSUMPTIONS_SCHEMA = {
  type: "object",
  additionalProperties: true,
  required: ["assumptions", "needsExternalResearch"],
  properties: {
    assumptions: {
      type: "array",
      items: {
        type: "object",
        required: ["area", "assumption", "whyThisWay", "ifWrong", "confidence"],
        properties: {
          area: { type: "string" },
          assumption: { type: "string" },
          whyThisWay: { type: "string", description: "Evidence from codebase, with cited file paths." },
          ifWrong: { type: "string", description: "Concrete consequence if this assumption is wrong." },
          confidence: { type: "string", enum: ["Confident", "Likely", "Unclear"] },
        },
      },
    },
    needsExternalResearch: {
      type: "array",
      items: { type: "string" },
      description: "Topics codebase analysis alone could not settle; empty array if none.",
    },
  },
};

// NOT a field-for-field mirror of phase-researcher's own "## RESEARCH COMPLETE" structured
// return (agents/phase-researcher.md § Return) — that block is markdown prose, not
// JSON, and uses no keys named `researchPath` or `grayAreasOpen`. This schema instead names the
// two facts Discovery wave 2 actually needs out of that prose: `researchPath` corresponds to its
// "### File Created" line (`$PHASE_DIR/RESEARCH.md`), and `grayAreasOpen` corresponds to its
// "### Open Questions" list. `grayAreasOpen` is the direct input to
// `discovery-research.workflow.mjs`'s per-gray-area advisor fan-out — see DESIGN RATIONALE above.
const RESEARCH_SCHEMA = {
  type: "object",
  additionalProperties: true,
  required: ["researchPath", "grayAreasOpen"],
  properties: {
    researchPath: { type: "string", description: "Path to the written RESEARCH.md." },
    grayAreasOpen: {
      type: "array",
      items: { type: "string" },
      description: "Open questions from RESEARCH.md's Open Questions section — one per gray area.",
    },
  },
};

// Eager arg validation — throw with actionable messages BEFORE any phase()/dispatch.
const { phase: phaseId, phaseDir, risk = "high", mapperFoci = [], research: wantResearch = true, calibrationTier, roadmapPath, phaseDescription, milestone, scopePaths } = args;

if (!phaseId) throw new Error("discovery-map workflow: `phase` arg is required (phase number/id, e.g. \"03\").");
if (typeof phaseDir !== "string" || phaseDir.trim() === "") {
  throw new Error(
    "discovery-map workflow: `phaseDir` arg is required (docs/milestones/<M>/phases/<NN>-<slug>/). Phase numbers " +
      "repeat in every milestone, so the caller names the folder.",
  );
}
if (risk !== "normal" && risk !== "high") {
  throw new Error(
    `discovery-map workflow: \`risk\` must be "normal" or "high", got ${JSON.stringify(risk)}. A small phase ` +
      "skips discovery and never dispatches this script.",
  );
}
if (risk === "normal") {
  if (!Array.isArray(mapperFoci) || mapperFoci.some((f) => !FOCI.includes(f)) || new Set(mapperFoci).size !== mapperFoci.length) {
    throw new Error(
      `discovery-map workflow: \`mapperFoci\` must be an array of distinct focuses from ${FOCI.join(", ")}, got ${JSON.stringify(mapperFoci)}.`,
    );
  }
  if (typeof wantResearch !== "boolean") {
    throw new Error(`discovery-map workflow: \`research\` must be true or false, got ${JSON.stringify(wantResearch)}.`);
  }
  if (mapperFoci.length + (wantResearch ? 1 : 0) < 2) {
    throw new Error(
      "discovery-map workflow: a normal phase asked for fewer than 2 units. Dispatch a single unit as a plain " +
        "inline Agent call, and run nothing when the phase needs none.",
    );
  }
}
if (!calibrationTier) {
  throw new Error(
    "discovery-map workflow: `calibrationTier` arg is required. The caller (commands/discover/phase.md) " +
      "reads CLAUDE.md's Discovery Calibration section and defaults to \"standard\" when that section is " +
      "missing or blank — this script never guesses a default itself.",
  );
}
if (!roadmapPath) throw new Error("discovery-map workflow: `roadmapPath` arg is required (path to ROADMAP.md).");
if (!phaseDescription) {
  throw new Error("discovery-map workflow: `phaseDescription` arg is required (the phase's description/goal text).");
}
const scopePathList = Array.isArray(scopePaths) ? scopePaths : [];
const foci = risk === "high" ? FOCI : mapperFoci;
const withResearch = risk === "high" || wantResearch;

// Inputs only — codebase-mapper.md owns the exploration procedure and document templates.
function buildMapperPrompt(focus) {
  const lines = [
    foci.length > 1
      ? `You are one of ${foci.length} codebase-mapper agents dispatched in parallel this wave, each with a ` +
        "different focus. Cover ONLY your own focus area — do not write another focus area's documents."
      : "You are the only codebase-mapper this wave. Cover ONLY your own focus area and leave the other " +
        "focus areas' documents as they are.",
    "",
    `Focus: ${focus}`,
  ];
  if (scopePathList.length > 0) lines.push(`--paths ${scopePathList.join(",")}`);
  lines.push(
    "",
    "Follow your own process and document templates exactly, at full depth. You are non-interactive: " +
      "never wait for a user.",
  );
  return lines.join("\n");
}

// Inputs only — assumptions-analyzer.md owns the analysis procedure and output contract. Passes
// through exactly what this script's own args carry (phase, phaseDescription, calibrationTier,
// and milestone when present) — no `prior_decisions` or `codebase_hints` text is synthesized
// here, since this script has neither; the agent reads prior CONTEXT.md files itself per its own
// Process step 2.
function buildAssumptionsPrompt() {
  const lines = [
    `Phase: ${phaseId}`,
    `Phase directory: ${phaseDir}`,
    `Phase goal: ${phaseDescription}`,
    `Calibration tier: ${calibrationTier}`,
  ];
  if (milestone) lines.push(`Milestone: ${milestone}`);
  lines.push(
    "",
    "Follow your own Process and Output format exactly, at the depth your calibration tier specifies. " +
      "You are non-interactive: never wait for a user.",
  );
  return lines.join("\n");
}

// Inputs only, and DELIBERATELY only these three parameters — see STRUCTURAL ISOLATION above.
// This function closes over nothing from the outer scope (`milestone`, `scopePathList`, the
// codebase-mapper dispatches happening in the same wave) so that leaking any of it into the
// phase-researcher's prompt is not a discipline problem, it is a function-signature impossibility.
function buildResearcherPrompt(roadmapPath, phaseDescription, phaseDir) {
  return [
    `Phase directory (PHASE_DIR): ${phaseDir}`,
    `Roadmap: ${roadmapPath}`,
    `Phase description: ${phaseDescription}`,
    "",
    "docs/global/codebase/ is being rewritten by codebase-mapper in this SAME wave, in parallel " +
      "with you. Do NOT read any file under docs/global/codebase/ — it may be half-written right now. " +
      "Research this phase's domain from the roadmap and phase description above plus external " +
      "sources only.",
    "",
    "Follow your own execution flow and output contract exactly. You are non-interactive: never wait " +
      "for a user.",
  ].join("\n");
}

function buildOpts(label, agentType, schema) {
  // args.routing?.[agentType] holds only values that differ from the agent file; spread first so the
  // always-set keys below win.
  return {
    ...(args.routing?.[agentType] ?? {}),
    label,
    phase: PHASE_TITLE,
    agentType,
    schema,
  };
}

// The roster for this risk level (see DESIGN RATIONALE above).
const units = [
  ...foci.map((focus) => ({
    kind: "mapper",
    label: `mapper:${focus}`,
    focus,
    dispatch: () => startAgent(buildMapperPrompt(focus), buildOpts(`mapper:${focus}`, AGENT_TYPES.mapper, MAPPER_SCHEMA)),
  })),
  ...(risk === "high"
    ? [
        {
          kind: "assumptions",
          label: "assumptions-analyzer",
          dispatch: () =>
            startAgent(buildAssumptionsPrompt(), buildOpts("assumptions-analyzer", AGENT_TYPES.assumptions, ASSUMPTIONS_SCHEMA)),
        },
      ]
    : []),
  ...(withResearch
    ? [
        {
          kind: "research",
          label: "phase-researcher",
          dispatch: () =>
            startAgent(
              buildResearcherPrompt(roadmapPath, phaseDescription, phaseDir),
              buildOpts("phase-researcher", AGENT_TYPES.research, RESEARCH_SCHEMA),
            ),
        },
      ]
    : []),
];

// Units the full set has and this run does not. Reported apart from missingUnits: a unit nobody
// dispatched is not a coverage gap.
const notDispatched = [...FOCI.map((f) => `mapper:${f}`), "assumptions-analyzer", "phase-researcher"].filter(
  (label) => !units.some((u) => u.label === label),
);

phase(PHASE_TITLE);
log(
  `discovery-map: phase ${phaseId}, risk ${risk}, calibration ${calibrationTier} — dispatching ${units.length} unit(s): ` +
    units.map((u) => u.label).join(", "),
);

// parallel() is a barrier and never rejects; a failed/skipped thunk yields null.
const raw = await parallel(units.map((u) => () => u.dispatch()));

const mappers = [];
const missingUnits = [];
let assumptions = null;
let research = null;

raw.forEach((result, i) => {
  const unit = units[i];
  if (result) {
    if (unit.kind === "mapper") mappers.push({ focus: unit.focus, ...result });
    else if (unit.kind === "assumptions") assumptions = result;
    else if (unit.kind === "research") research = result;
    return;
  }

  missingUnits.push(unit.label);
  // A dropped unit is a coverage gap, never a silent one — and the fold that follows this wave
  // is provisional until it is covered.
  if (unit.kind === "mapper") {
    log(
      `COVERAGE GAP: the "${unit.focus}" codebase-mapper lens returned nothing (agent failed or was ` +
        `skipped). docs/global/codebase/ is missing or stale for that lens — the fold that follows this ` +
        "wave is PROVISIONAL until this lens is re-run.",
    );
  } else if (unit.kind === "assumptions") {
    log(
      "COVERAGE GAP: the assumptions-analyzer lens returned nothing (agent failed or was skipped). " +
        "This phase has NO structured assumptions from this wave — the fold that follows is PROVISIONAL " +
        "until this lens is re-run.",
    );
  } else {
    log(
      "COVERAGE GAP: the phase-researcher lens returned nothing (agent failed or was skipped). " +
        "RESEARCH.md was not written and grayAreasOpen is unknown — Discovery wave 2 has nothing to fan " +
        "out over until this lens is re-run. The fold that follows this wave is PROVISIONAL.",
    );
  }
});

if (missingUnits.length === units.length) {
  throw new Error(
    `discovery-map workflow: no unit returned a result, so there is nothing to fold. ${allErrors()}`,
  );
}

log(
  `discovery-map: ${units.length - missingUnits.length}/${units.length} units returned ` +
    `(${mappers.length} mapper(s), assumptions ${assumptions ? "ok" : risk === "high" ? "MISSING" : "not dispatched"}, research ${research ? "ok" : withResearch ? "MISSING" : "not dispatched"}). ` +
    "Folding the assumptions and phase-relevant map findings into the phase's CONTEXT.md is the caller's job, not this script's.",
);

// Returned to the caller (commands/discover/phase.md), which folds the assumptions and the
// phase-relevant map findings into the phase's CONTEXT.md itself — this script never does that
// fold. `research.grayAreasOpen`, when present, is Discovery wave 2's direct input.
return {
  phase: phaseId,
  risk,
  // Only units that actually returned; a dropped focus is named in `missingUnits`, never
  // represented here as an empty/placeholder entry.
  mappers,
  // null means dropped (see the COVERAGE GAP log above) or, at normal risk, not dispatched (see
  // `notDispatched`) — never "assumptions: none found".
  assumptions,
  // null means dropped or, at normal risk, not dispatched (see `notDispatched`).
  // `research.grayAreasOpen` feeds discovery-research's args directly.
  research,
  // Units left out by design. Not a gap and not a re-dispatch worklist.
  notDispatched,
  // Every unit label that returned nothing this run — the caller's re-dispatch worklist.
  missingUnits,
  // { label, error } for every agent that did not start or returned nothing.
  notRun,
};
