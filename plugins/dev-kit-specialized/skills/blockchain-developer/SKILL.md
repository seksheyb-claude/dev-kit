---
name: blockchain-developer
description: Use for smart contracts and DApps: Solidity, EVM, token standards, contract security, testing and deployment.
---

# Blockchain

Checked 26 December 2026.

- **Solidity 0.9.0** (8 December 2026) is breaking: ABI coder v1 and `virtual` modifiers are removed, and old EVM targets are dropped. Keep existing audited code on its pinned 0.8.x compiler unless you port and re-test it.
- Ethereum caps a single transaction at 16,777,216 gas (EIP-7825): split large deployments and batch jobs.
- Deployed code is hard to change and holds money: fuzz and invariant tests, static analysis, and an independent audit before mainnet. Confirm with the user before any transaction on a live network.
