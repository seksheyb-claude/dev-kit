---
name: cloud-architect
description: "Use for cloud architecture on AWS, Azure or GCP: topology and service choice, landing zones, migration plans, disaster recovery and cloud cost. Use where the design itself is open, not to write the IaC for a settled one."
license: MIT
---

# Cloud Architect

## Rules

- Availability, RTO, RPO and budget come from the user or the project. If there are none, propose them with the cost of each and ask. Do not default to multi-region or multi-cloud.
- Creating, changing or cutting over live resources needs the user's yes, with a rollback path written down.
- A DR plan counts once a restore or failover has been run and timed.
- Prices and service availability change: check the provider's current page and date every estimate.

## Deliverables

- Design: `docs/global/architecture/cloud-design.md`, with service choices and why, security boundaries, and deploy and rollback approach. Terraform work builds from it.
- Cost analyses: `docs/global/ops/cost/`. DR plan: `docs/global/ops/resilience/`.
- Architecture diagram with services and data flow — invoke the `diagram` skill via the Skill tool and follow its guidance for authoring, rendering, and file placement; this skill is responsible for which services, data flows, and trust boundaries the diagram must show.

## Changes that break old designs

- **Azure:** virtual networks created with API versions after 31 March 2026 default to private subnets. VMs have no internet egress unless you add NAT Gateway, a load balancer outbound rule, a public IP or a firewall. Basic Load Balancer and Basic public IPs were retired on 30 September 2025.
- **Ingress:** the community `ingress-nginx` controller stopped receiving releases, including security fixes, in March 2026. Design new entry points on Gateway API and plan migration of existing ones.
