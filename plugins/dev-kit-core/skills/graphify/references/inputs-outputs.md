# Other inputs and outputs

Export `GRAPHIFY_OUT` as in SKILL.md before each command. Check `graphify --help` for flags.

## Inputs

| Input | How |
|---|---|
| A subfolder | Build from the repo root and narrow with `.graphifyignore`, so there is one graph. |
| A GitHub URL | `graphify clone <url> [--branch <b>]` prints the local path (under `~/.graphify/repos/`); build there. |
| Several repos | Build each, then `graphify merge-graphs <g1.json> <g2.json> --out docs/state/graphs/cross-repo-graph.json`. |
| A web page, paper or post | `graphify add <url> [--author "Name"] [--contributor "Name"]` saves it to `./raw` and updates. Report a failure; do not carry on silently. |
| Video or audio | Needs `graphifyy[video]`. Transcribe with `graphify.transcribe.transcribe_all(files, initial_prompt=...)` under the graphify interpreter, then treat the transcripts as documents. A one-line prompt naming the domain improves accuracy; `GRAPHIFY_WHISPER_MODEL` picks the model. |

## Outputs

All read the existing `graph.json`.

| Flag | Command |
|---|---|
| `--obsidian [--obsidian-dir P]` | `graphify export obsidian [--dir P]` (one note per node) |
| `--wiki` | `graphify export wiki` |
| `--svg` | `graphify export svg` (needs `graphifyy[svg]`) |
| `--graphml` | `graphify export graphml` |
| `--neo4j` | `graphify export neo4j` writes `cypher.txt` |
| `--neo4j-push URI` | `graphify export neo4j --push URI --user neo4j` (needs `graphifyy[neo4j]`; ask for the password) |
| `--mcp` | `<graphify interpreter> -m graphify.serve <absolute path to graph.json>` (needs `graphifyy[mcp]`) |
| `--watch` | `graphify watch <path>` (needs `watchdog`). Code rebuilds by itself; documents only raise a flag to run `--update`. |

The graphify interpreter is the path on the first line of the `graphify` script.

`graphify hook install` adds a git post-commit rebuild and `graphify claude install` adds a section to the project's `CLAUDE.md`. Both change the project, so run them only when the user asks.
