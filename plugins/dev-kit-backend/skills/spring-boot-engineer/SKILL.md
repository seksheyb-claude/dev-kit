---
name: spring-boot-engineer
description: Use when building, testing or upgrading a Spring Boot application — controllers, Spring Security, Spring Data JPA, WebFlux, Spring Cloud, the move to Boot 4.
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
