/**
 * routing-engine — the scoring rules behind complexity-score.mjs: signal scales, glob matching,
 * bands, the effort ceiling and config validation. Pure functions, no I/O; throws `Error` on
 * invalid input. The plan parsing and the CLI live in complexity-score.mjs.
 *
 * It serves build tracks only. Every other agent runs at the model and effort in its own file
 * (dev-kit-core's references/model-routing.md).
 */

// ---------------------------------------------------------------------------
// Signal scales. Order is the score: index 0 is the floor.
// Mirrors references/complexity-signals.md exactly.
// ---------------------------------------------------------------------------
export const SCALES = {
  novelty:   ['none', 'low', 'high'],
  logic:     ['low', 'medium', 'high'],
  ambiguity: ['low', 'medium', 'high'],
  // `tests` is scored as RESIDUAL RISK, so the scale is not the doc's declaration order:
  // `existing` (already covered) is the safest, `none` (no test surface touched at all) the riskiest.
  tests:     { existing: 0, new: 1, none: 2 },
};

/** Every effort level Claude Code accepts, lowest first. */
export const EFFORT_LEVELS = ['low', 'medium', 'high', 'xhigh', 'max'];

/**
 * The highest effort scoring can return. Deliberately not a config key: a project config copy
 * (including one that still declares xhigh/max bands or floors) must not be able to lift it.
 */
export const SCORED_EFFORT_CEILING = 'high';

/**
 * Caps a scored effort at the ceiling, then applies the operator's explicitly named effort, which
 * wins outright in either direction. Appends to `reasons` whenever it changes the effort.
 */
export function resolveCeiling(scored, operatorEffort, reasons) {
  let effort = scored;
  if (rank(effort, EFFORT_LEVELS) > rank(SCORED_EFFORT_CEILING, EFFORT_LEVELS)) {
    reasons.push(`ceiling: scoring reached ${effort}, capped at ${SCORED_EFFORT_CEILING} — only the operator can name a higher effort`);
    effort = SCORED_EFFORT_CEILING;
  }
  if (operatorEffort) {
    reasons.push(`operator: named effort ${operatorEffort} (scored ${effort})`);
    effort = operatorEffort;
  }
  return effort;
}

// ---------------------------------------------------------------------------
// Tiny glob matcher — `**` crosses separators, `*` does not. Case-insensitive.
// ---------------------------------------------------------------------------
export function globToRe(glob) {
  let re = '';
  for (let i = 0; i < glob.length; i++) {
    const c = glob[i];
    if (c === '*') {
      if (glob[i + 1] === '*') { re += '.*'; i++; if (glob[i + 1] === '/') i++; }
      else re += '[^/]*';
    } else if (c === '?') re += '[^/]';
    else re += c.replace(/[.+^${}()|[\]\\]/g, '\\$&');
  }
  return new RegExp(`^${re}$`, 'i');
}

/** One file against a glob list. */
const matchAny = (file, globs) => globs.some((g) => globToRe(g).test(file));

/** Any file in a list against a glob list; tolerates a missing/undefined glob list. */
export const matchAnyFile = (files, globs) => Array.isArray(globs) && files.some((f) => matchAny(f, globs));

/** `bucket(n, t0, t1, t2)` -> 0..3. n<=t0 is the floor; above t2 is the ceiling. */
export const bucket = (n, t0, t1, t2) => (n <= t0 ? 0 : n <= t1 ? 1 : n <= t2 ? 2 : 3);

/** Band lookup; out-of-range scores clamp to the top band rather than returning undefined. */
export const bandFor = (score, bands, key) =>
  (bands.find((b) => score >= b.min && score <= b.max) ?? bands[bands.length - 1])[key];

/** Position in an ordered tier list. -1 for anything not in it (e.g. "inherit" among models). */
export const rank = (v, order) => order.indexOf(v);

export const scaleValues = (sig) => (Array.isArray(SCALES[sig]) ? SCALES[sig] : Object.keys(SCALES[sig]));

export const scaleScore = (sig, val) => {
  const s = SCALES[sig];
  if (!s) return null;
  const v = String(val).trim().toLowerCase();
  if (Array.isArray(s)) { const i = s.indexOf(v); return i < 0 ? null : i; }
  return v in s ? s[v] : null;
};

// ---------------------------------------------------------------------------
// Config validation
// ---------------------------------------------------------------------------
/**
 * Validates the scoring config and throws on the first problem, because a wrong config would produce
 * confident wrong scores. Unknown keys are ignored: project copies made by dk 2.1.0 and earlier may
 * still carry `agents`, `effortParamSupport` and `onInexpressibleEffort`, which nothing reads now.
 *
 * Returns the same object with `_models` / `_efforts` attached, in tier order.
 */
export function validateConfig(cfg) {
  const bad = (m) => { throw new Error(`config: ${m}`); };

  if (!cfg || typeof cfg !== 'object' || Array.isArray(cfg)) bad('config must be a JSON object');

  const models = Array.isArray(cfg.modelBands) ? cfg.modelBands.map((b) => b?.model) : [];
  const efforts = Array.isArray(cfg.effortBands) ? cfg.effortBands.map((b) => b?.effort) : [];
  if (!models.length) bad('modelBands is empty or missing');
  if (!efforts.length) bad('effortBands is empty or missing');
  if (models.some((m) => typeof m !== 'string' || !m)) bad('every modelBands entry needs a "model" name');
  if (efforts.some((e) => typeof e !== 'string' || !e)) bad('every effortBands entry needs an "effort" name');
  for (const e of efforts) {
    if (!EFFORT_LEVELS.includes(e)) bad(`effortBands names unknown effort "${e}" (levels: ${EFFORT_LEVELS.join('|')})`);
  }

  for (const f of cfg.capabilityFloors ?? []) {
    if (!models.includes(f.model)) bad(`capabilityFloors names model "${f.model}", absent from modelBands`);
    if (!SCALES[f.signal]) bad(`capabilityFloors names unknown signal "${f.signal}"`);
    if (!scaleValues(f.signal).includes(f.atLeast)) bad(`capabilityFloors "${f.signal}" atLeast "${f.atLeast}" is not a value of that scale`);
  }
  for (const f of cfg.effortFloors ?? []) {
    if (!EFFORT_LEVELS.includes(f.effort)) bad(`effortFloors names unknown effort "${f.effort}"`);
    if (!SCALES[f.signal]) bad(`effortFloors names unknown signal "${f.signal}"`);
    if (!scaleValues(f.signal).includes(f.atLeast)) bad(`effortFloors "${f.signal}" atLeast "${f.atLeast}" is not a value of that scale`);
  }
  if (cfg.criticalEffortFloor && !EFFORT_LEVELS.includes(cfg.criticalEffortFloor))
    bad(`criticalEffortFloor "${cfg.criticalEffortFloor}" is not an effort level`);
  if (!Number.isInteger(cfg.haikuFileBumpThreshold) || cfg.haikuFileBumpThreshold < 1)
    bad('haikuFileBumpThreshold must be a positive integer');

  cfg._models = models;
  cfg._efforts = EFFORT_LEVELS;
  return cfg;
}
