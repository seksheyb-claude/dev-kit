#!/usr/bin/env bash
# Agents and commands must name their plugin's files as ${CLAUDE_PLUGIN_ROOT}/…, or
# $(dev-kit-core-root)/… from another plugin. A bare references/… path resolves against the
# user's project, so the file is silently not found. See dev-kit-core/references/plugin-paths.md.
cd "$(dirname "$0")/../.." || exit 1
python3 -I - <<'PY'
import glob, os, re, sys
bare = re.compile(r"(?<![\w/{}$)>.-])@?((?:references|skills/[a-z0-9-]+)/[A-Za-z0-9_./-]+?\.(?:md|mjs))")
rooted = re.compile(r"(\$\{CLAUDE_PLUGIN_ROOT\}|\$\(dev-kit-core-root\)|<dev-kit-core>)/((?:references|skills)/[A-Za-z0-9_./-]+?\.(?:md|mjs))")
bad = []
files = (glob.glob("plugins/*/agents/*.md") + glob.glob("plugins/*/commands/**/*.md", recursive=True)
         + glob.glob("plugins/*/skills/*/SKILL.md"))
for f in files:
    parts = f.split("/"); plug = "/".join(parts[:2]); skill = "/".join(parts[:4]) if parts[2] == "skills" else None
    for n, line in enumerate(open(f), 1):
        for m in bare.finditer(line):
            if skill and os.path.exists(f"{skill}/{m[1]}"): continue
            if os.path.exists(f"{plug}/{m[1]}") or os.path.exists(f"plugins/dev-kit-core/{m[1]}"):
                bad.append(f"{f}:{n} bare path {m[1]}")
        for m in rooted.finditer(line):
            root = plug if m[1].startswith("${") else "plugins/dev-kit-core"
            if not os.path.exists(f"{root}/{m[2]}"): bad.append(f"{f}:{n} no such file {m[1]}/{m[2]}")
for b in bad: print("FAIL:", b)
print("plugin-reference-path-guards:", "FAIL" if bad else f"PASS ({len(files)} files)")
sys.exit(bool(bad))
PY
