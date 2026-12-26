# Security report format

Used by `security-auditor` and `penetration-tester`.

1. **Executive summary:** scope, date, overall risk, and what was not checked.
2. **Findings summary:** a count for each severity.
3. **Findings**, most severe first, with the fields below.
4. **Tools run**, with versions, and tools that were not available.
5. **Recommendations**, in the order to do them.

| Field | Value |
|---|---|
| ID, title | `SEC-001`, one line |
| Severity | from the table below |
| Confirmation | `Confirmed` or `Needs Verification` |
| Location | `file:line` or endpoint |
| CWE, CVSS | when they apply |
| Description, impact | how it fails, with the quoted code or request, and what an attacker gains |
| Proof | the steps or request that show it, with secrets and personal data redacted |
| Remediation | the specific change |

| Severity | CVSS | Act |
|---|---|---|
| Critical | 9.0-10.0 | now |
| High | 7.0-8.9 | before release |
| Medium | 4.0-6.9 | next sprint |
| Low | 0.1-3.9 | next release |
| Info | none | no action needed |

**Confirmation.** `Confirmed` means that a proof of concept or the code itself shows the weakness. Use
`Needs Verification` when you could not settle how exploitable or how severe it is. Do not guess a severity
for such a finding, and do not leave it out.
