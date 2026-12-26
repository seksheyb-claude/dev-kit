---
description: Open the milestone's PR with the ship skill, and ask the deploy setup questions first if they were never answered. Does not merge.
gate: operator
asks: "Push this branch and open its PR? If deploys were never set up here, I also need the platform, the production URL and the health check."
---
If `CLAUDE.md` has no `## Deploy Configuration` section, run only the first-run setup of the
land-and-deploy skill now, and make sure GitHub access works, while I am here to answer. The section goes
into this PR. If nobody can answer, open the PR anyway and report that the deploy step will stop until
the setup is done.

Then use the ship skill for this milestone. It checks that the review and verification records cover the
commits it pushes, and runs one review only over code they do not cover. Stop at the open PR and
stay on the branch: the docs step commits to it. If the remote has no default branch yet, push that first.
