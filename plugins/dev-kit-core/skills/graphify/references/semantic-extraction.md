# Document pass (semantic extraction)

`graphify update` reads code and headings. This pass adds the concepts, reasons and links that only a reader finds in documents, papers and images. It costs tokens. Run it after `graphify update .`, from the repo root, with `GRAPHIFY_OUT` exported in each call.

## B0. Find what needs reading

```bash
export GRAPHIFY_OUT="$PWD/docs/state/graphs"
PY=$(head -1 "$(command -v graphify)" | sed 's/^#!//')
"$PY" - <<'PY'
import graphify, pathlib, shutil
from graphify.detect import detect
out = pathlib.Path('docs/state/graphs')
files = detect(pathlib.Path('.'))['files']
(out / '.graphify_content.txt').write_text('\n'.join(f for k in ('document', 'paper', 'image') for f in files.get(k, [])))
if files.get('video'):
    print(len(files['video']), 'video/audio file(s): not read; see inputs-outputs.md')
spec = pathlib.Path(graphify.__file__).parent / 'skills/claude/references/extraction-spec.md'
shutil.copy(spec, out / '.graphify_extraction_spec.md')
PY
rm -f docs/state/graphs/.graphify_{chunk_*,cached,new,semantic}.json
graphify cache-check docs/state/graphs/.graphify_content.txt --root . --prompt-file docs/state/graphs/.graphify_extraction_spec.md
```

Add `--deep` to `cache-check` for `--mode deep`. The leftover removal matters: the merge below takes every chunk file it finds.

If more than 200 files or 2,000,000 words need reading, show the top folders and ask which to include; exclusions go in `.graphifyignore`. If `.graphify_uncached.txt` is empty, go to B3.

## B1. Split into chunks

Split `.graphify_uncached.txt` into chunks of at most 20-25 files and about 6,000 lines. A file over 2,000 lines and each image get a chunk of their own. Keep files from one folder together, so links between them are found.

## B2. Dispatch

Each chunk's prompt is this, with the values filled in:

```
Read docs/state/graphs/.graphify_extraction_spec.md and carry out the prompt inside its code block, with
FILE_LIST = <the absolute paths, one per line>
CHUNK_NUM = <NN>    TOTAL_CHUNKS = <total>    DEEP_MODE = <true|false>
CHUNK_PATH = <absolute repo root>/docs/state/graphs/.graphify_chunk_<NN>.json
Write the JSON to CHUNK_PATH.
```

| Chunks | Route |
|---|---|
| 1 | one `Agent` call |
| 2 or more | the workflow script |

The subagent type is always `general-purpose`. `Explore` is read-only, so its chunk file is silently never written.

Model and effort: agent defaults, adjusted for this phase's risk per ${CLAUDE_PLUGIN_ROOT}/references/model-routing.md.

For the workflow, add a last line to each prompt: `Then return the receipt {chunk, chunkFile, filesProcessed, nodes, edges}.` Run `dev-kit-core-root` and put its output in place of `<dev-kit-core>`:

```
Workflow({
  scriptPath: "<dev-kit-core>/references/workflows/graphify-extract.workflow.mjs",
  args: {
    chunks: [ { chunkNum: 1, chunkFile: "docs/state/graphs/.graphify_chunk_01.json", prompt: "..." }, ... ],
    deepMode: false   // log line only; the prompts carry the mode
  }
})
```

It returns `{ dispatched, returned, failedChunks, aborted, tokenUsage }`. A dead run resumes with `resumeFromRunId`. The receipts are claims: check the files on disk in B3.

## B3. Check, merge and cache

A chunk counts only if its file exists and holds `nodes` and `edges`. Name each missing or invalid one. If more than half failed, or the workflow returned `aborted: true`, stop: do not merge or cache, because a cached bad chunk affects every later run. Re-dispatch the failed ones.

```bash
export GRAPHIFY_OUT="$PWD/docs/state/graphs"
PY=$(head -1 "$(command -v graphify)" | sed 's/^#!//')
O=docs/state/graphs
ls "$O"/.graphify_chunk_*.json >/dev/null 2>&1 && graphify merge-chunks "$O/.graphify_chunk_*.json" --out $O/.graphify_new.json
graphify merge-semantic --cached $O/.graphify_cached.json --new $O/.graphify_new.json --out $O/.graphify_semantic.json
"$PY" - <<'PY'
import json, pathlib
from graphify.build import build_merge
from graphify.cache import drop_unreported_chunk_sources, save_semantic_cache
from graphify.cluster import cluster
from graphify.export import to_json
out = pathlib.Path('docs/state/graphs')
load = lambda n: json.loads((out / n).read_text()) if (out / n).exists() else {'nodes': [], 'edges': [], 'hyperedges': []}
# A file a subagent did not open, or read only partly, must be retried next run.
partial = []
for c in sorted(out.glob('.graphify_chunk_*.json')):
    for src, lines in (json.loads(c.read_text()).get('coverage') or {}).items():
        p = pathlib.Path(src)
        if p.is_file() and p.suffix in ('.md', '.mdx', '.txt', '.rst') and int(lines) < len(p.read_text(errors='replace').splitlines()):
            partial.append(src)
unread, _ = drop_unreported_chunk_sources(out, pathlib.Path('.'))
if partial or unread:
    print('Partly read or unread, retried next run:', sorted(set(partial + unread)))
sem = load('.graphify_semantic.json')
for item in sem['nodes'] + sem['edges']:
    item.setdefault('_origin', 'semantic')  # without this a later `graphify update` can delete it as code
G = build_merge([sem], graph_path=str(out / 'graph.json'), root='.')
if not to_json(G, cluster(G), str(out / 'graph.json')):
    raise SystemExit('graph.json not written: the merge would have shrunk it')
new = load('.graphify_new.json')
save_semantic_cache(new['nodes'], new['edges'], new['hyperedges'], root='.',
                    allowed_source_files=(out / '.graphify_uncached.txt').read_text().splitlines(),
                    partial_source_files=partial + unread,
                    prompt_file=out / '.graphify_extraction_spec.md')
PY
graphify cluster-only .
rm -f $O/.graphify_{chunk_*,cached,new,semantic}.json
```

For `--mode deep`, also pass `mode='deep'` to `save_semantic_cache`.
