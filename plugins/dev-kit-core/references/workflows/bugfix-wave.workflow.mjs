/**
 * bugfix-wave — a full multi-wave bug-fix run whose tracks merge themselves.
 *
 * Called by `skills/bugfix-wave/SKILL.md` section 4 when there are 2 or more tracks. One track = one
 * agent = one git worktree = one branch cut from the source branch. The orchestrator has already
 * classified the findings, grouped them, ordered the waves and written the prompts; this script only
 * fans out a wave, waits for it, and starts the next.
 *
 * ALL WAVES RUN HERE, unlike sprint-execution. Tracks merge into the source branch themselves, so when
 * wave N+1 cuts its branches, wave N's fixes are already there. sprint-execution writes state after
 * each wave and needs an orchestrator turn for it; this skill writes nothing until the end.
 *
 * GIT PRECONDITIONS
 * 1. No working tree may have `sourceBranch` checked out, or git rejects every push into it with
 *    "branch is currently checked out". The orchestrator runs `git checkout --detach` first.
 * 2. Tracks race on the ref. The loser gets a non-fast-forward rejection, merges and retries. One that
 *    runs out of retries returns unmerged. That is expected: `unmerged` and `branches` are the
 *    worklist for section 5, which the orchestrator runs also when this script dies, because the
 *    script has no git or filesystem access.
 *
 * args
 *   sourceBranch  string   REQUIRED. The branch tracks are cut from and merge into. Never assume `main`.
 *   rules         string   REQUIRED. The skill's "Track rules" block, verbatim. Goes into every prompt.
 *   waves         array    REQUIRED. In order; each { wave?: number, tracks: [...] }. `wave` defaults to
 *                          index + 1 and only picks the progress group. Each track:
 *     name        string   REQUIRED. e.g. "track-schema"
 *     branch      string   REQUIRED. The branch the agent creates, e.g. "bugfix/w1-track-schema"
 *     prompt      string   REQUIRED. The findings, the files it owns and the files it must not touch
 *     model       "haiku" | "sonnet" | "opus"
 *     effort      "low" | "medium" | "high", or "xhigh" | "max" when the operator named it
 *     agentType   string   optional; the bare or the plugin-qualified name.
 *                          Without a model or effort a track runs at sonnet / medium, or at its
 *                          `agentType`'s own values when it names one.
 *   context       string   optional label for the log, e.g. "round 3 findings"
 *
 * Returns { context, sourceBranch, waves, handovers, dropped, unmerged, branches }; see the bottom.
 */

export const meta = {
  name: 'bugfix-wave',
  description:
    'Dispatches pre-classified bug-fix tracks wave by wave in one run. Every track in a wave runs concurrently in its own git worktree, merges itself back into the source branch, and returns; wave N+1 does not start until every wave-N track has returned.',
  whenToUse:
    'Called by the bugfix-wave skill once it has a wave and track plan with 2 or more tracks. A single-track wave plan is dispatched inline with a plain Agent call instead. Runs whole rounds unattended, so it composes with an adversarial review loop in one workflow.',
  // Static literal, as required — but wave count is data-driven. Waves 1-3 get their own
  // group; anything beyond collapses into "Wave 4+" (more than three waves is rare).
  phases: [
    { title: 'Wave 1', detail: 'tracks with no dependencies on other bugs' },
    { title: 'Wave 2', detail: 'tracks depending on wave 1 fixes or deferred for file conflicts' },
    { title: 'Wave 3', detail: 'tracks depending on wave 2' },
    { title: 'Wave 4+', detail: 'further waves, collapsed into one group' },
  ],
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

const PHASE_TITLES = ['Wave 1', 'Wave 2', 'Wave 3', 'Wave 4+']
const phaseTitleFor = (waveNumber) =>
  waveNumber >= 1 && waveNumber <= 3 ? PHASE_TITLES[waveNumber - 1] : PHASE_TITLES[3]

// The RETURN fields of the skill's track rules, and what `fixes.json` is built from.
// `additionalProperties` stays open: a stray key must not cost us the whole handover.
const CLOSE_HANDOVER_SCHEMA = {
  type: 'object',
  required: ['track', 'branch', 'merged', 'classes_fixed', 'unresolved', 'not_cleanly_fixed', 'conflicts_handed_off'],
  properties: {
    track: { type: 'string', description: 'track name, verbatim from the prompt' },
    branch: { type: 'string', description: 'branch the work was committed to' },
    merged: {
      type: 'boolean',
      description:
        'true only if `git push . HEAD:<sourceBranch>` actually succeeded. A track that hit "branch is currently checked out", exhausted its retries, or aborted on another track\'s file reports false — that is an expected outcome, not a failure to hide.',
    },
    merge_note: {
      type: 'string',
      description: 'when merged is false, the one-line reason (rejection text or abort cause). Empty or omitted when merged is true.',
    },
    classes_fixed: {
      type: 'array',
      description: 'one entry per bug (Mode 1) or defect class (Mode 2) actually fixed',
      items: {
        type: 'object',
        required: ['class', 'instances_touched', 'files', 'regression_guard'],
        properties: {
          class: { type: 'string', description: 'verbatim class name from findings.json, or the bug ID + summary in Mode 1' },
          instances_touched: { type: 'integer', minimum: 0, description: 'number of instances of the class fixed' },
          files: { type: 'array', items: { type: 'string' }, description: 'every file modified for this class' },
          regression_guard: { type: 'string', description: 'file + rule/test name + one line. A mechanical guard — documentation does not count. Empty only for a P2 without one.' },
        },
      },
    },
    unresolved: {
      type: 'array',
      description: 'classes that could not be fixed structurally; empty array if none',
      items: {
        type: 'object',
        required: ['class', 'rationale'],
        properties: {
          class: { type: 'string' },
          rationale: { type: 'string', description: 'one line on why it could not be fixed' },
        },
      },
    },
    not_cleanly_fixed: {
      type: 'array',
      description: 'findings not fixed, or fixed without proof. Never counted as fixed; empty array if none',
      items: {
        type: 'object',
        required: ['id', 'outcome', 'detail'],
        properties: {
          id: { type: 'string', description: 'finding ID or class name' },
          outcome: {
            type: 'string',
            enum: [
              'non-issue',
              'requires human verification',
              'rolled back: fix caused errors',
              'skipped: code context differs from finding',
            ],
          },
          detail: { type: 'string', description: 'one line' },
        },
      },
    },
    conflicts_handed_off: {
      type: 'array',
      description: "conflicts in files this track does not own, left for the orchestrator; empty array if none",
      items: {
        type: 'object',
        required: ['file', 'description'],
        properties: {
          file: { type: 'string' },
          description: { type: 'string' },
        },
      },
    },
  },
}

const context = typeof args.context === 'string' ? args.context : ''
const sourceBranch = args.sourceBranch
const rules = args.rules
const waves = Array.isArray(args.waves) ? args.waves : []

// Fail loudly and early rather than dispatching agents against a malformed contract.
if (!sourceBranch) {
  throw new Error(
    'args.sourceBranch is required — the branch tracks cut from and merge back into. Never hardcode `main`; pass the round/sprint working branch when that is the base.',
  )
}
if (typeof rules !== 'string' || !rules.includes('git push . HEAD:')) {
  throw new Error(
    "args.rules is required — pass the skill's Track rules block verbatim. Without it a track has no base sync, no merge protocol and no return fields.",
  )
}
if (waves.length === 0) throw new Error('args.waves must be a non-empty array')

const buildPrompt = (track) =>
  [
    `You are ${track.name}, one track of a bug-fix wave. You are non-interactive.`,
    `Your branch: ${track.branch}`,
    `Source branch: ${sourceBranch}`,
    '',
    rules,
    '',
    'YOUR FINDINGS AND FILES',
    '',
    track.prompt,
  ].join('\n')

const waveReports = []
const allHandovers = []
const allDropped = []
const allBranches = []

log(`bugfix-wave${context ? ` [${context}]` : ''}: ${waves.length} wave(s), source branch ${sourceBranch}. Tracks self-merge; the orchestrator must NOT be holding ${sourceBranch} checked out (SKILL section 3 detaches it first).`)

// Waves are a hard barrier, not a preference. A wave-N+1 track either depends on a
// wave-N fix or was pushed later precisely because it would have collided on a file with
// a wave-N track — starting it early reintroduces the conflict the partition removed.
// `parallel()` resolves only when every thunk has settled, so the loop boundary IS the
// gate. Never flatten these into one parallel() call.
for (let i = 0; i < waves.length; i++) {
  const waveEntry = waves[i] || {}
  const waveNumber = typeof waveEntry.wave === 'number' ? waveEntry.wave : i + 1
  const title = phaseTitleFor(waveNumber)
  const tracks = Array.isArray(waveEntry.tracks) ? waveEntry.tracks : []

  phase(title)

  if (tracks.length === 0) {
    log(`Wave ${waveNumber}: no tracks — skipped.`)
    waveReports.push({ wave: waveNumber, phase: title, dispatched: 0, tracks: [], dropped: [] })
    continue
  }

  const malformed = tracks.filter((t) => !t || !t.name || !t.branch || !t.prompt)
  if (malformed.length > 0) {
    throw new Error(
      `Wave ${waveNumber}: ${malformed.length} track(s) missing a required name, branch, or prompt — the orchestrator writes them before this call`,
    )
  }

  log(`Wave ${waveNumber}: dispatching ${tracks.length} track(s) — ${tracks.map((t) => t.name).join(', ')}`)
  for (const track of tracks) allBranches.push({ wave: waveNumber, track: track.name, branch: track.branch })

  const buildOpts = (track) => {
    const fallback = track.agentType ? {} : { model: 'sonnet', effort: 'medium' }
    return {
      ...fallback,
      ...(track.model ? { model: track.model } : {}),
      ...(track.effort ? { effort: track.effort } : {}),
      ...(track.agentType ? { agentType: track.agentType } : {}),
      label: track.name,
      phase: title,
      isolation: 'worktree',
      schema: CLOSE_HANDOVER_SCHEMA,
    }
  }

  // isolation: 'worktree' because every track commits to its own branch concurrently.
  // Costs ~200-500ms + disk per track; it is the whole point here, not an optimization.
  const raw = await parallel(
    tracks.map((track) => () => startAgent(buildPrompt(track), buildOpts(track)))
  )

  const kept = raw
    .map((handover, j) =>
      handover ? { track: tracks[j].name, branch: tracks[j].branch, wave: waveNumber, handover } : null
    )
    .filter(Boolean)

  const dropped = raw
    .map((handover, j) =>
      handover ? null : { track: tracks[j].name, branch: tracks[j].branch, wave: waveNumber, error: whyNotRun(tracks[j].name) }
    )
    .filter(Boolean)

  // A dropped track is NOT a clean track. Silence here would read as full coverage.
  for (const d of dropped) {
    log(
      `Wave ${waveNumber}: track ${d.track} returned no handover: ${d.error}. Branch ${d.branch} and its worktree may still exist with real commits, merged or not — inspect and reconcile in SKILL section 5, and treat its bugs as UNFIXED.`
    )
  }

  // Unmerged tracks are expected under a self-merge design: the ref races, and a track that
  // loses every retry correctly gives up rather than forcing. Surfacing them per wave
  // matters more than at the end, because wave N+1 cuts from a source branch that is now
  // missing this track's fixes — a wave-N+1 track deferred for a file conflict with THIS
  // track will not see its edit.
  const unmergedThisWave = kept.filter((k) => k.handover.merged !== true)
  for (const u of unmergedThisWave) {
    log(
      `Wave ${waveNumber}: track ${u.track} did NOT merge (${u.handover.merge_note || 'no reason given'}). Branch ${u.branch} holds real commits that are NOT on ${sourceBranch}. Later waves will not see them.`
    )
  }
  if (unmergedThisWave.length > 0 && i < waves.length - 1) {
    log(
      `Wave ${waveNumber}: ${unmergedThisWave.length} unmerged branch(es) before wave ${waveNumber + 1} dispatches. If a later track was deferred for a file conflict with one of these, its fix will be built on a stale version of that file — check this first in SKILL section 5.`
    )
  }

  for (const k of kept) allHandovers.push(k)
  for (const d of dropped) allDropped.push(d)

  waveReports.push({
    wave: waveNumber,
    phase: title,
    dispatched: tracks.length,
    tracks: kept,
    dropped,
    unmerged: unmergedThisWave.map((u) => ({ track: u.track, branch: u.branch, reason: u.handover.merge_note || '' })),
  })

  log(
    `Wave ${waveNumber}: ${kept.length}/${tracks.length} tracks returned a handover, ${kept.length - unmergedThisWave.length} merged into ${sourceBranch}.`
  )
}

const unmerged = allHandovers
  .filter((h) => h.handover.merged !== true)
  .map((h) => ({ wave: h.wave, track: h.track, branch: h.branch, reason: h.handover.merge_note || '' }))

const classCount = allHandovers.reduce(
  (n, k) => n + (Array.isArray(k.handover.classes_fixed) ? k.handover.classes_fixed.length : 0),
  0
)
const unresolvedCount = allHandovers.reduce(
  (n, k) => n + (Array.isArray(k.handover.unresolved) ? k.handover.unresolved.length : 0),
  0
)
log(
  `Done: ${allHandovers.length} track handover(s) across ${waveReports.length} wave(s), ${allDropped.length} dropped, ${unmerged.length} unmerged, ${classCount} class(es) fixed, ${unresolvedCount} unresolved. Reconciling, cleaning up and fixes.json (SKILL sections 5 and 6) are the orchestrator's next actions — and the orchestrator still holds a detached HEAD until it re-checks-out ${sourceBranch}.`
)

return {
  context,
  // Echoed so the worklist is self-describing and never has to be re-derived.
  sourceBranch,
  waves: waveReports,
  // Flat list of every handover that came back.
  handovers: allHandovers,
  // Tracks with no handover. Their bugs are unfixed until proven otherwise, and their
  // branches may hold merged OR unmerged commits — look, do not assume.
  dropped: allDropped,
  // Tracks that returned but did not land on the source branch. Expected, not exceptional:
  // the ref races. Merge these first.
  unmerged,
  // Every branch dispatched, in wave order — the reconciliation and cleanup worklist. Dropped and merged tracks are in here too, on purpose.
  branches: allBranches,
}
