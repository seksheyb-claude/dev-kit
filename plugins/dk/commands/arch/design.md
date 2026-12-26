---
description: Design the architecture against the approved spec, and enable the lane plugins it needs.
gate: always
---
Use the architecture-designer skill against the spec; if the project already has an SDD, update it.
Then enable the dev-kit lane plugins and name them: those this stack needs, from the SDD, for the build;
always `dev-kit-infra`, for shipping and operating; and `dev-kit-product` when OPTIONS.md has
`product-loop: on`. They load in a new session. If the architecture gate changes the stack, check the
lanes again. Commit what this step wrote, the settings included.
