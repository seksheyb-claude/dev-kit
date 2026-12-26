---
name: graphql-architect
description: Use when designing GraphQL schemas or running a GraphQL server — Apollo Server, Apollo Federation, resolvers and DataLoader, subscriptions, query limits.
license: MIT
---

# GraphQL Architect

The outcome is a schema and resolvers that fit the installed server and `graphql` versions; read the lockfile first.

## Versions

| Package | State | Note |
|---|---|---|
| `@apollo/server` 4 | end of life January 2026 | upgrade |
| `@apollo/server` 5 | end of life June 2027 | `graphql` 16 |
| `@apollo/server` 6 | current | ESM only, `graphql` 17.1+, Node 22.18+; `@as-integrations/express4`/`express5` need v2 |
| `@apollo/subgraph` 2.15 | rewrite | `buildSubgraphSchema` takes an array of `{ typeDefs, resolvers }`, not one object |

Federation 2.12 and 2.15 are the LTS releases. `subscriptions-transport-ws` is unmaintained; use `graphql-ws`.

Moving to `graphql` 17: the positional `GraphQLError` constructor, `formatError` and `printError` are gone; resolver `args` have a null prototype (`args.hasOwnProperty` throws); a schema with a wrong-typed default such as `= "DESC"` on an enum now fails at startup. See the [upgrade guide](https://www.graphql-js.org/upgrade-guides/v16-v17/). Apollo Server 6 also requires `scope` on every `@cacheControl` by default.

## Traps

- Create DataLoaders per request. A shared one serves one user's cached rows to another. The batch function returns results in key order, with a hole or error for each missing key.
- Depth limits alone do not stop wide or aliased queries. Limit cost and list page sizes as well.
- WebSocket subscriptions bypass HTTP middleware: authenticate from the `graphql-ws` connection parameters and authorise each subscription.
- A non-null field that errors nulls its parent, up to the nearest nullable ancestor.
- Check composition in CI, against the schemas of the other subgraphs, before deploying one.
