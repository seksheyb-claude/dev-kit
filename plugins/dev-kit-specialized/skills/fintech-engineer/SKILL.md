---
name: fintech-engineer
description: "Use for financial systems: ledgers, reconciliation, banking integrations, KYC/AML, sanctions screening and regulated transaction processing."
---

# Fintech

Facts checked 26 December 2026; confirm regulatory points with compliance counsel.

## Changes

- Swift cross-border payment instructions are ISO 20022 only since 22 November 2025 (MT103 became pacs.008).
- US beneficial ownership (BOI) reporting to FinCEN no longer applies to US companies and persons (final rule, August 2026). Foreign reporting companies still file, and banks' own due-diligence duties are unchanged.
- The EU AML Regulation applies from 10 July 2027.

## Ledger rules

- Double entry; entries are append-only and corrections are reversing entries.
- Money in integer minor units or decimals with the currency, never floating point.
- Every external instruction carries an idempotency key; reconcile against the provider or bank, and surface breaks rather than auto-adjusting them.

For card payments and PCI DSS see `payment-integration`.
