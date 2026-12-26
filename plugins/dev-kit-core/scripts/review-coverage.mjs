#!/usr/bin/env node
/**
 * review-coverage — which commits of this branch were reviewed, and does the final gate still hold.
 *
 *   review-coverage.mjs <base branch>      prints JSON; exit 0, or 2 on a usage or git error
 *
 * A review record is a findings.json under docs/milestones/<M>/phases/<phase>/reviews/. It covers the commits
 * in `diff_base..reviewed_sha`, if `complete` is true and the commit is on this branch. A commit on
 * the branch but in no record is uncovered. Commits that came from the base branch do not count, a
 * merge counts only for what its author changed by hand, and .dk-state, docs/, wiki/, the root CLAUDE.md,
 * README, version and changelog edits need no review.
 *
 *   reviewBase    start the next review here: the newest reviewed commit with nothing uncovered
 *                 behind it, or the merge base
 *   uncovered     [{ sha, subject, files }], oldest first
 *   uncommitted   changed files that are not committed yet
 *   openFindings  records of this branch whose last round still has a P0 or P1
 *   ignored       records that cover nothing, and why
 *   finalGate     status: none (not a pipeline branch) | missing | invalid | BLOCKER | stale | passed
 *                 `changed` lists the commits since the gate's `sha` that need it to run again
 */

import { spawnSync } from 'node:child_process';
import { existsSync, readdirSync, readFileSync } from 'node:fs';
import { basename, dirname, join } from 'node:path';

const die = (msg) => { process.stderr.write(`review-coverage: ${msg}\n`); process.exit(2); };
let root = process.cwd();
const tryGit = (...args) => {
  const r = spawnSync('git', ['-c', 'core.quotePath=false', ...args], { cwd: root, encoding: 'utf8', maxBuffer: 1 << 28 });
  return r.status === 0 ? r.stdout : null;
};
const git = (...args) => tryGit(...args) ?? die(`git ${args.join(' ')} failed`);
const lines = (text) => text.split('\n').filter(Boolean);
const commit = (ref) => (typeof ref === 'string' && ref && !ref.startsWith('-') ? tryGit('rev-parse', '--verify', '--quiet', `${ref}^{commit}`)?.trim() || null : null);
const isAncestor = (a, b) => tryGit('merge-base', '--is-ancestor', a, b) !== null;

const [baseName, ...extra] = process.argv.slice(2);
if (!baseName || baseName.startsWith('-') || extra.length) die('usage: review-coverage.mjs <base branch>');
root = tryGit('rev-parse', '--show-toplevel')?.trim() || die('not a git repository');
const base = commit(`origin/${baseName}`) ?? commit(baseName) ?? die(`no such branch: ${baseName}`);
const head = commit('HEAD') ?? die('no commits');
const mergeBase = tryGit('merge-base', base, head)?.trim().split('\n')[0] || die(`no common history with ${baseName}`);

// ---------------------------------------------------------------- what needs no review

const DOCS = /^(docs|wiki)\//;
const DOC_FILES = /^(README|CHANGELOG|CHANGES|HISTORY|CONTRIBUTING|LICENSE|NOTICE)\.(md|txt|rst|adoc)$|^(README|CHANGELOG|LICENSE|NOTICE|VERSION)$/;
const MANIFESTS = /^(package|package-lock|composer|plugin|marketplace)\.json$|^(pyproject|Cargo)\.toml$|^(Cargo|uv|poetry)\.lock$|^pubspec\.yaml$|^mix\.exs$|^app\.json$|^build\.gradle(\.kts)?$|^gradle\.properties$|\.(cs|fs|vb)proj$|^Directory\.Build\.props$/;
const VERSION_LINE = /^[+-](\s*"?version"?\s*[:=]|\s*@version\s+"|\s*"?(versionName|versionCode|buildNumber)"?[\s:=]+["'\d]|\s*<(Version|AssemblyVersion|FileVersion|VersionPrefix|InformationalVersion)>[^<]*<\/)/;
// Indented, `version:` in a pubspec is the version of a dependency.
const YAML_VERSION_LINE = /^[+-]version:/;
const isDoc = (file) => DOCS.test(file) || DOC_FILES.test(basename(file)) || ['.dk-state', 'CLAUDE.md', '.claude/learnings.jsonl'].includes(file);

/** The files of one diff that need review. `diff` returns the diff of a file with no context lines. */
const code = (files, diff) => files.filter((file) => {
  if (isDoc(file)) return false;
  if (!MANIFESTS.test(basename(file))) return true;
  const changed = lines(diff(file) ?? '').filter((l) => /^[+-]/.test(l) && !/^(\+\+\+|---) /.test(l));
  return changed.length === 0 || !changed.every((l) => (file.endsWith('.yaml') ? YAML_VERSION_LINE : VERSION_LINE).test(l));
});

// --remerge-diff shows a merge as what differs from the automatic result; git before 2.35 has only --cc.
const show = (sha, ...args) => tryGit('show', '--remerge-diff', '--format=', ...args, sha) ?? git('show', '--cc', '--format=', ...args, sha);
const cache = new Map();
function codeFiles(sha) {
  if (!cache.has(sha)) {
    const files = lines(show(sha, '--name-only', '--no-renames'));
    cache.set(sha, code(files, (file) => tryGit('show', '--remerge-diff', '--format=', '-U0', sha, '--', file)));
  }
  return cache.get(sha);
}
/** Commits after `from` that are on this branch, not on the base, and change code. Oldest first. */
const codeCommits = (from) => lines(git('rev-list', '--topo-order', '--reverse', head, `^${base}`, `^${from}`)).filter((sha) => codeFiles(sha).length);
const describe = (sha) => ({ sha, subject: git('show', '-s', '--format=%s', sha).trim(), files: codeFiles(sha) });

const uncommitted = code(
  [...new Set([...lines(git('diff', 'HEAD', '--name-only', '--no-renames')), ...lines(git('ls-files', '--others', '--exclude-standard'))])],
  (file) => tryGit('diff', 'HEAD', '-U0', '--', file),
);

// ---------------------------------------------------------------- review records

const entries = (dir) => { try { return readdirSync(join(root, dir), { withFileTypes: true }).filter((e) => e.isDirectory()).map((e) => e.name); } catch { return []; } };
const json = (path) => { try { return JSON.parse(readFileSync(join(root, path), 'utf8')); } catch { return null; } };

const covered = new Set();
const reviewed = [];
const records = [];
const ignored = [];
const openFindings = [];
for (const m of entries('docs/milestones')) for (const phase of entries(`docs/milestones/${m}/phases`)) {
  const reviews = `docs/milestones/${m}/phases/${phase}/reviews`;
  const rounds = entries(reviews).filter((d) => /^round-\d+$/.test(d)).sort((a, b) => a.slice(6) - b.slice(6));
  const paths = ['.', ...rounds].map((d) => join(reviews, d, 'findings.json')).filter((p) => existsSync(join(root, p)));
  for (const path of paths) {
    const record = json(path);
    const sha = commit(record?.reviewed_sha);
    if (sha && isAncestor(sha, base)) continue; // merged earlier
    const from = commit(record?.diff_base);
    const reason = !record ? 'not valid JSON'
      : !sha ? 'reviewed_sha is missing or not a commit here'
      : !isAncestor(sha, head) ? 'reviewed_sha is not on this branch'
      : !from ? 'diff_base is missing or not a commit here'
      : record.complete !== true ? 'the review is not complete' : null;
    if (reason) ignored.push({ path, reason });
    else {
      records.push(path);
      reviewed.push(sha);
      for (const c of lines(git('rev-list', sha, `^${from}`))) covered.add(c);
    }
    // Earlier rounds list what was fixed since; only the last one says what is open.
    const last = dirname(path) === reviews || dirname(path).endsWith(`/${rounds.at(-1)}`);
    const { P0 = 0, P1 = 0 } = record?.counts ?? {};
    // A record of another branch, such as a milestone that was squash-merged, says nothing about this one.
    if (last && sha && isAncestor(sha, head) && P0 + P1 > 0) openFindings.push({ path, P0, P1 });
  }
}

const uncovered = codeCommits(mergeBase).filter((sha) => !covered.has(sha));
const order = lines(git('rev-list', '--topo-order', head, `^${base}`));
const reviewBase = reviewed
  .sort((a, b) => order.indexOf(a) - order.indexOf(b))
  .find((sha) => { const behind = new Set(lines(git('rev-list', sha, `^${base}`))); return !uncovered.some((c) => behind.has(c)); }) ?? mergeBase;

// ---------------------------------------------------------------- final gate

function finalGate() {
  const changedHere = [...lines(git('diff', '--name-only', mergeBase, head)), ...lines(git('diff', 'HEAD', '--name-only')), ...lines(git('ls-files', '--others', '--exclude-standard'))];
  const own = /^milestone\/(.+)$/.exec(git('rev-parse', '--abbrev-ref', 'HEAD').trim())?.[1];
  const path = own ? `docs/milestones/${own}/reports/final-gate.json` : changedHere.find((f) => /^docs\/milestones\/[^/]+\/reports\/final-gate\.json$/.test(f));
  if (!path) return { status: 'none' };
  if (!existsSync(join(root, path))) return { status: 'missing', path };
  const record = json(path);
  const invalid = (reason) => ({ status: 'invalid', path, reason });
  if (!record || !['passed', 'BLOCKER'].includes(record.verdict)) return invalid('no verdict `passed` or `BLOCKER`');
  const { open_threats, failed_lanes, not_run, waivers = [] } = record;
  if (record.verdict === 'BLOCKER') return { status: 'BLOCKER', path, open_threats, failed_lanes, not_run };
  if (![open_threats, failed_lanes, not_run].every((l) => Array.isArray(l) && l.length === 0)) return invalid('verdict `passed`, but open_threats, failed_lanes and not_run are not all empty lists');
  const sha = commit(record.sha);
  if (!sha || !isAncestor(sha, head)) return invalid('sha is not a commit on this branch');
  const changed = codeCommits(sha).map(describe);
  return { status: changed.length || uncommitted.length ? 'stale' : 'passed', path, sha, waivers, changed };
}

process.stdout.write(JSON.stringify({
  base, head, mergeBase, reviewBase, records, ignored, openFindings,
  uncovered: uncovered.map(describe), uncommitted, finalGate: finalGate(),
}, null, 2) + '\n');
