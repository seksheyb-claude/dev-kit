---
name: monitoring-expert
description: Use for logging, metrics, tracing, dashboards and alert rules (Prometheus, Grafana, OpenTelemetry), load tests (k6), profiling or capacity planning.
license: MIT
---

# Monitoring Expert

## Rules

- Build alerts from the SLOs in `docs/global/ops/monitoring/`; do not invent thresholds. Cover request paths with rate, errors and duration, and resources with utilisation, saturation and errors.
- Verify that data arrives before building on it, and that each alert can fire: run `promtool test rules`, or trigger it outside production.
- Reviewing SLOs against a performance report: judge each calibrated or loose with the evidence, and list missing metrics, dashboards and alerts.
- Write alerting rules, dashboards, load-test and capacity notes to `docs/global/ops/monitoring/`; configuration goes with the project's code.
- Keep secrets and personal data out of logs, labels and span attributes. User or request IDs never become metric labels.
- Load tests run against a non-production target unless the user approves the target, load and time.
- If this project's constitution (`docs/global/project/constitution.md`) declares a Test-First/TDD principle, load `dev-kit-core:testing` and follow its red-green ordering.

## Gone or changed

- Promtail reached end of life on 2 March 2026 and Grafana Agent in November 2025: use Grafana Alloy or the OpenTelemetry Collector.
- Jaeger v1 reached end of life on 31 December 2025. Jaeger v2 is built on the Collector and takes OTLP.
- Prometheus 3: range selectors and lookback exclude the sample on the left boundary; `.` in a regex matches newlines; `le` and `quantile` values are normalised (`le="1"` becomes `le="1.0"`), which silently breaks exact matchers; `holt_winters` was renamed; only the Alertmanager v2 API works.
- k6 2.0 removed `login`, `pause`, `resume`, `scale`, `status`, `--no-summary`, the `externally-controlled` executor and `k6 cloud script.js` (use `k6 cloud run`).
- A k6 `check` does not fail a run; only `thresholds` change the exit code.
