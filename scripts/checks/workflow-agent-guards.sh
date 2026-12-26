#!/usr/bin/env bash
# A plugin agent starts only under `<plugin>:<name>`; a bare name fails with "agent type not found". This runs
# the shared block of every workflow script against the real agent files, and fails when a script can start an
# agent past that block.
#
# Usage: bash scripts/checks/workflow-agent-guards.sh
set -uo pipefail
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
TMP="$(mktemp -d)" || exit 1
trap 'rm -rf "$TMP"' EXIT

cat >"$TMP/guard.mjs" <<'JS'
import { readFileSync, readdirSync, existsSync } from 'node:fs';
const plugins = process.argv[2];
const dir = `${plugins}/dev-kit-core/references/workflows`;
const AsyncFunction = (async () => {}).constructor;

// Every agent file, as [name, qualified name]. A name in two plugins could not be resolved.
const agents = readdirSync(plugins).filter((p) => existsSync(`${plugins}/${p}/agents`)).flatMap((p) =>
  readdirSync(`${plugins}/${p}/agents`).filter((f) => f.endsWith('.md')).map((f) => [f.slice(0, -3), `${p}:${f.slice(0, -3)}`]));
const names = agents.map(([name]) => name);

// Problems of one script's source, as text. Empty means that no bare plugin agent name can reach the runtime.
async function problems(source) {
  const found = [];
  const code = source.replace(/^export const meta/m, 'const meta');
  try { new AsyncFunction('args', 'agent', 'parallel', 'log', 'phase', 'workflow', code); } catch (e) { return [`does not parse: ${e.message}`]; }
  const block = /^\/\/ --- plugin agents:.*?^\/\/ --- end of the shared block ---$/ms.exec(code)?.[0];
  const rest = (block ? code.replace(block, '') : code).replace(/\/\*[\s\S]*?\*\//g, '').replace(/^\s*\/\/.*$/gm, '');
  // Without the block, a script may name only the built-in agent, as a literal.
  const types = [...rest.matchAll(/\bagentType\b(?!\s*:\s*['"]general-purpose['"])/g)].length;
  if (!block) return types > 0 ? ['sets agentType without the shared block'] : [];
  if (/(?<![\w.])agent\(/.test(rest)) found.push('calls agent() directly instead of startAgent()');
  const seen = [];
  const stub = async (_, opts) => { seen.push(opts.agentType); if (opts.label === 'boom') throw new Error("agent type 'x' not found. Available agents: a, b"); return {}; };
  const { startAgent, notRun } = new Function('agent', 'log', `${block}\nreturn { startAgent, notRun };`)(stub, () => {});
  const extra = ['general-purpose', 'my-project-agent', undefined];
  for (const type of [...names, ...agents.map(([, q]) => q), ...extra]) await startAgent('p', { label: 'l', agentType: type });
  const want = [...agents.map(([, q]) => q), ...agents.map(([, q]) => q), ...extra];
  const wrong = want.filter((w, i) => w !== seen[i]);
  if (wrong.length) found.push(`the block does not resolve: ${wrong.join(', ')}`);
  const result = await startAgent('p', { label: 'boom', agentType: 'qa' });
  if (result !== null || notRun[0]?.error !== "agent type 'x' not found.") found.push('the error of an agent that did not start is lost');
  const returns = rest.slice(rest.lastIndexOf('\nreturn'));
  if (!/notRun|dropped|tracksNeedingRedispatch/.test(returns)) found.push('does not return what did not run');
  return found;
}

let failed = 0;
const check = (name, ok, detail = '') => { if (!ok) failed = 1; console.log(`${ok ? 'PASS' : 'FAIL'}: ${name}${ok ? '' : ` — ${detail}`}`); };
check('no agent name is used by two plugins', new Set(names).size === names.length, names.filter((n, i) => names.indexOf(n) !== i).join());

const blocks = new Set();
for (const file of readdirSync(dir).filter((f) => f.endsWith('.workflow.mjs')).sort()) {
  const source = readFileSync(`${dir}/${file}`, 'utf8');
  const bad = await problems(source);
  check(file, bad.length === 0, bad.join('; '));
  const block = /^\/\/ --- plugin agents:.*?^\/\/ --- end/ms.exec(source)?.[0];
  if (block) blocks.add(block);
}
check('the shared block is the same everywhere', blocks.size === 1, `${blocks.size} versions`);

// The guard must catch what it is for.
const sample = readFileSync(`${dir}/review-finders.workflow.mjs`, 'utf8');
const caught = async (name, source) => check(`catches ${name}`, source !== sample && (await problems(source)).length > 0, 'not caught');
await caught('a direct agent() call', sample.replace('() => startAgent(', '() => agent('));
await caught('an agent missing from the block', sample.replace('project-researcher qa ', 'project-researcher '));
await caught('a script that names an agent without the block', "export const meta = {};\nawait agent('p', { agentType: 'qa' });\nreturn {};");
process.exit(failed);
JS

if node "$TMP/guard.mjs" "$ROOT/plugins"; then echo "workflow-agent-guards: PASS"; else echo "workflow-agent-guards: FAIL"; exit 1; fi
