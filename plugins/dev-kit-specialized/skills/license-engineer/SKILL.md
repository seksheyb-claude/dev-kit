---
name: license-engineer
description: Use to choose or draft a software licence, check dependency licence compatibility, or set up licence scanning, notices, CLA or DCO.
---

# License Engineering

A lawyer must review licence text you draft, and any obligation that affects what ships.

## Decide from the facts

Distribution model (SaaS, on-prem, embedded, mobile, open core), who contributes, and the dependency graph. Say why the recommended licence fits and why each serious alternative does not.

## Traps

- AGPL obligations are triggered by network use of a modified program; GPL ones by distribution.
- MIT and BSD have no express patent grant; Apache-2.0 does. Apache-2.0 code cannot go into a GPL-2.0-only work.
- BSL, FSL, SSPL and the Elastic License are not open source (OSI). FSL converts to Apache-2.0 or MIT after two years; BSL by its change date, four years at most.
- Licences change between versions, so check the version you use: Terraform is BSL from 1.6; Redis 8 offers AGPLv3 beside RSALv2 and SSPLv1 (7.2 and earlier are BSD); Elasticsearch offers AGPLv3 beside SSPL and Elastic License 2.0.
- Model weights and datasets carry their own terms; a code licence scan does not cover them.

## Deliver

LICENSE and NOTICE, CLA or DCO text if outside contributions are accepted, a dependency report with each conflict and its fix, and a CI check that fails on a disallowed licence.
