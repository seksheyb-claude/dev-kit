#!/usr/bin/env node
'use strict';
// dk-context.js — the dk status line: model, milestone and phase, context left, unsaved vault notes.
//
//   node dk-context.js --statusline   ← Claude Code `statusLine` command (NOT a hook)
//
// It shows the context figure to the person and tells Claude nothing (see ../CONTRACTS.md, "No context
// warnings"). It runs several times a second: it never throws and never exits non-zero.

const fs = require('fs');
const path = require('path');
const dk = require('./lib/dk-common.js');

function clampPct(n) {
  if (typeof n !== 'number' || !isFinite(n)) return null;
  return Math.max(0, Math.min(100, n));
}

// ---------------------------------------------------------------- statusline mode

// The statusline payload is not a hook payload — it carries `context_window` and a `model`
// object, and readPayload's "unparseable is a real fault" stance is wrong for it (a broken
// statusline should still print something). So stdin is read directly here.
function readStatuslinePayload(cb) {
  let input = '';
  const timer = setTimeout(() => finish(null), 3000);
  let done = false;
  function finish(data) {
    if (done) return;
    done = true;
    clearTimeout(timer);
    try { cb(data); } catch { process.stdout.write('\n'); }
    process.exit(0);
  }
  try {
    process.stdin.setEncoding('utf8');
    process.stdin.on('data', c => { input += c; });
    process.stdin.on('error', () => finish(null));
    process.stdin.on('end', () => {
      let data = null;
      try { data = JSON.parse(input); } catch { /* render what we can: nothing */ }
      finish(data);
    });
  } catch { finish(null); }
}

function modelName(data) {
  const m = data && data.model;
  if (!m) return '';
  if (typeof m === 'string') return m;
  return m.display_name || m.displayName || m.name || m.id || '';
}

// Milestone/phase segment. Absent state is the normal case outside a dk run, and the
// self-scope guard deliberately does NOT apply in statusline mode: the ctx number is
// useful in every repo, so only the dk-specific segments drop out.
function positionSegment(data) {
  const milestone = dk.stateKey(data, 'milestone');
  const phase = dk.stateKey(data, 'phase');
  if (milestone && phase) return `${milestone}·phase ${phase}`;
  return milestone || (phase ? `phase ${phase}` : '');
}

// Queue path is fixed by CONTRACTS.md (`.claude/dk-wiki-pending`, tab-separated). Consumers
// dedupe by path keeping the newest entry, so the pending count is unique paths, not lines.
function wikiPending(data) {
  let raw;
  try {
    raw = fs.readFileSync(path.join(dk.root(data), '.claude', 'dk-wiki-pending'), 'utf8');
  } catch { return 0; }
  const paths = new Set();
  for (const line of raw.split('\n')) {
    if (!line.trim()) continue;
    const p = line.split('\t')[2];
    if (p && p.trim()) paths.add(p.trim());
  }
  return paths.size;
}

function runStatusline() {
  readStatuslinePayload(data => {
    if (!data) { process.stdout.write('\n'); return; }

    const cw = data.context_window || {};
    const remaining = clampPct(cw.remaining_percentage);

    const segments = [];
    const model = modelName(data);
    if (model) segments.push(model);

    const position = positionSegment(data);
    if (position) segments.push(position);

    // What is left, not what is used.
    if (remaining !== null) segments.push(`ctx ${Math.round(remaining)}%`);

    const pending = wikiPending(data);
    if (pending > 0) segments.push(`wiki ${pending} pending`);

    process.stdout.write(segments.join(' │ ') + '\n');
  });
}

// ---------------------------------------------------------------- entry

try {
  if (process.argv.includes('--statusline')) runStatusline();
  else process.exit(0);
} catch {
  process.exit(0);
}
