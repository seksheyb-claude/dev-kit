---
description: Respond to a live production incident.
gate: operator
asks: "Is a production incident underway?"
---
Use the incident-responder agent on this live incident. A code fix gets its own branch and PR. Commit the
postmortem on the milestone's `-close` branch, or with the fix if there is none.
