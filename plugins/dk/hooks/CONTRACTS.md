# `dk` hooks — shared contracts

Every hook in this directory is written against the contracts below. **Nothing here may be
re-decided inside an individual hook** — a hook that invents its own queue format, kill-switch
name, or note type breaks the others silently, because hooks never see each other's output.

## The five invariants

1. **Self-scoping.** A hook is a no-op unless `.dk-state` exists in the session's `cwd`. dev-kit
   installs into repos that are not running the pipeline; those sessions must see nothing. The one
   exception is `dk-session-start-path.sh`: it runs everywhere, because `/dk:bootstrap:init` needs
   the scripts on `PATH` before `.dk-state` exists. It prints nothing.
2. **Never block.** No hook in this directory blocks a tool call. Any error — bad JSON, missing
   file, unreadable state — exits `0` silently. A hook that breaks a session is worse than a hook
   that does nothing.
3. **Kill switches are honored before any work.** `wiki: off` and `graphify: off` in `.dk-state`
   silence their respective hooks. Check the flag before reading anything else.
4. **Emit nothing unless there is something to say.** These fire on every matching tool call.
   Silence is the default and the common case; output is the exception.
5. **No code derived from external hook packages.** Notably not from `get-shit-done`'s hooks,
   which are pinned to `.planning/` internals dev-kit does not have. Design ideas are fine;
   copied implementations are not.

## Hook input

Common fields on stdin for every event:

```
session_id · prompt_id · transcript_path · cwd · permission_mode · effort.level
hook_event_name · agent_id (subagent only) · agent_type (subagent only)
```

Event-specific fields actually used here:

| Event | Fields |
|---|---|
| `SessionStart` | `source`: `startup` \| `resume` \| `clear` \| `compact` \| `fork` |
| `PreToolUse` | `tool_name`, `tool_input` |
| `PostToolUse` | `tool_name`, `tool_input`, `tool_use_id`, `tool_output`, `tool_output_is_error` |
| `Stop` | `last_assistant_message` |
| `PreCompact` | common only |

**There is no `context_window` field in any hook payload.** It reaches the `statusLine` command
only. `dk-context.js` bridges it; see that file's header.

## Hook output

To inject context, print one JSON object to stdout and exit `0`:

```json
{"hookSpecificOutput":{"hookEventName":"<event>","additionalContext":"<text>"}}
```

To stay silent, print nothing and exit `0`.

On `Stop`, `additionalContext` continues the conversation, so a hook that emits it needs a way to stop
asking. `PreCompact` has no `additionalContext`: its plain stdout becomes instructions for the
compaction summary.

## Shared helpers — use these, do not reimplement

`lib/dk-common.sh` (source it) and `lib/dk-common.js` (require it) implement the invariants
once. Both are smoke-tested. Reimplementing any of this inside a hook is how the five hooks
drift apart.

| Shell | Node | Does |
|---|---|---|
| `dk_read_stdin` | `readPayload(cb)` | Slurp + validate the payload. **Exits 0 on empty or unparseable input** — call it first |
| `dk_read_search_stdin` | — | `dk_read_stdin` for the pre-search hooks. Exits before spawning node on a Bash call that names no search tool |
| `dk_is_search` | — | True for `Glob`/`Grep`, and for a `Bash` command that searches files (see "What counts as a search") |
| `dk_guard` | `guard(data)` | Invariant 1 — exit unless `.dk-state` exists |
| `dk_flag_off <name>` | `flagOff(data, name)` | Invariant 3 — kill switch check |
| `dk_state <key>` | `stateKey(data, key)` | Read a `.dk-state` key; `-` reads as empty |
| `dk_json <a.b.c>` | *(use `data` directly)* | Read a payload field |
| `dk_root` | `root(data)` | Project root — payload `cwd`, falling back to `PWD` |
| `dk_emit <event> <text>` | `emit(event, text)` | Invariant 4 — emits nothing when text is empty |
| `dk_once <tag>` | `safeSessionId(data)` | Once-per-session marker, keyed on a sanitized session id |
| `dk_marker <tag>` | — | Path of that marker, for a hook that stores something in it |
| `dk_queue` | — | Path to the wiki queue |
| `dk_pending` | — | Queue entries still waiting, one per path |
| `dk_describe_pending` | — | Those entries as a list with type and scope |
| `dk_type_name`, `dk_scope_for_path` | — | Note type names, and a path's `scope` |
| `dk_vault` | — | The vault directory, or nothing when it has no notes |

## The vault

`wiki/` at the project root holds one short Markdown note per artifact, with the reasoning the
artifact leaves out. It is plain Markdown, committed to git, and opens in Obsidian. These rules are
the same in every project. Vaults made with `claude-obsidian` still open; their other pages are left alone.

| Piece | Does |
|---|---|
| `dev-kit-core:vault-save` | Writes or updates notes |
| `dev-kit-core:vault-query` | Finds notes; `dev-kit-core`'s `references/vault-recall.md` says when to |
| `dk-vault.mjs init` | Creates `wiki/index.md` when there is no vault |
| `dk-vault.mjs check` | Checks every DevKit note, or the ones named |
| `dk-vault.mjs saved <note...>` | Checks the named notes and clears the queue entries they cover |
| `dk-vault.mjs skip <artifact...>` | Clears the entries for artifacts that hold no reasoning worth keeping |

A DevKit note is a file in `wiki/` whose `type` is a number. `wiki/index.md` is not a note, so a vault
holding only that file counts as empty.

## The wiki queue

**Path:** `.claude/dk-wiki-pending` (project-local, gitignored)

**Format:** tab-separated, one entry per line, appended by `dk-post-write-wiki-queue.sh`.

```
<iso8601>\t<type>\t<path>
2026-07-28T14:02:11Z	1	docs/global/architecture/adr/0004-session-store.md
```

Readers use `dk_pending`, which keeps the newest entry per path. An entry goes through these steps:

1. **Queued** when an artifact in the path table is written, whether or not `wiki/` exists.
2. **Asked for** once per session by `dk-stop-wiki-drain.sh` at `Stop`. Asked entries are recorded in
   the session marker `dk-wiki-asked-<session>`. A later edit has a new timestamp, so it is asked for
   again.
3. **Kept through compaction:** at `PreCompact` the drain asks the summary to keep the reasoning.
4. **Asked for again** by `dk-session-start-orient.sh` in a new or compacted session, if still unsaved.
5. **Cleared** when a note names the path in `source` and passes the check. This runs from
   `dk-post-write-wiki-queue.sh` when the note is written with Write or Edit, and from
   `dk-vault.mjs saved` in every case.
6. **Skipped** by `dk-vault.mjs skip` when the artifact needs no note. A later edit queues it again.
   Nothing else clears an entry.

A cleared line is overwritten with spaces in place, because rewriting the file could lose an entry that
another session is appending. Readers skip blank lines.

## The six note types

The vault holds only what no other surface keeps.

| Type | Name | What the note captures |
|---|---|---|
| 1 | Decision + rejected alternatives | The chosen option, and the discarded ones with why they lost |
| 2 | Post-mortem | The root-cause diagnosis; the fix itself is in git |
| 3 | Constraint + how it was learned | The incident behind a one-line constraint in `CLAUDE.md` |
| 4 | Domain knowledge | Market, user, competitive and regulatory facts |
| 5 | Milestone retrospect | What a milestone shipped and why |
| 6 | Dismissed finding | A review finding rejected as a false positive, with the reason |

### Path → type

Derived from `templates/SITEMAP.md`. A write whose path matches nothing here is **not queued**.

| Type | Path patterns (relative to repo root) |
|---|---|
| 1 | `docs/global/architecture/adr/*.md` · `docs/global/architecture/SDD.md` · `docs/global/architecture/ARCHITECTURE.md` · `docs/global/architecture/cloud-design.md` · `docs/global/project/constitution.md` · `docs/global/design/DESIGN.md` |
| 2 | `docs/state/debug/**/*.md` · `docs/global/ops/postmortems/*.md` |
| 3 | `CLAUDE.md` *(only when the diff touches the Project Constraints section)* |
| 4 | `docs/milestones/*/research/*.md` · `docs/global/requirements/PRD.md` (retired path, still queued for older projects) |
| 5 | `docs/milestones/*/RETROSPECTIVE.md` |
| 6 | `docs/milestones/*/phases/*/reviews/round-*/findings.md` · `docs/milestones/*/phases/*/reviews/REVIEW.md` |

Not queued: `docs/state/debug/knowledge-base.md`, which the bug's own session file covers; `*-PLAN.md`, whose decisions surface in the SDD and ADRs, and `specs/*/spec.md`, which
`RETROSPECTIVE.md` covers.

**Volume budget: 10–20 notes per milestone.** If a milestone produces far more, tighten the table.

## Step → types needed

Used by `dk-session-start-orient.sh` to scope its query nudge. Parse the command name out of `.dk-state`'s
`next:` line and look it up here. No match → emit no query nudge.

| Command prefix | Types |
|---|---|
| `arch:design`, `arch:gate` | 1, 3 |
| `plan:write`, `plan:review`, `plan:gate` | 1, 3 |
| `debug:run` | 2, 3 |
| `discover:research`, `discover:map` | 4 |
| `requirements:brainstorm`, `requirements:specify`, `requirements:market` | 4, 5 |
| `review:cycle`, `review:once` | 6 |
| `close:retro`, `close:milestone` | 1, 2, 3, 4, 5, 6 |
| anything else | *(none — stay silent)* |

## The read path

| Hook | Moment |
|---|---|
| `dk-session-start-orient.sh` §b | SessionStart, when the next step appears in the table above |
| `dk-pre-search-wiki-hint.sh` | The first codebase search of a session |

Both name `dev-kit-core:vault-query`, and both are silent when the vault is missing or empty.

### What counts as a search

Both pre-search hooks (this one and `dk-pre-search-graph-hint.sh`) match `Glob|Grep|Bash`.
Current Claude Code leaves `Glob` and `Grep` out of the default tool set on macOS, Linux and WSL
and searches through `Bash`; Windows still has both.

A `Bash` command counts when `grep`, `rg`, `find`, `ag`, `ack`, `fd` or `git grep` starts a
pipeline, or runs through `xargs`. A command that only filters another's output
(`npm test | grep FAIL`) does not count, nor does one that only mentions a search tool in quotes
or a heredoc. A call that does not count prints nothing and leaves the once-per-session marker
unused. The detection lives once, in `dk_is_search`.

## Note frontmatter

```yaml
type: 1              # 1-6, from the table above
scope: v2/phase-03   # see the three shapes below
status: active       # or `superseded-by [[note-name]]`
source: docs/milestones/v2/phases/03-auth/reviews/REVIEW.md   # or a list of paths
```

**`scope` comes from the artifact's path, not from `.dk-state`**, whose `phase` is empty in the stages
where types 1, 4 and 5 are written.

| Artifact path | `scope` |
|---|---|
| `docs/milestones/<M>/phases/<NN>-<slug>/**` | `<M>/phase-<NN>` |
| `docs/milestones/<M>/**` (not under `phases/`) | `<M>` |
| anything else | `project` |

**`source` is the artifact's path from the project root when the note was written.** It is not updated
when the file is archived. The check accepts a missing source that git history knows, and a debug
session that moved into `resolved/`; it rejects one git has never seen. In a shallow clone it
reports such a source as unverified. Notes without `source` predate the field: the whole-vault check
accepts them, and saving one requires it.

## Phase measurements

`scripts/dk-measure.mjs` keeps `docs/state/baselines/phase-metrics.jsonl`, one JSON line per phase,
committed with the project. `dk-measure.mjs phase <M> <NN>` adds the line or replaces it.

| Field | Meaning |
|---|---|
| `milestone`, `phase` | ids; `phase` as the folder writes it |
| `risk` | the phase's `**Risk:**` line in `ROADMAP.md` |
| `graph` | `on` or `off`; kept from the first record |
| `started`, `ended`, `elapsed_min` | first and last transcript event of the phase, and the wall clock between them |
| `active_min` | the same, without pauses longer than 10 minutes |
| `tokens` | `input`, `output`, `cache_read`, `cache_write`; each message id counted once |
| `agents` | subagents started; each counts whole in the phase that was current at its first reply |
| `files_before_first_edit` | see below |
| `p0`, `p1`, `review_rounds` | from `reviews/round-*/`; a defect class seen in two rounds counts once |
| `gaps_first_verification` | gaps in the first `VERIFICATION.md`, from git, the file or the transcript |
| `notes` | why a field is `null` |

**`null` means not measured, never zero.** The transcript fields are `null` when no local transcript
shows the phase, or when the phase folder's first commit is older than what the transcripts show,
as happens in a new cloud session. Only numbers from a transcript are stored.

**Bounds of a phase.** No start mark is kept; the transcripts of this project are read afterwards. An
event claims the phase when it writes into the phase folder, dispatches an agent naming it, is a
`dk:` step command or `.dk-state` write with its number, or calls `dk-measure.mjs phase` or `graph`
for it. Reading claims nothing. In each session a stretch runs from the prompt that led to the first
claim to the end of the turn holding the last one, and a claim for other work (another phase, or a
milestone command) ends it. Unrelated chat between two claims is counted.

**Opening a file** is a `Read`, or a shell command that prints it (`cat`, `head`, `tail`, `sed`, `nl`,
`less`, `more`, `awk`, `bat`), for a file inside the project. A search (`Grep`, `Glob`, `grep`, `rg`,
`find`) is not opening. Each file counts once. The first edit is the first `Write`, `Edit` or shell
write to a file outside `docs/`, `.claude/`, `wiki/` and `.dk-state`, by any agent.

**Graph setting.** `dk-measure.mjs graph <M> <NN>` prints `on` or `off` from the `graph:` line of
`docs/milestones/<M>/OPTIONS.md`; `compare` turns it on for the 1st, 3rd, 5th phase of the roadmap.
A missing file or line is `off`, and `graphify: off` in `.dk-state` wins. The graph search hint is
silent when this prints `off`, except in a milestone with no `OPTIONS.md`.

## The statusline is opt-in, and not shipped by this plugin

A plugin's `settings.json` supports only the `agent` and `subagentStatusLine` keys — **a plugin
cannot declare the main `statusLine`.** So `dk-context.js --statusline` ships here but is not
wired here.

This is why `--monitor` has a transcript fallback rather than treating the bridge file as
required: until an operator opts in, the fallback *is* the path, and the monitor still works.
Wiring the statusline upgrades it from an estimate to the authoritative number, since
`context_window` reaches the statusLine command and nothing else.

`/dk:bootstrap:init` wires it: it copies `dk-context.js` + `lib/dk-common.js` into `.claude/hooks/`
and writes this into the scaffolded `.claude/settings.json`:

```json
{
  "statusLine": {
    "type": "command",
    "command": "node .claude/hooks/dk-context.js --statusline"
  }
}
```

The copy is deliberate. `${CLAUDE_PLUGIN_ROOT}` does not resolve outside plugin-scoped config, and
the plugin's install directory is replaced on every update — pointing a `statusLine` at it would go
stale silently. Re-run `bootstrap:init` after a plugin update to refresh the copy.

**Verify the path form on first run.** Whether a `statusLine` command resolves a project-relative
path has not been confirmed against a live session; if the bar comes up blank, switch to an absolute
path. This is a ten-second check that could not be made from inside the repo.

### Why the statusline is worth wiring, not just nice to have

Measured across 8 real sessions, the transcript reconstruction matched the authoritative number
**exactly** in 7. The eighth read 67% authoritative against 14% reconstructed: that session ran
`claude-opus-5` — the same model id as the 1M sessions — against a **200k** window.

The fraction has two halves, and only one is recoverable without a statusline:

| | Numerator (tokens used) | Denominator (window) |
|---|---|---|
| Transcript | **exact** | **absent** — no `context_window`, `total_tokens` or equivalent appears anywhere in the JSONL |
| Statusline | exact | `context_window.total_tokens` |

So the window can only be guessed, and guessing from the model id fails in the dangerous
direction — silent under-reporting at 68% used. `dk-context.js` therefore defaults its fallback
to the *smaller* window and revises upward only on evidence (observed tokens exceeding it), which
over-warns rather than under-warns. Wiring the statusline replaces the guess with the real value.

## Naming convention

`dk-<phase>-<trigger>-<action>.<ext>` — phase is `session` \| `pre` \| `post`; trigger is the
**semantic** event, not the raw matcher (`search`, not `glob-grep`; `merge`, not `bash`). Raw
matchers churn when tools are added; the thing being watched does not. Filenames sort into
lifecycle order.

`dk-context.js` is the one deliberate exception: it is dual-trigger (`statusLine` **and**
`PostToolUse`), so it is named by subject.

## Testing

No hook here can be exercised without a live session, so each ships a test that pipes a synthetic
payload to stdin and asserts stdout plus exit code. Every test must cover, at minimum:

1. No `.dk-state` present → no output, exit 0
2. Kill switch set → no output, exit 0
3. Malformed JSON on stdin → no output, exit 0
4. The happy path → expected `additionalContext`, exit 0
