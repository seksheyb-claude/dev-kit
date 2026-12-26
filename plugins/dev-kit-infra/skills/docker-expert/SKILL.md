---
name: docker-expert
description: Use for Dockerfiles, image size and build speed, BuildKit and Bake, Docker Compose, container hardening, scanning, SBOMs and provenance, or registry work.
license: MIT
---

# Docker Expert

## Rules

- Measure image size and build time before and after. Take targets from the user or project.
- Build secrets go through `RUN --mount=type=secret`, never `ARG` or `ENV`, which stay in the image history.
- Pin base images by version, and by digest for release builds, with something that updates the digest.
- Pushing images or changing a running host needs the user's yes.
- Record image names, tags, ports, health check and run requirements in `docs/global/ops/deployment/`; SRE and monitoring work reads them.

## Current behaviour

- Engine 29: fresh installs use the containerd image store (upgraded hosts keep the old storage driver until switched), which changes disk layout and lets local builds hold multi-platform images and attestations. cgroup v1 is deprecated. Docker Content Trust is gone from the CLI; sign with cosign or Notation.
- Engine 29 raised the minimum API version, then settled on 1.40: old client libraries and CI tools can fail to connect.
- Compose: the command is `docker compose`; the top-level `version:` key is obsolete and only warns. Compose 5 (the release after 2.x) removed the internal builder and builds through Bake.
- Docker Hardened Images (`dhi.io`): the core catalogue is free under Apache 2.0; FIPS/STIG variants and patch SLAs are paid. Runtime variants have no shell or package manager, so shell-form `CMD`, `HEALTHCHECK` with `curl` and `docker exec sh` fail.
- A `HEALTHCHECK` must call something that exists in the final stage. Kubernetes ignores it; use probes there.
- Scanner actions and images are a supply-chain target (Trivy was compromised in March 2026): pin by SHA or digest.
