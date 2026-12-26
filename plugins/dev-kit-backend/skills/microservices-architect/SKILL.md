---
name: microservices-architect
description: Use when deciding service boundaries or splitting a monolith, or designing communication, data consistency and resilience between services — sagas, events, outbox, event sourcing, CQRS.
license: MIT
---

# Microservices Architect

The outcome is a design the team can operate. Say first whether a modular monolith would meet the need; split a service out for independent deployment, scaling or ownership.

Deliver:

- Service boundary diagram with bounded contexts — invoke the `diagram` skill via the Skill tool and follow its guidance for authoring, rendering, and file placement; this skill is responsible for which services, bounded contexts, and integration points the diagram must show
- For each integration point: sync or async, the contract, and what happens when the other side is slow or down
- Data ownership: one writer per piece of data, and where the design accepts eventual consistency

## Traps

- Writing to the database and publishing an event are two writes; one can fail. Use a transactional outbox or change data capture.
- Delivery is at least once in practice, so every consumer is safe to run twice. Order holds only within a partition or group key.
- Retries at several layers multiply. Retry at one layer, with a budget, backoff and jitter, and only operations that are safe to repeat.
- A circuit breaker without a timeout on each call never sees the slow failures.
- A liveness probe that checks a dependency restarts healthy pods when that dependency fails. Check dependencies in readiness, with care: a shared one can take every replica out at once.
- Saga steps are visible to others before the saga finishes, and a compensation can fail. Persist saga state and retry compensations.
- An event is a public contract: change it additively, or publish a new type.
