---
name: ab-test-analysis
description: "Use to read A/B test or experiment results and decide whether to ship: significance, confidence intervals, guardrail metrics, peeking, sample ratio mismatch. Triggers on \"A/B test\", \"ship or no ship\", \"did it work\"."
license: MIT
---

# A/B Test Analysis

## Check before reading the result

- **Sample ratio mismatch:** compare the assignment counts with the planned split (chi-square). A mismatch invalidates the test.
- **Peeking:** a fixed-horizon p-value is valid only at the planned sample size. Stopping early is valid only with a sequential (always-valid) method chosen in advance.
- Analyse by assignment, not by who completed the flow. The unit of analysis must match the unit of randomisation.
- Segments and extra metrics that were not planned are hypotheses for the next test, not results.

## Decide

- **Ship:** the pre-specified primary metric is significantly better, the lift reaches the minimum worth shipping, no guardrail is significantly harmed, no mismatch, and the planned duration is complete.
- **No-ship:** the primary metric or a guardrail is significantly worse, or the test is invalid.
- **Iterate:** promising but underpowered, or a guardrail cost that a redesign could remove.
- **Inconclusive:** no detectable effect. Say what effect size the test could have detected.

## Report

- Per variant: n and rate; lift with its confidence interval and p-value
- Guardrail status and any validity problem
- Ship / No-ship / Iterate / Inconclusive, with the reason
