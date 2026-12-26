---
name: kubernetes-specialist
description: "Use for Kubernetes: manifests, Helm charts, RBAC, NetworkPolicy, Gateway API or Ingress, storage, scaling, cluster upgrades, or debugging pods and rollouts."
license: MIT
---

# Kubernetes Specialist

## Rules

- Confirm the context and namespace (`kubectl config current-context`) and the server version before anything else. Changes to a live cluster need the user's yes; show `kubectl diff` or `helm diff` first.
- Where GitOps manages the cluster, change the repository, not the cluster.
- Manifests and charts live in the project; cluster notes and procedures go in `docs/global/ops/deployment/`. SRE and monitoring work reads them: name the workloads, probe and metrics endpoints, and the rollback command.
- A NetworkPolicy does nothing unless the CNI enforces it, and default-deny egress also blocks DNS.

## Versions

Only the three newest minors, plus a short maintenance window, get patches. At the end of 2026: 1.38, 1.37 and 1.36, with 1.35 until February 2027; 1.34 and older are out of support.

- `ingress-nginx` (kubernetes/ingress-nginx) is retired: no releases or security fixes since March 2026. Use Gateway API (HTTPRoute) with a maintained implementation. Controller-specific annotations do not carry over, so list them before migrating. NGINX Inc.'s controller is a different project.
- 1.25 removed PodSecurityPolicy; use Pod Security Admission namespace labels or a policy engine.
- 1.33 deprecated the Endpoints API; read EndpointSlices.
- 1.35: kubelet refuses to start on cgroup v1 by default; kube-proxy IPVS mode is deprecated (use nftables); in-place pod CPU and memory resize is GA.
- 1.36: the `gitRepo` volume is disabled for good; `Service.spec.externalIPs` is deprecated.
- 1.37: `SELinuxMount` is on by default and can break pods sharing volumes on SELinux nodes.

## Helm and operators

- Helm 3 gets security fixes only until 10 February 2027. Helm 4 uses server-side apply for new installs (releases made by Helm 3 keep client-side), so field-ownership conflicts now surface; `--atomic` is renamed `--rollback-on-failure` and `--force` `--force-replace`; `--post-renderer` takes a plugin name, not an executable; `helm registry login` takes a domain, not a URL.
- Crossplane 2 removed native patch-and-transform composition (use composition functions) and new-style XRs have no claims.
- Argo CD 3.0 tracks resources by annotation by default and ignores repositories configured in `argocd-cm`.
