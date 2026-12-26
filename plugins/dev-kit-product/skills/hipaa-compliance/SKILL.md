---
name: hipaa-compliance
description: "Use when a product handles health data under HIPAA: business associate status, BAAs, PHI, Security Rule safeguards, breach notification. Triggers on \"HIPAA\", \"PHI\", \"BAA\", \"covered entity\", \"business associate\"."
license: MIT
---

# HIPAA

Facts checked 26 December 2026. This is engineering guidance, not legal advice: a lawyer must review the status determination, BAAs and breach decisions.

## Status

- A vendor that creates, receives, maintains or transmits PHI for a covered entity (or for another business associate) is a business associate and needs a BAA before it touches PHI. Subcontractors need one too, including cloud, logging, analytics and AI model providers. Check that the specific service is covered by the provider's BAA, not just the provider.
- De-identification means Safe Harbor (all 18 identifier types removed, with no knowledge that the rest identifies someone) or Expert Determination.

## Security Rule

- The rule in force (45 CFR 164.308–312) still splits specifications into required and **addressable**; encryption is addressable. Addressable is not optional: implement it, or document why an equivalent is reasonable.
- HHS proposed a rewrite (January 2025: mandatory encryption, MFA and more). It was not final at last check, and the reported target had moved to 2027. Recommend those controls; do not present them as current law.

## Breach notification

- Individuals: without unreasonable delay, at most 60 calendar days from discovery.
- HHS: with the individual notices if 500 or more people; otherwise logged and filed within 60 days after the calendar year ends.
- Media: more than 500 residents of one state or jurisdiction.
- Business associate to covered entity: at most 60 days; BAAs usually require much faster.
- State laws can be stricter.

## Penalties

45 CFR 102.3 (no 2026 inflation adjustment), per violation: unknowing $145, reasonable cause $1,461, corrected wilful neglect $14,602, each up to $73,011; uncorrected wilful neglect $73,011 to $2,190,294. The regulation's calendar-year cap is $2,190,294; HHS applies lower caps to the lower tiers under its 2019 enforcement discretion.

## Related changes

- Most of the 2024 reproductive-health privacy amendments were vacated by a federal court (June 2025).
- Notice of Privacy Practices updates for substance use disorder records (42 CFR Part 2) were due 16 February 2026.

## Deliver

Covered entity, business associate or neither; safeguard gaps against 164.308–312; BAAs needed; breach plan; priority fixes; and what counsel must decide.
