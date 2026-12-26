---
name: docs-update
description: Update a project's documentation to match the code, then check the claims against it. By default covers what a branch's diff made wrong or incomplete, including public API docs, while the PR is open. Can also write a full documentation set for a feature or project from nothing, or edit one text for AI writing patterns. Use when asked to "update the docs", "sync documentation", "document this", "write docs", "generate documentation", "humanize this" or "edit before publishing".
---

# Docs update

Make the documentation true and complete for the reader, then prove it against the code.

| Mode | When | What to do |
|---|---|---|
| **Update** (default) | A branch or PR changed the code | This file |
| **Full set** | The user asks for documentation that does not exist yet, for a feature, module or project | [full-set.md](references/full-set.md), then steps 3 to 5 here |
| **Text edit** | The user hands over a text to clean up before publishing | [prose-check.md](references/prose-check.md) only |

## 1. Find what the diff affects

Find the base branch from the open PR or MR (`gh pr view --json baseRefName`, `glab mr view -F json`; in a cloud
session, where `gh pr` is refused, `${CLAUDE_PLUGIN_ROOT}/references/github-rest.md` has the calls for this and for
the PR body in step 4),
else the remote's default branch. On the base branch itself, stop: there is no diff to work from. Then
read `git diff <base>...HEAD`, its commit list, and the pages that describe what changed.

Work from the diff. Open other source only to settle a claim, not to read the project.

Look in the root docs (README, CONTRIBUTING, CLAUDE.md, CHANGELOG), `docs/global/`, any docs site, and
API specs. Dated records stay as written: ADRs, milestone and phase documents, earlier changelog
entries.

List two things:
- **Wrong:** statements the diff made false, such as commands, paths, flags, defaults, counts, examples,
  setup steps and diagrams.
- **Missing:** public surface the diff added or changed that no page covers, such as commands, flags,
  config keys, environment variables, endpoints, events and exported functions.

If both lists are empty, say so, change nothing, and go to step 4.

## 2. Update

- Fix wrong statements with small edits to the existing text. Read the whole page first.
- For missing surface, add a reference entry in the page where a reader would look: what it does, type,
  default, limits, one example that runs. Add a how-to when it gives the user a new task. Write a
  tutorial or an explanation only when asked. When a "why" is needed, take it from the ADR or `SDD.md`
  rather than reconstructing it.
- **Public API docs** are part of this pass: docstrings for changed public functions and classes, and
  OpenAPI or AsyncAPI entries for changed endpoints and events. Use the project's format: the
  constitution's `### Documentation Standard`, else the style of the surrounding code, else the
  language's convention. In source files change comments only, and run the build or type check after.
- **On a `milestone/*` branch** the final gate has already passed, and a change to any other file makes it
  stale. Change only what `review-coverage.mjs` exempts: `docs/`, the root `CLAUDE.md`, and README, CHANGELOG
  and CONTRIBUTING files. List docstrings, API specs and other pages that need a change under `Open:`, and
  add them to `docs/global/requirements/TODOS.md`.
- **Changelog:** keep every entry. You may reword the newest one so that it says what users can now do.
  If an entry looks wrong or incomplete, ask.
- Leave the version alone; `ship` sets it. If the branch changes more than the changelog entry covers,
  say so.
- Every new page is linked from the README, `CLAUDE.md` or the docs index.
- Apply [prose-check.md](references/prose-check.md), documentation profile, to the text you wrote. Do
  not restyle text the diff did not touch.

**Ask first** before you change project positioning, a design rationale or a security statement, remove
a section, or rewrite most of a page. Recommend one option and offer to leave the text as it is. If
nobody can answer, leave it and list it in the PR.

## 3. Check the claims

One check, after the last edit. It covers every page you changed or created.

- **One or two pages:** check them yourself. Look up every path, command, flag, endpoint, function,
  default and dependency in the code, and run the examples that are safe to run.
- **Three or more:** start one `dev-kit-core:doc-verifier` agent per page, all in one message. Give each a
  `<verify_assignment>` block with its `doc_path`. Results land in `docs/state/tmp/`, named after the
  file only, so give pages that share a file name separate output directories.

Read the results. Fix each failed claim and look that claim up again; a second full pass is not needed.
A claim marked unverifiable or skipped goes in the report. An agent that returned nothing, or left no
result file, checked nothing: run it again, or list its page as unchecked.

If the code looks wrong and the page right, do not change either. Report it.

## 4. Commit and record

Stage pages by name. Look through the staged text for real credentials in example configuration;
placeholders are fine. Commit as `docs: <what changed>` and push to the PR's branch. If nothing changed,
do not commit.

Then write one `## Documentation` section in the PR or MR body, replacing an earlier one:

```
## Documentation
Docs checked at <full commit id of the branch head after the push>
- <page>: <what changed>
Open: <failed, unverifiable or unchecked claims, decisions left to you, gaps; or "none">
```

The merge step compares that commit with the PR's head, so write it even when no page changed, and only
after the check in step 3 has finished. If there is no PR, put the same lines in your report.

## 5. Report

Say what changed, page by page, in specific terms: "README: added `--dry-run` to the flags table", not
"updated README". Then the counts from the check (passed, failed and fixed, unverifiable, skipped), and
what needs the user.
