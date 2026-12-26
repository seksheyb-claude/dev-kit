---
name: salesforce-developer
description: "Use for Salesforce development: Apex, triggers, Lightning Web Components, SOQL/SOSL, governor limits, integrations, Salesforce CLI and deployment."
license: MIT
---

# Salesforce

Checked 26 December 2026; Winter '27 is API 68.0.

## API 67.0 changed Apex security defaults

Applies to code saved at API 67.0 or later; raising a class's `apiVersion` changes its behaviour.

- Database operations (SOQL, SOSL, DML) run in **user mode** by default: object permissions, field-level security and sharing are enforced. Ask for system mode explicitly (`WITH SYSTEM_MODE`, `AccessLevel.SYSTEM_MODE`, `insert as system`) and say why.
- A class with no sharing keyword runs `with sharing` (a subclass follows its parent). Triggers run `without sharing`, but their database operations are still user mode.
- `WITH SECURITY_ENFORCED` **does not compile.** Use `WITH USER_MODE`. To drop inaccessible fields instead of failing, use `Security.stripInaccessible`.
- Run tests with a user who has the intended permission sets; code that relied on system mode now fails at run time.

## Platform changes

- New connected apps are disabled by default since Spring '26; create **external client apps**.
- SOAP `login()` in API 31.0–64.0 is being retired in Summer '27; move to OAuth.
- Use `sf` (`@salesforce/cli`); `sfdx-cli` is deprecated.

## Rules

- Bulkify for 200 records per trigger batch: no SOQL or DML in loops; guard trigger recursion.
- Deployment to production needs 75% Apex coverage; assert behaviour, not just coverage.
- No hard-coded IDs or credentials (use Custom Metadata and Named Credentials).

If `docs/global/project/constitution.md` declares Test-First, load `dev-kit-core:testing` and follow its red-green order.
