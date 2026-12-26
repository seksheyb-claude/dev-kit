#!/usr/bin/env bash
# Every skill, agent and command starts with frontmatter that a strict YAML parser accepts and that
# has a description. An unquoted "word: word" in a description is the usual mistake.
cd "$(dirname "$0")/../.." || exit 1
node - <<'JS'
const fs = require('fs'), path = require('path');
const walk = (d) => fs.readdirSync(d, { withFileTypes: true }).flatMap((e) => e.isDirectory() ? walk(path.join(d, e.name)) : [path.join(d, e.name)]);
const files = walk('plugins').filter((f) => /\/skills\/[^/]+\/SKILL\.md$|\/agents\/[^/]+\.md$|\/commands\/.*\.md$/.test(f));
let bad = 0;
const fail = (f, why) => { bad++; console.log(`FAIL: ${f}: ${why}`); };
for (const f of files) {
  const m = fs.readFileSync(f, 'utf8').match(/^---\n([\s\S]*?)\n---\n/);
  if (!m) { fail(f, 'no frontmatter at the top'); continue; }
  if (!/^description: *\S/m.test(m[1])) fail(f, 'no description');
  for (const line of m[1].split('\n')) {
    const v = line.match(/^[A-Za-z][\w-]*: +([^"'>|[{#].*)$/);
    if (v && /: | #|:$/.test(v[1])) fail(f, `quote this value: ${line.slice(0, 80)}`);
    const q = line.match(/^[A-Za-z][\w-]*: +(".*)$/);
    if (q) { try { JSON.parse(q[1]); } catch { fail(f, `broken quotes: ${line.slice(0, 80)}`); } }
  }
}
console.log(`frontmatter-guards: ${bad ? 'FAIL' : `PASS (${files.length} files)`}`);
process.exit(bad ? 1 : 0);
JS
