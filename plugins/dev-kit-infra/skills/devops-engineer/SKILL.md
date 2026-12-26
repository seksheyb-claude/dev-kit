---
name: devops-engineer
description: Use for CI/CD pipelines (GitHub Actions, GitLab CI, Jenkins), release automation, deployment strategy and rollback, or the pipeline side of containers, GitOps and infrastructure as code.
license: MIT
---

# DevOps Engineer

## Rules

- Deploying to production needs the user's explicit yes. Write the rollback command and its verification step in the PR or change ticket first, and check that it works for this change (a schema migration does not roll back with the pods).
- Deployment notes, strategy and procedures go in `docs/global/ops/deployment/`, runbooks in `docs/global/ops/runbooks/`. The next infra steps (Terraform, Kubernetes or Docker, SRE, monitoring) read them: record the environments, deploy order, health endpoints and required secrets by name.
- If this project's constitution (`docs/global/project/constitution.md`) declares a Test-First/TDD principle, load `dev-kit-core:testing` and follow its red-green ordering.

## GitHub Actions

Check each action's current major before writing it; copied examples are usually several behind. At the end of 2026: `actions/checkout@v7`, `actions/setup-node@v7`, `actions/cache@v6`, `actions/upload-artifact@v7`, `docker/setup-buildx-action@v4`, `docker/login-action@v4`, `docker/metadata-action@v6`, `docker/build-push-action@v7`.

- Pin third-party actions to a full commit SHA. In March 2026 almost every `aquasecurity/trivy-action` tag was force-pushed to credential-stealing code; `@master` and version tags both move.
- Node 20 is gone from the runners. An action or self-hosted runner that still needs it fails.
- `ubuntu-latest` now means Ubuntu 26.04. Name the version when the build depends on OS packages.
- `checkout` refuses fork PR code under `pull_request_target` and `workflow_run`. Do not set `allow-unsafe-pr-checkout` to get a build green; that code would run with your secrets.
- `setup-node` caches npm on its own when `package.json` names npm as package manager.
- Use OIDC federation for cloud credentials, not stored keys.

## GitOps and delivery

- Argo CD 3.0 changed default resource tracking from labels to annotations and dropped repositories configured in `argocd-cm`.
- Helm 4 is current; see `kubernetes-specialist` before changing Helm steps in a pipeline.
