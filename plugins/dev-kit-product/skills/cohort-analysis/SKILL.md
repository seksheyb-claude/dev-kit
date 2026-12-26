---
name: cohort-analysis
description: "Use to read retention and cohort behaviour: retention curves, cohort tables, activation metrics, churn. Triggers on \"cohort analysis\", \"retention\", \"retention curve\", \"activation metric\"."
license: MIT
---

# Cohort Analysis

## Fix the definitions first

State what "active" means (a value action, not a login), the cohort key, the period, and which retention you report: **N-day** (active on day N) or **rolling** (active on day N or any later day). They give very different numbers.

## Traps

- Young cohorts have not had time to reach later periods. Show those cells as empty, never as zero, and compare cohorts only at the same age.
- A blended curve can improve only because the acquisition mix changed. Split by channel or segment before crediting the product.
- A behaviour that correlates with retention is an activation **candidate**; an experiment shows whether it causes it.
- A curve that keeps falling towards zero is a product problem; more acquisition will not fix it.

## Report

Cohort table, curve shape (flattening or still falling), where the largest drop is, activation candidates with their evidence, and what to change first.
