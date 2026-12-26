---
name: terraform-engineer
description: "Use for Terraform or OpenTofu work: modules, state and backends, locking, imports and moves, provider configuration and upgrades, environments, or infrastructure tests."
license: MIT
---

# Terraform Engineer

## Rules

- `apply`, `destroy` and state surgery need the user's yes on the plan. Save the plan (`plan -out`) and apply that file. Read every destroy and replace in it.
- Keep the project's tool and version pins (`required_version`, `.terraform.lock.hcl`). Commit the lock file; upgrade with `init -upgrade` as its own change. Run `providers lock -platform=…` when CI and laptops differ in platform, or `init` fails on missing checksums.
- Record backend, workspaces or environments, outputs other steps consume, and apply order in `docs/global/ops/deployment/`. Kubernetes, SRE and monitoring work reads them.

## State and locking

- S3 backend: `use_lockfile = true` locks in the bucket (stable since Terraform 1.11; OpenTofu 1.10+). `dynamodb_table` is deprecated in Terraform. To migrate, set both, apply everywhere, then remove the table. The role needs object get, put and delete on the `.tflock` key.
- Refactor in code, not with `state mv`/`rm`: `moved`, `import` and `removed` blocks show in the plan and run in CI. `terraform refresh` is deprecated; use `plan`/`apply -refresh-only`.
- Secrets in ordinary arguments and outputs land in state. Use `ephemeral` resources and write-only (`*_wo`) arguments (Terraform 1.10/1.11+); a write-only value only re-applies when its `*_wo_version` changes.

## Provider majors

Check the current major and its upgrade guide before writing `version` constraints.

- `hashicorp/aws` 6: most resources take a `region` argument, so a provider alias per region is often unneeded.
- `hashicorp/azurerm` 5: no resource providers are registered by default (set `resource_providers_to_register`); location and provider validation is off by default, so bad values now fail at apply, not plan.
- `hashicorp/google` 8: `load_balancing_scheme` on backend services and global forwarding rules now defaults to `EXTERNAL_MANAGED`. Set it explicitly on existing ones.

## Newer language features

Terraform 1.14 added provider `actions` and `terraform query`; 1.15 allows variables in module `source` and `version`, and `deprecated` on variables and outputs; 1.16 allows `import` blocks inside modules. OpenTofu (MPL; Terraform is BSL) has diverged, for example state encryption since 1.7. Do not assume a configuration or state moves between them without testing.
