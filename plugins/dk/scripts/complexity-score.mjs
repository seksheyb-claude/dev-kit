#!/usr/bin/env node
/**
 * complexity-score — deterministic model/effort scoring for a plan set's Parallel Execution Map.
 *
 * WHY THIS EXISTS
 * ---------------
 * `agents/planner.md` writes each track's `Model` and `Effort` columns itself, deriving them from
 * that track's declared signals via the prose axes in `references/complexity-signals.md`. Without
 * this script the plan gate's only check on those columns is `gate-plan-review`'s manual fallback —
 * a second model re-reading the same prose the first model used, which cannot produce a different
 * answer than the one already written down. That is not a check; it is a re-render.
 *
 * This script closes that loop: it recomputes both columns arithmetically from the signals the plan
 * already carries and fails the gate when the declared value is lower than the computed one. The
 * failure mode it targets is under-declaration — trimming `novelty` or omitting created files to
 * land a track on a cheaper model.
 *
 * INPUT (all of it already in the plan — this script requires no new producer output)
 * ----------------------------------------------------------------------------------
 * From `## Parallel Execution Map`, in the lowest-numbered plan of the set:
 *
 *   | Wave | Track | Plan | Depends On | Files Owned | Model | Effort |
 *   | 1 | track-auth-model | 04-01 | none | `src/models/user.ts` | sonnet | medium |
 *
 *   **Track complexity**
 *   - `track-auth-model` — complexity: files: src/models/user.ts; novelty: low; logic: medium; ambiguity: low; tests: new
 *
 * The table supplies the dependency edges (`Depends On`, by plan id) and the declared columns; the
 * bullet supplies the enums and the authoritative file list. `Files Owned` is cross-checked against
 * the bullet's `files` and a divergence is reported — a track whose two file lists disagree is the
 * signature of a back-filled signal block.
 *
 * SCORING (both axes 0-12 on dev-kit's 3-value enums)
 * ---------------------------------------------------
 *   capability = novelty + logic + ambiguity + breadth + fanout      -> band -> model
 *   risk       = sensitivity + blast + reversibility + tests + ambiguity -> band -> effort
 *
 * EFFORT CEILING
 * --------------
 * Scoring never computes above `high`. A declared `xhigh`/`max` fails the gate unless the track's
 * signal bullet carries `operator-effort: <level>`, which the planner writes only when the operator
 * named that level. The Effort column alone is model-written and is not an operator request.
 *
 * The scales, glob matcher, bucketing, band lookup and rank machinery live in `routing-engine.mjs`
 * and are imported below. This file is the plan-map front-end onto them: parsing the table and
 * signal bullets, the dependency graph and blast radius, calibration, CLI flags and rendering.
 *
 * then, in order: capability floors (raw enums only) -> effort floors -> critical-path effort floor
 * -> ceiling / operator-effort -> haiku context guard. There is deliberately NO effort-driven model
 * floor: the two axes are independent, so a mechanical but risky track can be haiku/high.
 *
 * USAGE
 *   node complexity-score.mjs <plan.md>                 human-readable table
 *   node complexity-score.mjs <plan.md> --json          machine output
 *   node complexity-score.mjs <plan.md> --gate [--json] exit non-zero on under-declaration
 *   node complexity-score.mjs <plan.md>... --gate       the phase's whole plan set (what the gate runs)
 *
 * PLAN-SET CHECKS
 * ---------------
 * Each map is also checked as a schedule: tracks in one wave share no file, a track runs in a later
 * wave than what it depends on, and the frontmatter of the plans given agrees with the map on wave
 * and files. With several plans, each must be in a map and each plan in a map must be given. A gap
 * plan (`gap_closure: true`) may have no map, and maps in one phase are independent schedules.
 *
 * EXIT CODES  (agents/gate-plan-review.md section 1 acts on these)
 *   0  every track's declared tier is at or above the computed tier
 *   1  (--gate only) at least one track under-declares, is missing signals, or fails a plan-set check
 *   2  usage error, unreadable plan, no map found, or invalid config/calibration
 *
 * Over-declaration (declared ABOVE computed) is reported as a warning and does NOT fail the gate.
 * It costs tokens, not correctness, and failing on it would punish conservative planning. This is a
 * deliberate divergence from ADD-SDD's scorer, which demands exact equality in both directions.
 */

import { readFileSync, existsSync } from 'node:fs';
import { createHash } from 'node:crypto';
import { basename, dirname, resolve, join } from 'node:path';
import {
  matchAnyFile, bucket, bandFor, rank, scaleValues, scaleScore, validateConfig,
  EFFORT_LEVELS, SCORED_EFFORT_CEILING, resolveCeiling,
} from './routing-engine.mjs';

const SELF_DIR = dirname(new URL(import.meta.url).pathname);

const die = (msg) => { process.stderr.write(`complexity-score: ${msg}\n`); process.exit(2); };

// ---------------------------------------------------------------------------
// Config
// ---------------------------------------------------------------------------
function loadConfig() {
  // Project copy wins; the plugin's own copy is the fallback so the scorer runs before bootstrap
  // has been re-run. Both are validated identically.
  const candidates = [
    join(process.cwd(), '.claude/bin/complexity.config.json'),
    join(SELF_DIR, 'complexity.config.json'),
  ];
  const path = candidates.find((p) => existsSync(p));
  if (!path) die('no complexity.config.json found in .claude/bin/ or beside the scorer');

  let cfg;
  try { cfg = JSON.parse(readFileSync(path, 'utf8')); }
  catch (e) { die(`${path} is not valid JSON: ${e.message}`); }

  // Validate loudly: a silently-wrong config would let the gate report a confident PASS derived
  // from nonsense.
  try { validateConfig(cfg); }
  catch (e) { die(e.message); }

  cfg._path = path;
  return cfg;
}

// ---------------------------------------------------------------------------
// Calibration (optional). Present so the read side of gate-plan-review's documented contract works
// the moment a calibration producer lands; absent today, which is why the hash is null by default.
// ---------------------------------------------------------------------------
function loadCalibration() {
  const p = join(process.cwd(), 'complexity-calibration.json');
  if (!existsSync(p)) return { hash: null, adjustments: [] };
  let raw;
  try { raw = readFileSync(p, 'utf8'); JSON.parse(raw); }
  catch (e) { die(`complexity-calibration.json is invalid: ${e.message}`); }
  const parsed = JSON.parse(raw);
  return {
    hash: createHash('sha256').update(raw).digest('hex').slice(0, 12),
    adjustments: Array.isArray(parsed.pathAdjustments) ? parsed.pathAdjustments : [],
  };
}

// ---------------------------------------------------------------------------
// Parsing
// ---------------------------------------------------------------------------
const splitFiles = (s) =>
  String(s).split(',').map((f) => f.replace(/`/g, '').trim()).filter((f) => f && f !== 'none');

/** Rows of the `| Wave | Track | Plan | Depends On | Files Owned | Model | Effort |` table. */
function parseMapTable(raw) {
  const rows = [];
  for (const line of raw.split('\n')) {
    if (!line.trim().startsWith('|')) continue;
    const cells = line.split('|').slice(1, -1).map((c) => c.trim());
    if (cells.length < 7) continue;
    const [wave, track, plan, dependsOn, files, model, effort] = cells;
    if (!/^track[-_]/i.test(track)) continue;           // skips the header and separator rows
    rows.push({
      wave: Number(wave) || null,
      track,
      plan: plan.replace(/`/g, '').trim(),
      dependsOn: splitFiles(dependsOn),
      filesOwned: splitFiles(files),
      declaredModel: model.toLowerCase(),
      declaredEffort: effort.toLowerCase(),
    });
  }
  return rows;
}

/** `- \`track-x\` — complexity: files: a, b; novelty: low; logic: medium; ambiguity: low; tests: new` */
function parseSignalBullets(raw) {
  const out = {};
  const re = /^[-*]\s*`?(track[-_][\w-]+)`?\s*[—–-]\s*complexity:\s*(.+)$/gim;
  let m;
  while ((m = re.exec(raw)) !== null) {
    const [, track, body] = m;
    const sig = {};
    for (const part of body.split(';')) {
      const idx = part.indexOf(':');
      if (idx < 0) continue;
      const key = part.slice(0, idx).trim().toLowerCase();
      const val = part.slice(idx + 1).trim();
      sig[key] = key === 'files' ? splitFiles(val) : val.toLowerCase();
    }
    out[track] = sig;
  }
  return out;
}

// ---------------------------------------------------------------------------
// Scoring — the arithmetic lives in routing-engine.mjs; this turns a parsed track row plus its signal
// bullet into the capability and risk sums, then applies calibration, floors and the ceiling.
// ---------------------------------------------------------------------------
function scoreTrack(row, sig, graph, cfg, calibration) {
  const errors = [];
  if (!sig) return { errors: ['missing complexity signals — no `- `track` — complexity: …` bullet found'] };

  const files = sig.files?.length ? sig.files : row.filesOwned;
  if (!files.length) errors.push('signal block declares no files');

  // A bullet whose file list disagrees with the row's Files Owned is the signature of a
  // back-filled signal block, and it makes both the disjointness check and this score unreliable.
  const owned = new Set(row.filesOwned);
  const missing = files.filter((f) => !owned.has(f));
  const extra = row.filesOwned.filter((f) => !new Set(files).has(f));
  if (row.filesOwned.length && (missing.length || extra.length))
    errors.push(`file list disagrees with Files Owned (bullet-only: ${missing.join(', ') || 'none'}; row-only: ${extra.join(', ') || 'none'})`);

  const raw = {};
  for (const s of ['novelty', 'logic', 'ambiguity', 'tests']) {
    const v = scaleScore(s, sig[s] ?? '');
    if (v === null) { errors.push(`signal "${s}" is missing or not one of ${scaleValues(s).join('|')}`); raw[s] = 0; }
    else raw[s] = v;
  }
  if (errors.length && !sig.novelty) return { errors };

  const sp = cfg.sensitivePaths ?? {};
  const rv = cfg.reversibility ?? {};
  const sensitivity = matchAnyFile(files, sp.critical) ? 3 : matchAnyFile(files, sp.sensitive) ? 2 : matchAnyFile(files, sp.adjacent) ? 1 : 0;
  const reversibility = matchAnyFile(files, rv.destructive) ? 2 : matchAnyFile(files, rv.schema) ? 1 : 0;
  const breadth = bucket(files.length, 1, 3, 6);
  const fanout = bucket(row.dependsOn.length, 0, 2, 4);
  const blast = bucket(graph.dependents.get(row.plan)?.size ?? 0, 0, 2, 4);

  let capability = raw.novelty + raw.logic + raw.ambiguity + breadth + fanout;
  let risk = sensitivity + blast + reversibility + raw.tests + raw.ambiguity;

  // Calibration deltas, clamped +/-2 per entry, largest signed delta per axis wins (no stacking).
  const applied = [];
  let dCap = 0, dRisk = 0;
  for (const adj of calibration.adjustments) {
    if (!adj.glob || !matchAnyFile(files, [adj.glob])) continue;
    const c = Math.max(-2, Math.min(2, Number(adj.capability) || 0));
    const r = Math.max(-2, Math.min(2, Number(adj.risk) || 0));
    if (Math.abs(c) > Math.abs(dCap)) dCap = c;
    if (Math.abs(r) > Math.abs(dRisk)) dRisk = r;
    if (c || r) applied.push({ glob: adj.glob, capability: c, risk: r, reason: adj.reason ?? null });
  }
  const clamp = (n) => Math.max(0, Math.min(12, n));
  capability = clamp(capability + dCap);
  risk = clamp(risk + dRisk);

  // 1. bands
  let model = bandFor(capability, cfg.modelBands, 'model');
  let effort = bandFor(risk, cfg.effortBands, 'effort');
  const reasons = [];

  // 2. capability floors — RAW enums only, so a negative calibration delta cannot suppress one.
  for (const f of cfg.capabilityFloors ?? []) {
    const declared = scaleScore(f.signal, sig[f.signal] ?? '');
    const threshold = scaleScore(f.signal, f.atLeast);
    if (declared !== null && declared >= threshold && rank(f.model, cfg._models) > rank(model, cfg._models)) {
      model = f.model;
      reasons.push(`capability floor: ${f.signal} >= ${f.atLeast} forces ${f.model}`);
    }
  }

  // 3a. effort floors — also raw enums, same reasoning as the capability floors.
  for (const f of cfg.effortFloors ?? []) {
    const declared = scaleScore(f.signal, sig[f.signal] ?? '');
    const threshold = scaleScore(f.signal, f.atLeast);
    if (declared !== null && declared >= threshold && rank(f.effort, cfg._efforts) > rank(effort, cfg._efforts)) {
      effort = f.effort;
      reasons.push(`effort floor: ${f.signal} >= ${f.atLeast} forces ${f.effort}`);
    }
  }

  // 3b. critical-path effort floor
  if (cfg.criticalEffortFloor && sensitivity === 3 && rank(cfg.criticalEffortFloor, cfg._efforts) > rank(effort, cfg._efforts)) {
    effort = cfg.criticalEffortFloor;
    reasons.push(`critical-path floor: touches a critical path, forces ${cfg.criticalEffortFloor} effort`);
  }

  // 3c. ceiling, and the operator's named effort
  const operatorEffort = sig['operator-effort'] || null;
  if (operatorEffort && !EFFORT_LEVELS.includes(operatorEffort))
    errors.push(`operator-effort must be one of ${EFFORT_LEVELS.join('|')}, got "${operatorEffort}"`);
  const namedEffort = EFFORT_LEVELS.includes(operatorEffort) ? operatorEffort : null;
  effort = resolveCeiling(effort, namedEffort, reasons);

  const aboveCeiling = (e) => rank(e, EFFORT_LEVELS) > rank(SCORED_EFFORT_CEILING, EFFORT_LEVELS);
  if (aboveCeiling(row.declaredEffort) && row.declaredEffort !== namedEffort)
    errors.push(`declared effort "${row.declaredEffort}" is above the ${SCORED_EFFORT_CEILING} ceiling and the signal block does not name it in operator-effort — declare ${SCORED_EFFORT_CEILING} or lower unless the operator named this level`);

  // 4. haiku context guard
  if (model === cfg._models[0] && files.length > cfg.haikuFileBumpThreshold) {
    model = cfg._models[1] ?? model;
    reasons.push(`context guard: ${files.length} files exceeds ${cfg.haikuFileBumpThreshold}, bumps to ${model}`);
  }

  return {
    errors,
    factors: { novelty: raw.novelty, logic: raw.logic, ambiguity: raw.ambiguity, tests: raw.tests, breadth, fanout, blast, sensitivity, reversibility },
    capability, risk, model, effort, reasons,
    operatorEffort: namedEffort,
    appliedAdjustments: applied,
    fileCount: files.length,
  };
}

// ---------------------------------------------------------------------------
// Plan-set checks
// ---------------------------------------------------------------------------
/** "04-01" and "4-1" are one plan. */
const planKey = (id) => String(id).split('-').map((p) => p.split('.').map((n) => String(Number(n))).join('.')).join('-');
const cleanFile = (f) => f.replace(/[`"']/g, '').replace(/\s+\(.*\)$/, '').replace(/^\.\//, '').trim();

/** The scheduling fields of a plan's frontmatter; a field that is absent stays undefined. */
function parseFrontmatter(raw) {
  const block = /^---\n([\s\S]*?)\n---/.exec(raw)?.[1];
  if (!block) return {};
  const field = (name) => {
    const m = new RegExp(`^${name}:[ \\t]*(.*)((?:\\n[ \\t]*(?:-[ \\t].*|#.*)?)*)`, 'm').exec(block);
    if (!m) return undefined;
    const inline = m[1].replace(/(^|\s)#.*$/, '').trim();
    if (inline && inline !== '[]') return inline.replace(/^\[|\]$/g, '').split(',').map(cleanFile).filter(Boolean);
    return m[2].split('\n').filter((l) => /^\s*-\s/.test(l)).map((l) => cleanFile(l.replace(/^\s*-\s+/, '').replace(/\s#.*$/, ''))).filter(Boolean);
  };
  return { wave: Number(field('wave')?.[0]) || undefined, files: field('files_modified'), dependsOn: field('depends_on'), gap: field('gap_closure')?.[0] === 'true' };
}

function checkPlanSet(plans, maps) {
  const problems = [];
  const warnings = [];
  const wholeSet = plans.length > 1;
  const byKey = new Map(plans.filter((p) => p.key).map((p) => [p.key, p]));
  const mapped = new Set(maps.flatMap((m) => m.rows.map((r) => planKey(r.plan))));

  if (wholeSet) for (const p of plans)
    if (p.key && !mapped.has(p.key) && !p.front.gap) problems.push(`plan ${p.id} is in no Parallel Execution Map`);

  for (const { rows } of maps) {
    const waves = new Map();
    for (const r of rows) waves.set(planKey(r.plan), Math.max(waves.get(planKey(r.plan)) ?? 0, r.wave ?? 0));

    for (const key of waves.keys()) {
      const mine = rows.filter((r) => planKey(r.plan) === key);
      const plan = byKey.get(key);
      if (!plan) {
        const text = `the map lists plan ${mine[0].plan}, which was not given`;
        if (byKey.size) (wholeSet ? problems : warnings).push(text);
        continue;
      }
      if (plan.front.wave !== undefined && !mine.some((r) => r.wave === plan.front.wave))
        problems.push(`plan ${plan.id}: frontmatter says wave ${plan.front.wave}, the map says ${mine[0].wave}`);
      if (plan.front.files) {
        const owned = new Set(mine.flatMap((r) => r.filesOwned.map(cleanFile)));
        const declared = new Set(plan.front.files);
        const diff = [...declared].filter((f) => !owned.has(f)).concat([...owned].filter((f) => !declared.has(f)));
        if (diff.length) problems.push(`plan ${plan.id}: files_modified and Files Owned disagree on ${diff.join(', ')}`);
      }
    }

    rows.forEach((a, i) => rows.slice(i + 1).forEach((b) => {
      if (a.wave !== b.wave) return;
      const shared = a.filesOwned.map(cleanFile).filter((f) => b.filesOwned.map(cleanFile).includes(f));
      if (shared.length) problems.push(`${a.track} (${a.plan}) and ${b.track} (${b.plan}) share ${shared.join(', ')} in wave ${a.wave}`);
    }));

    for (const r of rows) {
      const phase = planKey(r.plan).split('-')[0];
      const own = [...r.dependsOn, ...(byKey.get(planKey(r.plan))?.front.dependsOn ?? [])];
      for (const key of new Set(own.map((d) => (/^\d+$/.test(d) ? planKey(`${phase}-${d}`) : planKey(d))))) {
        if (key === planKey(r.plan)) {
          // One plan can span waves (a large mechanical change): its later rows wait for its earlier ones.
          if (!rows.some((o) => planKey(o.plan) === key && o.wave < r.wave)) problems.push(`${r.track} (${r.plan}) depends on its own plan, which has nothing in an earlier wave`);
        } else if (waves.has(key)) {
          if (!(r.wave > waves.get(key))) problems.push(`${r.track} (${r.plan}) is in wave ${r.wave} but depends on ${key}, which is in wave ${waves.get(key)}`);
        } else if (wholeSet && key.split('-')[0] === phase && !byKey.has(key)) {
          problems.push(`${r.track} (${r.plan}) depends on ${key}, which does not exist`);
        }
      }
    }
  }
  return { problems: [...new Set(problems)].map((p) => `plan set: ${p}`), warnings: warnings.map((w) => `plan set: ${w}`) };
}

// ---------------------------------------------------------------------------
// Main
// ---------------------------------------------------------------------------
const args = process.argv.slice(2);
const planPaths = args.filter((a) => !a.startsWith('--'));
const planPath = planPaths[0];
const asJson = args.includes('--json');
const gateMode = args.includes('--gate');

if (!planPath) die('usage: complexity-score.mjs <plan.md>... [--gate] [--json]');
for (const p of planPaths) if (!existsSync(p)) die(`plan not found: ${resolve(p)}`);

const plans = planPaths.map((path) => {
  const raw = readFileSync(path, 'utf8').replace(/\r\n/g, '\n');
  const id = /^(\d+(?:\.\d+)*-\d+)-PLAN\.md$/.exec(basename(path))?.[1] ?? null;
  return { path, raw, id, key: id && planKey(id), front: parseFrontmatter(raw), hasMap: /^##\s+Parallel Execution Map\s*$/m.test(raw) };
});
if (!plans.some((p) => p.hasMap))
  die(`no "## Parallel Execution Map" in ${planPaths.join(', ')} — score the lowest-numbered plan of the set, the one the map lives in`);

const cfg = loadConfig();
const calibration = loadCalibration();
const maps = plans.filter((p) => p.hasMap).map((p) => {
  const rows = parseMapTable(p.raw);
  if (!rows.length) die(`the Parallel Execution Map in ${p.path} has no track rows (expected a leading \`track-\` cell)`);
  // Reverse dependency edges, for blast radius.
  const dependents = new Map(rows.map((r) => [r.plan, new Set()]));
  for (const r of rows) for (const dep of r.dependsOn) if (dependents.has(dep)) dependents.get(dep).add(r.plan);
  return { rows, bullets: parseSignalBullets(p.raw), dependents };
});
const planSet = checkPlanSet(plans, maps);

const tracks = maps.flatMap(({ rows, bullets, dependents }) => rows.map((row) => {
  const scored = scoreTrack(row, bullets[row.track], { dependents }, cfg, calibration);
  // `inherit` means "run on the orchestrator's model" and is a legitimate planner choice, so the
  // model comparison is skipped for it. Effort is still checked.
  const modelOk = row.declaredModel === 'inherit' || row.declaredModel === scored.model;
  const effortOk = row.declaredEffort === scored.effort;
  const under =
    (row.declaredModel !== 'inherit' && scored.model && rank(row.declaredModel, cfg._models) < rank(scored.model, cfg._models)) ||
    (scored.effort && rank(row.declaredEffort, cfg._efforts) < rank(scored.effort, cfg._efforts));
  return {
    track: row.track, wave: row.wave, plan: row.plan,
    declared: { model: row.declaredModel, effort: row.declaredEffort },
    computed: { model: scored.model ?? null, effort: scored.effort ?? null },
    match: { model: modelOk, effort: effortOk },
    direction: (scored.errors?.length) ? 'error' : under ? 'under' : (modelOk && effortOk) ? 'match' : 'over',
    ...scored,
  };
}));

const failing = tracks.filter((t) => t.direction === 'under' || t.direction === 'error');
const warning = tracks.filter((t) => t.direction === 'over');
// An effort above the ceiling passes on the bullet's say-so, so it is always surfaced.
const named = tracks.filter((t) => t.direction !== 'error' && rank(t.operatorEffort, EFFORT_LEVELS) > rank(SCORED_EFFORT_CEILING, EFFORT_LEVELS));
const ok = failing.length === 0 && planSet.problems.length === 0;

if (asJson) {
  process.stdout.write(JSON.stringify({
    plan: planPath,
    plans: planPaths,
    config: cfg._path,
    calibrationHash: calibration.hash,
    complexity_ok: ok,
    tracks,
    blockers: [
      ...failing.map((t) =>
        t.errors?.length
          ? `track ${t.track}: ${t.errors.join('; ')}`
          : `track ${t.track}: declared ${t.declared.model}/${t.declared.effort} but computed ${t.computed.model}/${t.computed.effort}`),
      ...planSet.problems,
    ],
    warnings: [
      ...warning.map((t) => `track ${t.track}: declared ${t.declared.model}/${t.declared.effort} above computed ${t.computed.model}/${t.computed.effort} — safe, but costs tokens`),
      ...named.map((t) => `track ${t.track}: effort ${t.operatorEffort} rests on operator-effort in its signal block — confirm the operator named it`),
      ...planSet.warnings,
    ],
  }, null, 2) + '\n');
} else {
  const pad = (s, n) => String(s ?? '').padEnd(n);
  process.stdout.write(`\ncomplexity-score  ${planPaths.join(' ')}\n`);
  process.stdout.write(`config: ${cfg._path}   calibration: ${calibration.hash ?? 'none'}\n\n`);
  process.stdout.write(`${pad('TRACK', 24)}${pad('CAP', 5)}${pad('RISK', 6)}${pad('COMPUTED', 16)}${pad('DECLARED', 16)}\n`);
  process.stdout.write(`${'-'.repeat(67)}\n`);
  for (const t of tracks) {
    const flag = { match: 'ok', over: 'warn', under: 'UNDER', error: 'ERROR' }[t.direction];
    process.stdout.write(`${pad(t.track, 24)}${pad(t.capability, 5)}${pad(t.risk, 6)}${pad(`${t.computed.model ?? '-'}/${t.computed.effort ?? '-'}`, 16)}${pad(`${t.declared.model}/${t.declared.effort}`, 16)}${flag}\n`);
    for (const r of t.reasons ?? []) process.stdout.write(`${' '.repeat(24)}└─ ${r}\n`);
    for (const e of t.errors ?? []) process.stdout.write(`${' '.repeat(24)}!! ${e}\n`);
  }
  process.stdout.write('\n');
  for (const t of named) process.stdout.write(`${t.track}: effort ${t.operatorEffort} rests on operator-effort — confirm the operator named it.\n`);
  for (const p of planSet.problems) process.stdout.write(`!! ${p}\n`);
  for (const w of planSet.warnings) process.stdout.write(`warn: ${w}\n`);
  if (failing.length) process.stdout.write(`${failing.length} track(s) under-declared, above the effort ceiling, or missing signals — the plan cannot pass the gate.\n`);
  else if (planSet.problems.length) process.stdout.write('The plan set cannot run as scheduled — the plan cannot pass the gate.\n');
  else if (warning.length) process.stdout.write(`${warning.length} track(s) over-declared. Safe; costs tokens. Gate passes.\n`);
  else process.stdout.write('All tracks match their computed tier.\n');
}

process.exit(gateMode && !ok ? 1 : 0);
