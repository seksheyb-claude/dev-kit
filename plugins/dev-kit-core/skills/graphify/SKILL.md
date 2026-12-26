---
name: graphify
description: "Builds, updates and queries the code graph in docs/state/graphs/ with graphify. Use when the graph is on for this phase, when the user types /graphify or asks for a graph of a codebase or document folder, or for a how-is-this-connected question (callers, dependencies, hubs, paths) when docs/state/graphs/graph.json exists."
trigger: /graphify
---

# /graphify

The outcome is a graph of the project in `docs/state/graphs/` that answers structural questions, with every edge marked **EXTRACTED** (explicit in the source), **INFERRED** (a reasonable guess) or **AMBIGUOUS** (uncertain, kept for review).

| File | What it is |
|---|---|
| `graph.json` | the graph that every query reads |
| `GRAPH_REPORT.md` | hubs, clusters, surprising connections, suggested questions, the commit it was built from |
| `graph.html` | interactive view; skipped above 5,000 nodes |

The program is `graphify` (PyPI package `graphifyy`, two y's). These commands were checked against version 0.9; `graphify --help` is the authority.

```bash
command -v graphify || uv tool install graphifyy || pip install graphifyy
```

It writes to `graphify-out/` unless told otherwise, and shell state does not carry between calls. So start every Bash call that runs graphify with this line, from the repo root:

```bash
export GRAPHIFY_OUT="$PWD/docs/state/graphs"
```

Never build or update inside a git worktree. Each track of a wave has its own, so wait until the wave is merged.

## Build or update

A full build and `--update` are the same run: unchanged files come from the cache.

1. **Code and document structure** (no model, no key, no cost):
   ```bash
   graphify update .
   ```
   It keeps what an earlier document pass added and drops deleted code. If it refuses to write a smaller graph after a deliberate deletion, add `--force`.
2. **Meaning in documents, papers and images.** Run this when the repo has them, following `references/semantic-extraction.md`. A code-only repo skips it.
3. If `docs/state/graphs/.gitignore` is missing, create it with these lines, so that only the graph and report are committed:
   ```
   cache/
   memory/
   .graphify_*
   ????-??-??/
   ```

Report the node, edge and cluster counts, whether the document pass ran and what failed in it, and then the report's god nodes, surprising connections and suggested questions. Not the whole report.

To build from a subfolder, a repo URL or several repos, or to add a URL, export, watch or serve the graph, open `references/inputs-outputs.md`. For `--intel` (stack, API and dependency files), open `references/intel.md`.

## Flags

| `/graphify` argument | Effect |
|---|---|
| `<path>` | what to scan; default `.`, without asking |
| `--update` | steps 1 to 3 on the existing graph |
| `--mode deep` | more INFERRED edges in the document pass |
| `--cluster-only` | `graphify cluster-only .` |
| `--no-viz` | `graphify cluster-only . --no-viz` after the build |
| `query`, `path`, `explain` | see below; no rebuild |

## Query

Answer from the existing graph. If there is none, say so and offer to build one.

```bash
graphify query "<question>"          # broad: how a feature spans files
graphify query "<question>" --dfs    # follow one chain; --budget N caps the output (default 2000)
graphify path "A" "B"                # how two things connect
graphify explain "NodeName"          # one node and its neighbours
graphify callers NAME                # also: def, callees, chain FROM TO, importers, tests, outline FILE
graphify affected "NAME"             # what a change to it can reach
```

Exit 3 means the name is ambiguous (candidates are listed) and 4 means nothing matched. `query` matches words against node names, so rephrase with names from the report before concluding there is nothing.

- Claim only what the output shows, and cite its `file:line`.
- An INFERRED or AMBIGUOUS edge is a lead. Read the source before relying on it, and label it when you pass it on.
- The graph under-reports call sites. `callers` cross-checks with `rg` and lists what it missed; for other commands, confirm with a search before saying something has no users.
- If code changed since the commit in `GRAPH_REPORT.md`, update first or say the graph is stale.
