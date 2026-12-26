---
name: symfony-specialist
description: Use when the task involves Symfony PHP applications — Symfony 6/7/8, Doctrine ORM, API Platform, Messenger async processing, Mercure, Twig, security Voters, FrankenPHP, entity design, DQL, JWT auth, bundle development, PHP 8 attributes.
---

# Symfony Specialist

The outcome is code that fits the Symfony and Doctrine versions the project has installed, and its existing conventions.

## Versions

Read `composer.lock` for Symfony, Doctrine and PHP before recommending a pattern or package. For support dates, read [symfony.com/releases](https://symfony.com/releases) rather than memory. At the end of 2026:

| Branch | State | PHP |
|---|---|---|
| 8.2 | current stable | 8.4+ |
| 8.1 | bug and security fixes end January 2027 | 8.4+ |
| 8.0 | out of support; advise an upgrade | 8.4+ |
| 7.4 LTS | the long-support choice, fixes to 2028, security to 2029 | 8.2+ |
| 6.4 LTS | security fixes only, to November 2027 | 8.1+ |

Do not use a feature newer than the installed version. `#[MapRequestPayload]` and `#[MapQueryParameter]` need 6.3, and the ObjectMapper component needs 7.3.

## Conventions

- Match the project's front-end pipeline (AssetMapper or Webpack Encore); do not switch it in passing.
- Authorisation goes in Voters and `#[IsGranted]`, not inline checks in controllers.
- Schema changes are Doctrine migrations; read the generated SQL before applying it.
- Messenger handlers are safe to run twice, and every transport has a retry strategy and a failure transport.
- Run `composer audit` when dependencies change.
