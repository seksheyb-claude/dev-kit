---
name: code-documenter
description: Use when adding docstrings or JSDoc to code, creating or validating API documentation (OpenAPI, AsyncAPI), setting up a documentation site, or writing tutorials and user guides.
license: MIT
metadata:
  version: "1.1.0"
  domain: quality
  triggers: documentation, docstrings, OpenAPI, Swagger, JSDoc, comments, API docs, tutorials, user guides, doc site
  role: specialist
  scope: implementation
  output-format: code
  related-skills: spec-miner, fullstack-guardian
---

# Code Documenter

The outcome is documentation that matches the code, in the format this project already uses, with examples that run.

## Format and exclusions

Resolve the docstring format in this order and stop at the first tier that answers. Never stop to ask which format to use; an unattended run resolves it the same way.

**Tier 1 — Project constitution.** Read `docs/global/project/constitution.md`: the `### Documentation Standard` slot first, else any documentation rule elsewhere in the file. A standard found here governs. It is silent when the file is absent or an unfilled template, the slot still holds `[DOCUMENTATION_STANDARD]`, or it says nothing about documentation. That is not fatal.

**Tier 2 — Existing convention.** Explicit style configuration (`setup.cfg`, `pyproject.toml`, `docs/conf.py`, `.jsdoc.json`, `typedoc.json`), else a sample of up to 20 documented items from real source files across directories. Take the clear majority style; a tie is silent.

**Tier 3 — Language-conventional default.** Google style for Python, JSDoc for JavaScript and TypeScript.

Exclusions: the constitution's globs, else vendored, generated, build-output, test-fixture and migration paths, and whatever the ignore files exclude.

## Check

Run the examples you wrote before reporting: `pytest --doctest-modules` or `python -m doctest`, `tsc --noEmit`, `npx @redocly/cli lint openapi.yaml`. Fix what fails.

## Report

For a docstring or API pass, report: the format and the tier that resolved it (with the sample size for Tier 2), coverage before and after, files changed, what is still undocumented, and any check that could not run.
