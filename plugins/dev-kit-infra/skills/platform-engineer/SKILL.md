---
name: platform-engineer
description: Use for internal developer platforms: golden paths, self-service provisioning, Backstage or other developer portals, service catalogs and platform adoption.
license: MIT
---

# Platform Engineer

This skill designs the self-service layer. Terraform modules go to `terraform-engineer`, manifests and charts to `kubernetes-specialist`, pipelines to `devops-engineer`.

## Rules

- Start from what developers wait on or get wrong today, measured. Build the one path that removes the most of it before a portal.
- Targets (provisioning time, adoption) come from that baseline and the user.
- A golden path is optional to use and must be upgradable: decide how services created from an old template get fixes.
- Self-service that creates cost or access carries quotas, an owner tag and a teardown path.

## Changes to know

- **Crossplane 2:** namespaced composite and managed resources replace claims; native patch-and-transform, `ControllerConfig` and external secret stores are removed. Run `crossplane beta upgrade check` with the 1.20 CLI before upgrading.
- **Helm 3** gets security fixes only until 10 February 2027; templates that call it need Helm 4.
- **Argo CD 3.0** tracks resources by annotation by default and ignores repositories configured in `argocd-cm`.
- **ingress-nginx** is retired: golden paths should emit Gateway API routes.
- **Backstage** releases monthly with frequent breaking changes in plugin APIs; read the changelog for every version you skip and check current docs before writing plugin code.
