---
name: spring-boot-engineer
description: Use for Java and Spring Boot — building, testing or upgrading an application, Spring Security, JPA and Hibernate performance, WebFlux, Spring Cloud, JDK upgrades, virtual threads, the move to Boot 4.
license: MIT
---

# Spring Boot Engineer

The outcome is code that fits the project's Spring Boot version and passes `./mvnw test` or `./gradlew test`.

If this project's constitution (`docs/global/project/constitution.md`) declares a Test-First/TDD principle, load `dev-kit-core:testing` and follow its red-green order: the failing test for a unit comes before its implementation.

## Support

Spring Boot 3.5 left open-source support in June 2026; 4.0 leaves on 31 December 2026. 4.1 runs to July 2027 and 4.2 to December 2027. Boot 4 needs Java 17 or later.

## Boot 4 upgrade ([migration guide](https://github.com/spring-projects/spring-boot/wiki/Spring-Boot-4.0-Migration-Guide))

Tests:

- `@MockBean` and `@SpyBean` are removed: use `@MockitoBean` and `@MockitoSpyBean`, on test class fields. They do not work in `@Configuration` classes.
- `@SpringBootTest` no longer sets up MockMvc or `TestRestTemplate`: add `@AutoConfigureMockMvc`, `@AutoConfigureTestRestTemplate` or `@AutoConfigureRestTestClient`.
- `@WithMockUser` needs `spring-boot-starter-security-test`.

Application:

- A third-party library alone may no longer be auto-configured. Flyway needs `spring-boot-starter-flyway`, Liquibase `spring-boot-starter-liquibase`; without them migrations do not run.
- `spring-boot-starter-web` is now `spring-boot-starter-webmvc`. Undertow is removed.
- Jackson 3 is the default: packages are `tools.jackson` (annotations stay in `com.fasterxml.jackson`), and you define a `JsonMapper` bean, not an `ObjectMapper`.
- Most MongoDB connection properties moved from `spring.data.mongodb.*` to `spring.mongodb.*`.

Spring Security 7 removed `and()`, `authorizeRequests`, `AntPathRequestMatcher` and `MvcRequestMatcher`: use lambdas, `authorizeHttpRequests` and `PathPatternRequestMatcher`. The OAuth2 password grant is gone.

## Newer features and deprecations

- `@Retryable` and `@ConcurrencyLimit` (`org.springframework.resilience.annotation`) do nothing without `@EnableResilientMethods`. Use Resilience4j for circuit breakers.
- `RestTemplate` is deprecated: use `RestClient` or an `@HttpExchange` interface.
- Spring Cloud Gateway's WebFlux starter is `spring-cloud-starter-gateway-server-webflux`.

## House rules

- Virtual threads before WebFlux for blocking I/O.
- Constructor injection; `@ConfigurationProperties` for typed config; errors returned as problem details.
- If CSRF protection is disabled for a token-only API, say why in a comment.

## Java and JPA

- LTS releases are 25 and 21. JDK 26 and 27 are short-term releases.
- JDK 24 stopped virtual threads pinning their carrier inside `synchronized`. On 21, a blocking call inside `synchronized` still pins it.
- Virtual threads (`spring.threads.virtual.enabled=true`) remove the thread-pool limit, not the connection-pool limit. Bound concurrency against the database.
- Hibernate ORM 7 (Boot 4) removed `Session.save`, `update` and `saveOrUpdate`: use `persist` for new entities and `merge` for detached ones, and keep the managed instance that `merge` returns.
- A collection `JOIN FETCH` with paging makes Hibernate page in memory. Page the ids first, then fetch.
