#!/usr/bin/env node
/**
 * dk-measure — one line of facts per phase, so the code graph and the pipeline can be judged.
 *
 *   dk-measure.mjs phase <M> <NN>   add or replace the phase's line in docs/state/baselines/phase-metrics.jsonl
 *   dk-measure.mjs report <M>       print the milestone's phases, by risk and by graph on or off
 *   dk-measure.mjs graph <M> <NN>   print `on` or `off` for the phase (NN may be `-` for "no phase")
 *
 * Options: --root <dir>  project root (default: nearest parent of the cwd with .dk-state or .git)
 *
 * Exit codes: 0 done · 2 usage error, no such phase, or the file cannot be written
 *
 * What each field means, how a phase is bounded and what counts as opening a file:
 * hooks/CONTRACTS.md, "Phase measurements". Transcripts are read; only numbers are stored.
 */

import { readFileSync, writeFileSync, renameSync, readdirSync, existsSync, mkdirSync, realpathSync } from 'node:fs';
import { join, resolve, dirname, isAbsolute } from 'node:path';
import { spawnSync } from 'node:child_process';
import { homedir } from 'node:os';

const METRICS = 'docs/state/baselines/phase-metrics.jsonl';
const IDLE_MS = 10 * 60 * 1000;
const COMMIT_SLACK_MS = 5 * 60 * 1000;
const MIN_GROUP = 3;

const fail = (msg) => { process.stderr.write(`dk-measure: ${msg}\n`); process.exit(2); };
const read = (p) => { try { return readFileSync(p, 'utf8'); } catch { return null; } };
const dirs = (p) => { try { return readdirSync(p, { withFileTypes: true }); } catch { return []; } };
const real = (p) => { try { return realpathSync(p); } catch { return p; } };

// ---------------------------------------------------------------- arguments

const args = process.argv.slice(2);
let rootArg = null;
const rest = [];
for (let i = 0; i < args.length; i++) {
  if (args[i] === '--root') {
    rootArg = args[++i];
    if (!rootArg) fail('--root needs a directory');
  } else if (args[i].startsWith('--')) fail(`unknown option ${args[i]}`);
  else rest.push(args[i]);
}
const [command, milestone, phaseArg, ...extra] = rest;
const USAGE = 'usage: dk-measure.mjs phase <M> <NN> | report <M> | graph <M> <NN>';
if (!['phase', 'report', 'graph'].includes(command) || !milestone || extra.length) fail(USAGE);
if (command === 'report' ? phaseArg !== undefined : phaseArg === undefined) fail(USAGE);
if (milestone !== '-' && !/^[\w.][\w.-]*$/.test(milestone)) fail(`not a milestone id: ${milestone}`);

function findRoot() {
  if (rootArg) return resolve(rootArg);
  for (let d = process.cwd(); ; d = dirname(d)) {
    if (existsSync(join(d, '.dk-state')) || existsSync(join(d, '.git'))) return d;
    if (dirname(d) === d) return process.cwd();
  }
}
const ROOT = real(findRoot());
if (!existsSync(ROOT)) fail(`no such directory: ${ROOT}`);
const MDIR = join(ROOT, 'docs/milestones', milestone);

// ---------------------------------------------------------------- phase numbers

/** "03", "3" and "Phase 3" are one phase; "2.1" sorts between 2 and 3. */
const norm = (n) => String(n).split('.').map((p) => String(Number(p))).join('.');
const isPhase = (n) => /^\d+(\.\d+)*$/.test(n);
const byPhase = (a, b) => {
  const x = a.split('.').map(Number), y = b.split('.').map(Number);
  for (let i = 0; i < Math.max(x.length, y.length); i++) {
    const d = (x[i] ?? -1) - (y[i] ?? -1);
    if (d) return d;
  }
  return 0;
};

/** Phase detail headings of ROADMAP.md, each with the text of its section. */
function roadmapPhases() {
  const out = new Map();
  let current = null;
  for (const line of (read(join(MDIR, 'ROADMAP.md')) ?? '').split('\n')) {
    const head = /^#{2,4}\s+Phase\s+(\d+(?:\.\d+)*)\b/i.exec(line);
    if (head) { current = norm(head[1]); out.set(current, ''); }
    else if (/^#{1,4}\s/.test(line)) current = null;
    else if (current) out.set(current, out.get(current) + line + '\n');
  }
  return out;
}

function phaseDirs() {
  const out = new Map();
  for (const e of dirs(join(MDIR, 'phases'))) {
    const m = e.isDirectory() && /^(\d+(?:\.\d+)*)-/.exec(e.name);
    if (m) out.set(norm(m[1]), { nn: m[1], path: join(MDIR, 'phases', e.name) });
  }
  return out;
}

// ---------------------------------------------------------------- graph setting

const graphOff = () => /^\s*graphify:\s*off\s*$/im.test(read(join(ROOT, '.dk-state')) ?? '');

/** The phase's risk level from ROADMAP.md, or null when it has none. */
const riskOf = (phase) =>
  /^\s*\*\*Risk:\*\*\s*(small|normal|high)\b/im.exec(roadmapPhases().get(phase) ?? '')?.[1]?.toLowerCase() ?? null;

function graphSetting(phase) {
  if (graphOff()) return 'off';
  const line = /^\s*graph:\s*(on|off|compare)\s*$/im.exec(read(join(MDIR, 'OPTIONS.md')) ?? '');
  const value = line ? line[1].toLowerCase() : 'off';
  if (value !== 'compare') return value;
  if (!isPhase(phase)) return 'on';
  // A small phase skips the step that builds the graph, so it is always off and takes no turn.
  if (riskOf(norm(phase)) === 'small') return 'off';
  // Alternate by place among the others, not by number, so decimal phases take their turn.
  const all = [...new Set([...roadmapPhases().keys(), ...phaseDirs().keys(), norm(phase)])]
    .filter((p) => riskOf(p) !== 'small').sort(byPhase);
  return all.indexOf(norm(phase)) % 2 === 0 ? 'on' : 'off';
}

if (command === 'graph') {
  if (phaseArg !== '-' && !isPhase(phaseArg)) fail(`not a phase number: ${phaseArg}`);
  console.log(graphSetting(phaseArg));
  process.exit(0);
}

// ---------------------------------------------------------------- the metrics file

const FILE = join(ROOT, METRICS);
const parse = (l) => { try { const o = JSON.parse(l); return o && typeof o === 'object' ? o : null; } catch { return null; } };
const fileLines = () => (read(FILE) ?? '').split('\n').filter((l) => l.trim());
const samePhase = (o, m, p) => o && o.milestone === m && isPhase(String(o.phase)) && norm(o.phase) === p;

// ---------------------------------------------------------------- report

if (command === 'report') report();

function report() {
  const all = fileLines().map(parse).filter((o) => o && isPhase(String(o.phase)));
  const mine = all.filter((o) => o.milestone === milestone).sort((a, b) => byPhase(norm(a.phase), norm(b.phase)));
  if (!mine.length) { console.log(`No phases of ${milestone} have been measured.`); process.exit(0); }

  const num = (v) => (typeof v === 'number' ? v : null);
  const METRIC = [
    ['elapsed-min', (o) => num(o.elapsed_min)],
    ['active-min', (o) => num(o.active_min)],
    ['tokens-k', (o) => (o.tokens ? Math.round(Object.values(o.tokens).reduce((a, b) => a + b, 0) / 1000) : null)],
    ['agents', (o) => num(o.agents)],
    ['files', (o) => num(o.files_before_first_edit)],
    ['P0', (o) => num(o.p0)],
    ['P1', (o) => num(o.p1)],
    ['rounds', (o) => num(o.review_rounds)],
    ['gaps', (o) => num(o.gaps_first_verification)],
  ];
  const table = (rows) => {
    const width = rows[0].map((_, i) => Math.max(...rows.map((r) => String(r[i]).length)));
    for (const r of rows) console.log(r.map((c, i) => String(c).padEnd(width[i])).join('  ').trimEnd());
  };
  const median = (list, get) => {
    const v = list.map(get).filter((x) => x !== null).sort((a, b) => a - b);
    if (!v.length) return '-';
    const mid = v.length >> 1;
    const m = v.length % 2 ? v[mid] : (v[mid - 1] + v[mid]) / 2;
    const text = String(Math.round(m * 10) / 10);
    return v.length === list.length ? text : `${text} (${v.length})`;
  };
  const head = METRIC.map((m) => m[0]);
  const RISKS = ['small', 'normal', 'high'];

  console.log(`Phases of ${milestone}`);
  table([['phase', 'risk', 'graph', ...head], ...mine.map((o) => [o.phase, o.risk ?? '-', o.graph ?? '-', ...METRIC.map((m) => m[1](o) ?? '-')])]);

  console.log(`\nBy risk, ${milestone} (medians; a number in brackets is how many phases had the value)`);
  const riskRows = [['risk', 'phases', ...head]];
  for (const risk of [...RISKS, null]) {
    const group = mine.filter((o) => (RISKS.includes(o.risk) ? o.risk : null) === risk);
    if (group.length) riskRows.push([risk ?? 'unknown', group.length, ...METRIC.map((m) => median(group, m[1]))]);
  }
  table(riskRows);

  // Earlier milestones count here too; later ones do not.
  const order = [...new Set(all.map((o) => o.milestone))].sort((a, b) => a.localeCompare(b, undefined, { numeric: true }));
  const pool = all.filter((o) => order.indexOf(o.milestone) <= order.indexOf(milestone));
  console.log(`\nGraph on against off, same risk only, ${milestone} and earlier milestones`);
  let compared = 0;
  for (const risk of RISKS) {
    const on = pool.filter((o) => o.risk === risk && o.graph === 'on');
    const off = pool.filter((o) => o.risk === risk && o.graph === 'off');
    if (!on.length && !off.length) continue;
    const count = `${risk}: ${on.length} on, ${off.length} off`;
    if (on.length < MIN_GROUP || off.length < MIN_GROUP) { console.log(`${count}: too few to compare`); continue; }
    console.log(count);
    table([['graph', ...head], ['on', ...METRIC.map((m) => median(on, m[1]))], ['off', ...METRIC.map((m) => median(off, m[1]))]]);
    compared++;
  }
  const out = pool.filter((o) => !RISKS.includes(o.risk) || !['on', 'off'].includes(o.graph)).length;
  if (out) console.log(`Left out: ${out} phase(s) with no risk level or no graph setting.`);
  if (compared) console.log('The groups differ in more than the graph; a difference here does not show what caused it.');
  process.exit(0);
}

// ---------------------------------------------------------------- phase

if (!isPhase(phaseArg)) fail(`not a phase number: ${phaseArg}`);
const PHASE = norm(phaseArg);
const DIR = phaseDirs().get(PHASE);
if (!DIR) fail(`no folder for phase ${phaseArg} in docs/milestones/${milestone}/phases/`);

const notes = [];
const git = (...a) => {
  const r = spawnSync('git', ['-C', ROOT, ...a], { encoding: 'utf8', maxBuffer: 1 << 26, timeout: 30000 });
  return r.status === 0 ? r.stdout : '';
};

// ------------------------------------------------ roots and transcripts

const worktrees = git('worktree', 'list', '--porcelain').split('\n')
  .filter((l) => l.startsWith('worktree ')).map((l) => real(l.slice(9)));
// Longest first, so that a path in a nested worktree is not read as part of the main one.
const ROOTS = [...new Set([ROOT, ...worktrees])].sort((a, b) => b.length - a.length);
const within = (p) => ROOTS.find((r) => p === r || p.startsWith(r + '/'));

/** The path from its project root, or null when it is outside the project. */
function projectPath(p, cwd) {
  if (!p || /[*?$`{}]/.test(p) || p.startsWith('~')) return null;
  const abs = isAbsolute(p) ? resolve(p) : resolve(cwd || ROOT, p);
  const root = within(abs);
  if (!root || root === abs) return null;
  return abs.slice(root.length + 1).replace(/^\.claude\/worktrees\/[^/]+\//, '');
}

function jsonl(file) {
  return (read(file) ?? '').split('\n').map(parse).filter(Boolean);
}

function walk(dir, out = []) {
  for (const e of dirs(dir)) {
    if (e.isDirectory()) walk(join(dir, e.name), out);
    else if (/^agent-.*\.jsonl$/.test(e.name)) out.push(join(dir, e.name));
  }
  return out;
}

let cached;
/** One entry per session of this project: its own events and each subagent's, in time order. */
function sessions() {
  if (cached) return cached;
  const base = join(process.env.CLAUDE_CONFIG_DIR || join(homedir(), '.claude'), 'projects');
  const slugs = ROOTS.map((r) => r.replace(/[^A-Za-z0-9]/g, '-'));
  const found = [];
  const seen = new Set();
  for (const d of dirs(base)) {
    if (!d.isDirectory() || !slugs.some((s) => d.name === s || d.name.startsWith(s + '-') || (s.length > 200 && d.name.startsWith(s.slice(0, 200))))) continue;
    for (const f of dirs(join(base, d.name))) {
      if (!f.name.endsWith('.jsonl')) continue;
      const main = join(base, d.name, f.name);
      const events = [];
      const agents = [];
      const take = (entries, agent) => {
        for (const e of entries) {
          const at = Date.parse(e.timestamp);
          // A resumed or forked session repeats the history of the one it came from.
          if (!at || (e.uuid && seen.has(e.uuid))) continue;
          if (e.cwd && !within(e.cwd)) continue;
          if (e.uuid) seen.add(e.uuid);
          events.push({ at, e, agent });
        }
      };
      take(jsonl(main), null);
      for (const file of walk(join(main.slice(0, -'.jsonl'.length), 'subagents'))) {
        const meta = parse(read(file.replace(/\.jsonl$/, '.meta.json')) ?? '') ?? {};
        const agent = { spawnedBy: meta.toolUseId ?? null, first: null };
        const entries = jsonl(file);
        // Context copied into the file carries the parent's timestamps, so it starts at its first reply.
        const reply = entries.findIndex((e) => e.type === 'assistant');
        const before = events.length;
        take(reply < 0 ? entries : entries.slice(reply), agent);
        if (events.length > before) {
          agent.first = events[before];
          agents.push(agent);
        }
      }
      if (events.length) found.push({ events: events.sort((a, b) => a.at - b.at), agents });
    }
  }
  return (cached = found);
}

// ------------------------------------------------ which events belong to the phase

const blocks = (e) => (Array.isArray(e.message?.content) ? e.message.content : []);
const toolUses = (e) => (e.type === 'assistant' ? blocks(e).filter((b) => b.type === 'tool_use') : []);
const PHASE_PATH = /docs\/milestones\/([\w.-]+)\/phases\/(\d+(?:\.\d+)*)-/g;
const ours = (m, p) => (m === null || m === milestone) && norm(p) === PHASE;
/** 'ours' when any of the phase folders named is this one, 'other' when only others are. */
const claimPaths = (text) => {
  const hits = [...text.matchAll(PHASE_PATH)];
  if (!hits.length) return null;
  return hits.some((h) => ours(h[1], h[2])) ? 'ours' : 'other';
};

/** What a shell command creates or changes in the project. Text it reads, prints or pipes in does not count. */
function shellTargets(cmd, cwd) {
  const out = [];
  let dir = cwd;
  for (const stage of stages(cmd)) {
    const found = [];
    const words = stage.filter((t) => !t.redirect).map((t) => t.word);
    stage.forEach((t, i) => { if (t.redirect && !t.dup) found.push(stage[i + 1]?.word); });
    const [name, ...rest] = words;
    if (name === 'cd' && rest[0]) dir = resolve(dir || ROOT, rest[0]);
    if (['tee', 'mkdir', 'mv'].includes(name) || (name === 'sed' && rest.some((w) => w.startsWith('-i')))
      || (name === 'git' && ['add', 'commit', 'mv'].includes(rest[0]))) found.push(...rest);
    else if (name === 'cp') found.push(rest.at(-1));
    out.push(...found.map((w) => projectPath(w, dir)).filter(Boolean));
  }
  return out.join(' ');
}

function claimCommand(name, argText) {
  const group = /^\/?dk:([a-z-]+)/.exec(name ?? '')?.[1];
  if (!group || ['run', 'status'].includes(group)) return null;
  if (!['discover', 'spec', 'plan', 'build', 'review', 'verify', 'debug'].includes(group)) return 'other';
  const words = String(argText ?? '').trim().split(/\s+/);
  const n = words.findIndex(isPhase);
  if (n < 0) return null;
  const m = words.slice(0, n).find((w) => /^v\d/i.test(w));
  return ours(m ?? null, words[n]) ? 'ours' : 'other';
}

const promptText = (e) => {
  const c = e.message?.content;
  return typeof c === 'string' ? c : blocks(e).filter((b) => b.type === 'text').map((b) => b.text).join('\n');
};

/** True for a prompt a person or a command typed: where a turn starts. */
function isPrompt({ e, agent }) {
  if (agent || e.type !== 'user' || e.isSidechain || e.isMeta || e.toolUseResult !== undefined) return false;
  if (e.origin?.kind && e.origin.kind !== 'human') return false;
  if (blocks(e).some((b) => b.type === 'tool_result')) return false;
  return !/^<(task-notification|local-command-stdout)/.test(promptText(e));
}

/** 'ours', 'other' or null. Reading a phase's files claims nothing: later phases read earlier ones. */
function claim(ev) {
  if (isPrompt(ev)) {
    const text = promptText(ev.e);
    const name = /<command-name>([^<]*)<\/command-name>/.exec(text)?.[1];
    if (name) return claimCommand(name, /<command-args>([^<]*)<\/command-args>/.exec(text)?.[1]);
  }
  let result = null;
  for (const t of toolUses(ev.e)) {
    const i = t.input ?? {};
    let c = null;
    if (['Write', 'Edit', 'NotebookEdit'].includes(t.name)) {
      const path = String(i.file_path ?? i.notebook_path ?? '');
      c = claimPaths(projectPath(path, ev.e.cwd) ?? '');
      if (/(^|\/)\.dk-state$/.test(path)) {
        const text = String(i.content ?? i.new_string ?? '');
        const p = /^phase:\s*"?(\d+(?:\.\d+)*)/m.exec(text)?.[1];
        const m = /^milestone:\s*"?([\w.]+[\w.-]*)/m.exec(text)?.[1];
        if (p) c = ours(m ?? null, p) ? 'ours' : 'other';
      }
    } else if (t.name === 'Bash') {
      const cmd = String(i.command ?? '');
      const call = /dk-measure\.mjs\s+(?:phase|graph)\s+([\w.-]+)\s+(\d+(?:\.\d+)*)/.exec(cmd);
      if (call) c = ours(call[1], call[2]) ? 'ours' : 'other';
      else c = claimPaths(shellTargets(cmd, ev.e.cwd));
    } else if (['Agent', 'Task', 'Workflow'].includes(t.name)) {
      c = claimPaths(JSON.stringify(i));
    } else if (t.name === 'Skill') {
      c = claimCommand(i.skill ?? i.command, i.args) ?? claimPaths(JSON.stringify(i));
    }
    if (c === 'ours') return c;
    result = c ?? result;
  }
  return result;
}

/**
 * The stretches of a session that belong to the phase. One starts at the prompt that led to the
 * first claim and ends with the turn of the last claim; a claim for other work cuts it short.
 */
function owned(events) {
  const claims = events.map(claim);
  const prompts = events.map(isPrompt);
  const keep = new Set();
  let foreign = -1;
  for (let i = 0; i < events.length; i++) {
    if (claims[i] === 'other') { foreign = i; continue; }
    if (claims[i] !== 'ours') continue;
    let start = i;
    while (start > foreign + 1 && !prompts[start]) start--;
    let last = i;
    let j = i + 1;
    for (; j < events.length && claims[j] !== 'other'; j++) if (claims[j] === 'ours') last = j;
    let end = last + 1;
    while (end < j && !prompts[end]) end++;
    for (let k = start; k < end; k++) keep.add(k);
    i = end - 1;
  }
  return events.filter((_, k) => keep.has(k));
}

// ------------------------------------------------ files opened and first edit

const inPipeline = (p) => /^(docs\/|\.claude\/|\.dk-state$|wiki\/)/.test(p);

/** Quote-aware enough for the file arguments of a shell command: stages of words. */
function stages(cmd) {
  const src = cmd.replace(/<<-?\s*(["']?)(\w+)\1([^\n]*)\n[\s\S]*?\n\s*\2(?=\n|$)/g, '$3');
  const out = [[]];
  for (const m of src.matchAll(/"((?:\\.|[^"\\])*)"|'([^']*)'|(\d*>>?&?|&&|\|\||[;|&\n()<])|([^\s"';|&()<>]+)/g)) {
    if (m[3] === undefined) out.at(-1).push({ word: m[1] ?? m[2] ?? m[4] });
    else if (m[3].includes('>')) out.at(-1).push({ redirect: true, dup: m[3].endsWith('&') });
    else out.push([]);
  }
  return out;
}

const READERS = new Set(['cat', 'head', 'tail', 'sed', 'nl', 'less', 'more', 'awk', 'bat']);

/** The files a shell command prints or rewrites, resolved from the project root. */
function shellFiles(command, cwd) {
  const opened = [];
  const written = [];
  let dir = cwd;
  for (const stage of stages(command)) {
    const words = [];
    for (let i = 0; i < stage.length; i++) {
      if (stage[i].redirect) {
        const target = !stage[i].dup && stage[i + 1]?.word;
        if (target && !target.startsWith('&')) written.push(projectPath(target, dir));
        i++;
      } else words.push(stage[i].word);
    }
    const [name, ...rest] = words;
    if (name === 'cd' && rest[0]) dir = resolve(dir || ROOT, rest[0]);
    if (name === 'tee') rest.filter((w) => !w.startsWith('-')).forEach((w) => written.push(projectPath(w, dir)));
    if (!READERS.has(name)) continue;
    let files = rest.filter((w) => !w.startsWith('-'));
    // sed and awk take a program before the files.
    if ((name === 'sed' || name === 'awk') && !rest.some((w) => /^-[ef]$/.test(w))) files = files.slice(1);
    const paths = files.filter((w) => /[./]/.test(w)).map((w) => projectPath(w, dir));
    (name === 'sed' && rest.some((w) => w.startsWith('-i')) ? written : opened).push(...paths);
  }
  return { opened: opened.filter(Boolean), written: written.filter(Boolean) };
}

/** Distinct project files opened before the first edit of a file outside the pipeline's own. */
function filesBeforeEdit(events) {
  const failed = new Set();
  for (const { e } of events) for (const b of blocks(e)) if (b.type === 'tool_result' && b.is_error) failed.add(b.tool_use_id);
  const opened = new Set();
  const done = new Set();
  for (const { e } of events) {
    for (const t of toolUses(e)) {
      if (done.has(t.id) || failed.has(t.id)) continue;
      done.add(t.id);
      const i = t.input ?? {};
      if (t.name === 'Read') {
        const p = projectPath(String(i.file_path ?? ''), e.cwd);
        if (p) opened.add(p);
      } else if (['Write', 'Edit', 'NotebookEdit'].includes(t.name)) {
        const p = projectPath(String(i.file_path ?? i.notebook_path ?? ''), e.cwd);
        if (p && !inPipeline(p)) return opened.size;
      } else if (t.name === 'Bash') {
        const f = shellFiles(String(i.command ?? ''), e.cwd);
        f.opened.forEach((p) => opened.add(p));
        if (f.written.some((p) => !inPipeline(p))) return opened.size;
      }
    }
  }
  return null;
}

// ------------------------------------------------ usage

function measureTranscripts() {
  const none = { started: null, ended: null, elapsed_min: null, active_min: null, tokens: null, agents: null, files_before_first_edit: null };
  const events = [];
  let agents = 0;
  let untraced = 0;
  for (const s of sessions()) {
    const mine = owned(s.events);
    if (!mine.length) continue;
    // A subagent belongs, whole, to the phase that was current when it started.
    const starts = new Set(mine.filter((x) => x.agent && x === x.agent.first).map((x) => x.agent));
    events.push(...mine.filter((x) => !x.agent), ...s.events.filter((x) => starts.has(x.agent)));
    agents += starts.size;
    // A dispatch that succeeded and left no transcript: its tokens cannot be counted.
    const failed = new Set();
    for (const { e } of mine) for (const b of blocks(e)) if (b.type === 'tool_result' && b.is_error) failed.add(b.tool_use_id);
    const calls = new Set(mine.flatMap(({ e }) => toolUses(e)).filter((t) => (t.name === 'Agent' || t.name === 'Task') && !failed.has(t.id)).map((t) => t.id));
    for (const a of s.agents) calls.delete(a.spawnedBy);
    const unlinked = [...starts].filter((a) => !a.spawnedBy).length;
    untraced += Math.max(0, calls.size - unlinked);
  }
  if (!events.length) {
    notes.push('no local transcript shows work on this phase');
    return none;
  }
  events.sort((a, b) => a.at - b.at);

  const rel = DIR.path.slice(ROOT.length + 1);
  const commits = git('log', '--all', '--format=%aI', '--', rel).split('\n').map((d) => Date.parse(d)).filter(Boolean);
  if (commits.length && Math.min(...commits) < events[0].at - COMMIT_SLACK_MS) {
    notes.push('transcripts do not reach back to the first commit of the phase folder');
    return none;
  }

  const started = events[0].at, ended = events.at(-1).at;
  let active = 0;
  for (let i = 1; i < events.length; i++) {
    const gap = events[i].at - events[i - 1].at;
    if (gap <= IDLE_MS) active += gap;
  }

  // One message is written over several lines, each with its usage: count its id once.
  const usage = new Map();
  for (const { e } of events) {
    const m = e.message;
    if (e.type !== 'assistant' || !m?.usage || m.model === '<synthetic>') continue;
    const key = m.id ?? e.requestId ?? e.uuid;
    const u = usage.get(key) ?? [0, 0, 0, 0];
    ['input_tokens', 'output_tokens', 'cache_read_input_tokens', 'cache_creation_input_tokens']
      .forEach((f, i) => { u[i] = Math.max(u[i], m.usage[f] || 0); });
    usage.set(key, u);
  }
  const sum = (i) => [...usage.values()].reduce((a, u) => a + u[i], 0);
  let tokens = usage.size ? { input: sum(0), output: sum(1), cache_read: sum(2), cache_write: sum(3) } : null;
  if (!tokens) notes.push('the transcripts carry no token usage');
  if (untraced) {
    tokens = null;
    notes.push(`${untraced} agent(s) have no transcript, so tokens and files opened are unknown`);
  }

  const files = untraced ? null : filesBeforeEdit(events);
  if (files === null && !untraced) notes.push('no edit outside docs/ seen, so files opened before it is unknown');

  return {
    started: new Date(started).toISOString(),
    ended: new Date(ended).toISOString(),
    elapsed_min: Math.round((ended - started) / 60000),
    active_min: Math.round(active / 60000),
    tokens,
    agents: agents + untraced,
    files_before_first_edit: files,
  };
}

// ------------------------------------------------ review and verification records

function reviewRecords() {
  const reviews = join(DIR.path, 'reviews');
  const rounds = dirs(reviews).filter((e) => e.isDirectory() && /^round-\d+$/.test(e.name)
    && ['findings.json', 'findings.md'].some((f) => existsSync(join(reviews, e.name, f))))
    .map((e) => e.name).sort((a, b) => a.slice(6) - b.slice(6));
  if (!rounds.length) {
    notes.push('no review round is recorded');
    return { p0: null, p1: null, review_rounds: null };
  }
  const worst = new Map();
  let broken = 0;
  for (const round of rounds) {
    const o = parse(read(join(reviews, round, 'findings.json')) ?? '');
    const list = Array.isArray(o?.blockers) ? o.blockers : null;
    if (!list || (!list.length && (o.counts?.P0 || o.counts?.P1))) { broken++; continue; }
    for (const b of list) {
      const level = /^P([01])$/.exec(b?.severity)?.[1];
      if (level === undefined || b.origin === 'pre_existing') continue;
      // A class that comes back in a later round is the same defect, not a new one.
      const key = String(b.class ?? `${b.file ?? b.lead_file}:${b.line ?? b.issue}`).trim().toLowerCase();
      worst.set(key, Math.min(worst.get(key) ?? 1, Number(level)));
    }
  }
  if (broken) {
    notes.push(`${broken} review round(s) have no readable findings.json, so P0 and P1 are unknown`);
    return { p0: null, p1: null, review_rounds: rounds.length };
  }
  const count = (l) => [...worst.values()].filter((v) => v === l).length;
  return { p0: count(0), p1: count(1), review_rounds: rounds.length };
}

/** Gaps in one VERIFICATION.md, or null when it cannot be read or is a later verification. */
function firstGaps(text) {
  const front = /^---\r?\n([\s\S]*?)\r?\n---/.exec(text ?? '')?.[1];
  if (!front) return null;
  if (/previous_status:\s*["']?[a-z_]/.test(front)) return null;
  const ids = new Set();
  let key = null;
  let item = 0;
  let indent = null;
  for (const line of front.split(/\r?\n/)) {
    const top = /^([A-Za-z_]+):/.exec(line);
    if (top) { key = top[1]; indent = null; continue; }
    if (key !== 'gaps' && key !== 'validation_gaps') continue;
    const entry = /^(\s*)- (.*)$/.exec(line);
    if (entry && (indent === null || entry[1].length === indent)) { indent = entry[1].length; ids.add(`#${++item}`); }
    const id = /gap_id:\s*["']?([\w.-]+)/.exec(line)?.[1];
    if (id) { ids.delete(`#${item}`); ids.add(id); }
  }
  if (!ids.size && /^status:\s*gaps_found/m.test(front)) return null;
  return ids.size;
}

function verificationGaps() {
  const path = join(DIR.path, 'VERIFICATION.md');
  const rel = path.slice(ROOT.length + 1);
  const oldest = git('log', '--all', '--reverse', '--format=%H', '--', rel).split('\n')[0];
  let gaps = oldest ? firstGaps(git('show', `${oldest}:./${rel}`)) : null;
  const current = read(path);
  if (gaps === null) gaps = firstGaps(current);
  if (gaps === null) {
    // The verifier writes the file with Write, so the first report is in the transcript.
    const writes = sessions().flatMap((s) => s.events).sort((a, b) => a.at - b.at)
      .flatMap(({ e }) => toolUses(e))
      .filter((t) => t.name === 'Write' && String(t.input?.file_path ?? '').endsWith('/' + rel));
    if (writes.length) gaps = firstGaps(writes[0].input.content);
  }
  if (gaps === null) notes.push(current === null ? 'there is no VERIFICATION.md' : 'the first verification report cannot be found');
  return gaps;
}

// ------------------------------------------------ write the line

const risk = riskOf(PHASE);
if (!risk) notes.push('ROADMAP.md gives the phase no risk level');

const before = fileLines();
const previous = before.map(parse).find((o) => samePhase(o, milestone, PHASE));

// What the phase had, not what OPTIONS.md says now, once it has been recorded.
let graph = previous?.graph ?? null;
if (!graph) {
  graph = graphSetting(PHASE);
  const hasGraph = existsSync(join(ROOT, 'docs/state/graphs/graph.json'));
  if (graph === 'on' && !hasGraph) { graph = null; notes.push('the graph was on but no graph.json exists'); }
  else if (!existsSync(join(MDIR, 'OPTIONS.md')) && !graphOff() && hasGraph) {
    graph = null;
    notes.push('a graph exists and no OPTIONS.md says whether this phase used it');
  }
}

const transcript = measureTranscripts();
const review = reviewRecords();
const record = {
  milestone, phase: DIR.nn, risk, graph,
  ...transcript,
  ...review,
  gaps_first_verification: verificationGaps(),
  notes,
};

const kept = before.filter((l) => !samePhase(parse(l), milestone, PHASE));
try {
  mkdirSync(dirname(FILE), { recursive: true });
  const tmp = `${FILE}.${process.pid}.tmp`;
  writeFileSync(tmp, [...kept, JSON.stringify(record)].join('\n') + '\n');
  renameSync(tmp, FILE);
} catch (e) { fail(e.message); }

if (previous?.tokens && !record.tokens) console.log('warning: the earlier line had token counts that could not be measured again');
console.log(JSON.stringify(record));
