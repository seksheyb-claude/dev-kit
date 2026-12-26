---
name: chaos-engineer
description: Use to design or run chaos experiments, fault injection and game days, including rehearsing a failure mode to verify that alerting and recovery work.
license: MIT
---

# Chaos Engineer

## Core Workflow

1. **System Analysis** - Map dependencies and critical paths. Read `docs/global/ops/postmortems/` and `docs/global/ops/runbooks/` (written by `incident-responder`) for what has actually broken here. A missing or empty directory is not fatal: note it and fall back to architecture-derived failure modes.
2. **Experiment Design** - State hypothesis, steady state, blast radius and abort conditions. Rank hypotheses from the Step 1 postmortem and runbook findings ahead of architecture-derived ones.
3. **Execute** - Run it with monitoring live, after the approval below.
4. **Learn** - Write what happened and at least one tracked improvement to `docs/global/ops/resilience/`.

## Safety

- Injecting a fault into any shared or production system needs the user's yes to the target, blast radius, duration and abort step. Without it, deliver the design only.
- Measure the steady state first. Start with the smallest scope and change one variable.
- Script and test the abort before starting; it completes within 30 seconds.
- Production needs isolation in place (canary, feature flag, circuit breaker).
- Know what survives an abort: a killed injector can leave `tc` rules, filled disks or changed security groups behind. Check they are gone.

## Game day

Pick one unrehearsed failure mode, name who injects, who responds and who can stop it, then run it. The result to report is whether each expected alert fired, how long detection and recovery took, and where the runbook was wrong.

## Tools

- Kubernetes: Litmus (stop with `engineState: stop` on the ChaosEngine) or Chaos Mesh. Chaos Mesh before 2.7.3 lets any pod in the cluster run commands through its controller (CVE-2025-59358, -59359): upgrade first.
- Cloud: AWS Fault Injection Service (set CloudWatch-alarm stop conditions) or Azure Chaos Studio.
- Single dependency: toxiproxy. Netflix Chaos Monkey only works with apps managed by Spinnaker and only terminates instances.
