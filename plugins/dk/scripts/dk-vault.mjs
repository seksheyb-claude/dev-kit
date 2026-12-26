#!/usr/bin/env node
/**
 * dk-vault — create and check a project's vault (`wiki/`), and clear saved entries off its queue.
 *
 *   dk-vault.mjs init                 create wiki/ with an index note; does nothing if wiki/ has files
 *   dk-vault.mjs check [note...]      check the named notes, or every DevKit note in the vault
 *   dk-vault.mjs saved <note...>      check the named notes, then drop the queue entries they cover
 *   dk-vault.mjs skip <artifact...>   drop queue entries for artifacts that need no note
 *
 * Options: --root <dir>  project root (default: nearest parent of the cwd with .dk-state or .git)
 *
 * Exit codes
 *   0  every note checked passed (for init: the vault exists)
 *   1  at least one problem, printed one per line
 *   2  usage error or unreadable project
 *   3  no notes were checked; this is not a pass
 *
 * A DevKit note is one whose frontmatter `type` is a number. Other Markdown in wiki/ is ignored
 * unless it is named on the command line. The contract is hooks/CONTRACTS.md.
 */

import { readFileSync, writeFileSync, readdirSync, existsSync, statSync, mkdirSync, openSync, writeSync, closeSync, realpathSync } from 'node:fs';
import { join, resolve, dirname, relative, sep, basename } from 'node:path';
import { spawnSync } from 'node:child_process';

const INDEX = `# Project vault

This folder keeps the reasoning that the code and the documents do not: why an option was chosen
and what lost, what actually caused a bug, and what a constraint cost to learn. DevKit writes one
short note per artifact while the reasoning is still fresh. The folder is committed with the
project and opens in Obsidian as it is.

Each note starts with these properties:

| Property | Meaning |
|---|---|
| \`type\` | 1 decision and rejected alternatives, 2 post-mortem, 3 constraint and how it was learned, 4 domain knowledge, 5 milestone retrospect, 6 dismissed finding |
| \`scope\` | \`project\`, a milestone such as \`v2\`, or a phase such as \`v2/phase-03\` |
| \`status\` | \`active\`, or \`superseded-by\` and a link to the note that replaced it |
| \`source\` | the file the note is about |

To find a note, search for a word, or for a property such as \`type: 1\`.
`;

const fail = (msg) => { process.stderr.write(`dk-vault: ${msg}\n`); process.exit(2); };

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
const [command, ...named] = rest;
if (!['init', 'check', 'saved', 'skip'].includes(command)) fail('usage: dk-vault.mjs init | check [note...] | saved <note...> | skip <artifact...>');
if (command === 'saved' && !named.length) fail('saved needs at least one note');
if (command === 'skip' && !named.length) fail('skip needs at least one artifact');
if (command === 'init' && named.length) fail('init takes no arguments');

function findRoot() {
  if (rootArg) return resolve(rootArg);
  for (let d = process.cwd(); ; d = dirname(d)) {
    if (existsSync(join(d, '.dk-state')) || existsSync(join(d, '.git'))) return d;
    if (dirname(d) === d) return process.cwd();
  }
}
const real = (p) => { try { return realpathSync(p); } catch { return p; } };
const ROOT = real(findRoot());
if (!existsSync(ROOT)) fail(`no such directory: ${ROOT}`);
const WIKI = real(join(ROOT, 'wiki'));
const QUEUE = join(ROOT, '.claude', 'dk-wiki-pending');

// ---------------------------------------------------------------- init

if (command === 'init') {
  try {
    if (existsSync(WIKI) && readdirSync(WIKI).length) {
      console.log('wiki/ already exists; left as it is');
    } else {
      mkdirSync(WIKI, { recursive: true });
      writeFileSync(join(WIKI, 'index.md'), INDEX, { flag: 'wx' });
      console.log('created wiki/index.md');
    }
  } catch (e) { fail(e.message); }
  process.exit(0);
}

// ---------------------------------------------------------------- reading notes

const posix = (p) => p.split(sep).join('/');
const isFile = (p) => { try { return statSync(p).isFile(); } catch { return false; } };

// ---------------------------------------------------------------- skip

if (command === 'skip') {
  try {
    const waiting = queueLines();
    const done = new Set();
    let unknown = 0;
    for (const n of named) {
      // Read from the cwd or from the root, whichever is queued: the artifact may be gone by now.
      const paths = [resolve(n), resolve(ROOT, n)].map((p) => resolvedDebug(posix(relative(ROOT, real(p)))));
      const path = paths.find((p) => waiting.some((l) => resolvedDebug(l.path) === p));
      const lines = waiting.filter((l) => resolvedDebug(l.path) === path);
      if (!path) { console.log(`problem: ${n}: not in the queue`); unknown++; continue; }
      blank(lines);
      done.add(path);
      console.log(`skipped: ${path}`);
    }
    console.log(`cleared from the queue: ${done.size} artifact(s)`);
    process.exit(unknown ? 1 : 0);
  } catch (e) { fail(e.message); }
}

function walk(dir, out = []) {
  for (const e of readdirSync(dir, { withFileTypes: true })) {
    if (e.name.startsWith('.')) continue;
    const p = join(dir, e.name);
    if (e.isDirectory()) walk(p, out);
    else if (isFile(p)) out.push(p);
  }
  return out;
}

const scalar = (s) => {
  const v = s.trim();
  const quoted = v.match(/^(["'])(.*?)\1\s*(#.*)?$/);
  return quoted ? quoted[2] : v.replace(/(^|\s+)#.*$/, '').trim();
};

// Reads only the YAML the contract uses: `key: value`, `key: [a, b]` and `key:` + `- item` lines.
function readNote(file) {
  const text = readFileSync(file, 'utf8').replace(/^\uFEFF/, '').replace(/\r\n/g, '\n');
  const m = text.match(/^---\n([\s\S]*?)\n---[ \t]*(?:\n|$)/);
  const fields = {};
  let key = null;
  for (const line of m ? m[1].split('\n') : []) {
    const kv = line.match(/^([A-Za-z_][\w-]*):(?:\s+(.*)|\s*)$/);
    const item = line.match(/^\s*-\s+(.*)$/);
    if (kv) {
      key = kv[1];
      const v = scalar(kv[2] || '');
      const list = v.match(/^\[(?!\[)(.*)\]$/);
      fields[key] = list ? list[1].split(',').map(scalar).filter(Boolean) : v ? [v] : [];
    } else if (item && key) fields[key].push(scalar(item[1]));
  }
  return { file, name: posix(relative(ROOT, file)), text, fields };
}

const one = (note, key) => (note.fields[key] || [])[0] || '';
const isDevKit = (note) => /^\d+$/.test(one(note, 'type'));

// ---------------------------------------------------------------- the notes to check

let files = [];
try { if (existsSync(WIKI)) files = walk(WIKI); } catch (e) { fail(e.message); }

const problems = [];
const notes = [];
if (named.length) {
  for (const n of named) {
    const p = real(existsSync(resolve(n)) ? resolve(n) : resolve(ROOT, n));
    if (!isFile(p)) problems.push(`${n}: note not found`);
    else if (!p.startsWith(WIKI + sep) || !p.endsWith('.md')) problems.push(`${n}: not a Markdown file in wiki/`);
    else notes.push(readNote(p));
  }
} else {
  try { notes.push(...files.filter((f) => f.endsWith('.md')).map(readNote).filter(isDevKit)); } catch (e) { fail(e.message); }
}

if (!notes.length && !problems.length) {
  console.log('NO NOTES CHECKED: this vault has no DevKit notes');
  reportQueue();
  process.exit(3);
}

// ---------------------------------------------------------------- links

// Links resolve as in Obsidian: by file name or by the end of the path, ignoring case.
const targets = new Set();
for (const f of files) {
  const parts = posix(relative(WIKI, f)).toLowerCase().split('/');
  for (let i = 0; i < parts.length; i++) {
    const tail = parts.slice(i).join('/');
    targets.add(tail);
    if (tail.endsWith('.md')) targets.add(tail.slice(0, -3));
  }
}
function linkResolves(raw) {
  const t = raw.replace(/\\$/, '').split('#')[0].trim().replace(/^\/|^wiki\//, '');
  return !t || targets.has(t.toLowerCase()) || isFile(join(ROOT, t)) || isFile(join(ROOT, `${t}.md`));
}
const linksIn = (text) => [...text
  .replace(/^(```|~~~)[\s\S]*?^\1/gm, '')
  .replace(/`[^`\n]*`/g, '')
  .matchAll(/\[\[([^\]|\n]+)(?:\|[^\]\n]*)?\]\]/g)].map((m) => m[1]);

// ---------------------------------------------------------------- checks

const missing = new Map(); // source path -> notes citing it
for (const note of notes) {
  const bad = (msg) => { problems.push(`${note.name}: ${msg}`); note.failed = true; };

  const type = one(note, 'type');
  if (!type) bad('missing `type`');
  else if (!/^[1-6]$/.test(type)) bad(`type must be 1-6, found "${type}"`);

  const scope = one(note, 'scope');
  if (!scope) bad('missing `scope`');
  else if (!/^[^\s/]+(\/phase-\d+(\.\d+)*)?$/.test(scope)) bad(`scope must be project, <M> or <M>/phase-<NN>, found "${scope}"`);

  const status = one(note, 'status');
  const by = status.match(/^superseded-by\s+\[\[([^\]|]+)(?:\|[^\]]*)?\]\]$/);
  if (!status) bad('missing `status`');
  else if (by) {
    if (by[1].split('#')[0].trim().split('/').pop().replace(/\.md$/i, '').toLowerCase() === basename(note.file, '.md').toLowerCase()) bad('superseded by itself');
    else if (!linkResolves(by[1])) bad(`superseded by a note that does not exist: [[${by[1]}]]`);
  } else if (status !== 'active') bad(`status must be active or superseded-by [[note]], found "${status}"`);

  for (const link of new Set(linksIn(note.text))) {
    if (!(by && link === by[1]) && !linkResolves(link)) bad(`broken link [[${link}]]`);
  }

  // Notes written before DevKit had its own vault carry no `source`, so only new notes need one.
  note.sources = (note.fields.source || []).map((s) => s.replace(/^\.\//, ''));
  if (!note.sources.length && named.length) bad('missing `source`');
  for (const s of note.sources) {
    if (/^([/~]|[a-z][a-z0-9+.-]*:)/i.test(s) || s.split('/').includes('..')) bad(`source must be a path from the project root, found "${s}"`);
    else if (!isFile(join(ROOT, s)) && !isFile(join(ROOT, resolvedDebug(s)))) missing.set(s, [...(missing.get(s) || []), { note, bad }]);
  }
}

// The debugger moves a finished session into resolved/, often before its first commit.
function resolvedDebug(p) { return p.replace(/^docs\/state\/debug\/(?!resolved\/)/, 'docs/state/debug/resolved/'); }

// A source that git has seen was archived, moved or deleted later: the note is still right about it.
// One that git has never seen was mistyped. A shallow clone cannot tell the two apart.
if (missing.size) {
  const git = (...a) => spawnSync('git', ['-C', ROOT, '--literal-pathspecs', ...a], { encoding: 'utf8', maxBuffer: 1 << 28, timeout: 30000 });
  const log = git('log', '--all', '--no-renames', '--relative', '--format=', '--name-only', '-z', '--', ...missing.keys());
  const seen = new Set((log.stdout || '').split(/[\0\n]/));
  const shallow = git('rev-parse', '--is-shallow-repository').stdout?.trim() === 'true';
  for (const [src, cites] of missing) {
    for (const { note, bad } of cites) {
      if (seen.has(src)) console.log(`archived: ${note.name}: ${src} (still in git history)`);
      else if (shallow) console.log(`unverified: ${note.name}: ${src} (shallow clone, history not available)`);
      else bad(`source file not found: ${src}`);
    }
  }
}

// ---------------------------------------------------------------- the queue

function queueLines() {
  let buf;
  try { buf = readFileSync(QUEUE); } catch { return []; }
  const lines = [];
  for (let start = 0; start < buf.length;) {
    const nl = buf.indexOf(10, start);
    const end = nl < 0 ? buf.length : nl;
    const path = buf.toString('utf8', start, end).split('\t')[2];
    if (path) lines.push({ start, length: end - start, path: path.trim() });
    start = end + 1;
  }
  return lines;
}

function reportQueue() {
  const waiting = new Set(queueLines().map((l) => l.path));
  if (waiting.size) console.log(`waiting for a note: ${[...waiting].join(', ')}`);
}

// Cleared lines are overwritten with spaces in place, never by rewriting the file: another session
// may be appending at the same moment, and a rewrite would lose its entry.
function blank(lines) {
  if (!lines.length) return;
  const fd = openSync(QUEUE, 'r+');
  try { for (const l of lines) writeSync(fd, Buffer.alloc(l.length, 32), 0, l.length, l.start); } finally { closeSync(fd); }
}

function clearQueue() {
  const covered = new Set(notes.filter((n) => !n.failed).flatMap((n) => n.sources.map(resolvedDebug)));
  const done = queueLines().filter((l) => covered.has(resolvedDebug(l.path)));
  blank(done);
  return new Set(done.map((l) => resolvedDebug(l.path))).size;
}

if (command === 'saved') {
  try { console.log(`cleared from the queue: ${clearQueue()} artifact(s)`); } catch (e) { fail(e.message); }
}
if (command === 'check' && !named.length) reportQueue();

for (const p of problems) console.log(`problem: ${p}`);
console.log(`${problems.length ? 'FAIL' : 'PASS'}: ${notes.length} note(s) checked, ${problems.length} problem(s)`);
process.exit(problems.length ? 1 : 0);
