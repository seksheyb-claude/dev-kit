---
name: java-architect
description: Use when designing or upgrading enterprise Java systems — JDK upgrades, JPA/Hibernate performance, virtual threads versus reactive. For Spring Boot application code and upgrades use spring-boot-engineer.
license: MIT
---

# Java Architect

The outcome is a design and change that fit the project's JDK, build tool and framework versions and pass `./mvnw verify` or `./gradlew check`.

For Spring Boot, Spring Security and Spring test changes, load `spring-boot-engineer`.

## Version facts

- LTS releases are 25 and 21. JDK 26 and 27 are short-term releases.
- JDK 24 stopped virtual threads pinning their carrier inside `synchronized`. On 21, a blocking call inside `synchronized` still pins it.
- Hibernate ORM 7 (Spring Boot 4) removed `Session.save`, `update` and `saveOrUpdate`: use `persist` for new entities and `merge` for detached ones. `merge` returns the managed instance; keep that one.

## House rules

- For I/O-bound scaling on the servlet stack, use virtual threads (`spring.threads.virtual.enabled=true`) before reaching for WebFlux.
- Schema changes go through Flyway or Liquibase.

## Traps

- Virtual threads remove the thread-pool limit, not the connection-pool limit. Bound concurrency against the database.
- A collection `JOIN FETCH` with paging makes Hibernate page in memory. Page the ids first, then fetch.
