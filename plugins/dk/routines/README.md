# Scheduled maintenance tasks

Saved prompts for Claude Code cloud scheduled tasks (formerly routines). `/dk:close:routines` fills
them in and creates them. They run without DevKit installed.

| Prompt | Schedule | Result |
|---|---|---|
| `sonar.md` | weekly | trend report, up to 5 low-risk fixes in one PR |
| `health.md` | weekly | checks run with the project's own tools, scored, with the trend; no fixes |
| `dead-code.md` | monthly | one PR per proven removal, at most 5 |
| `flaky-tests.md` | weekly | one PR per root cause |
| `docs-drift.md` | weekly | one PR correcting the week's drift |

Runs use your plan's usage like any session and act on GitHub as you. See
<https://code.claude.com/docs/en/routines.md>.

`/schedule` is not available inside a cloud session. There, create the task at
<https://claude.ai/code/routines> with the same prompt and schedule. In either case, open the task
afterwards and remove the connectors it does not need: all of yours are included by default.

## Protect `main`

The prompts say never to merge, but a prompt is not an access control. Add a branch protection rule or
ruleset on GitHub that requires a pull request and review for `main`. GitHub applies it to your
connected account, so a rule your account can bypass does not stop a run.

## Sonar setup

Settings, stored only in the saved prompt:

- `SONAR_URL`: the HTTPS address of your server. SonarQube Cloud: `https://sonarcloud.io` (EU),
  `https://sonarqube.us` (US) or `https://sonarqube.au` (AU).
- `SONAR_PROJECT_KEY`: from the project's information page.
- `SONAR_ORG`: your organization key on SonarQube Cloud, `none` on SonarQube Server.

**Reachability.** Requests leave from Anthropic's network, so a self-hosted server must accept
connections from the internet.

**Token.** Store it as a network secret on the cloud environment the task uses, so it never enters the
session, the prompt or the repository:

1. Create a token in Sonar. On SonarQube Server use a **User** token whose user can browse the project;
   an analysis token is not meant for reading results.
2. At <https://claude.ai/code>, edit the environment and open **Network secrets**, then **Add secret**.
3. Type **Bearer**, host: your server's host name, header `Authorization`, prefix `Bearer`, value: the
   token. Team and Enterprise members with the Admin or User role get a shorter form, and an Owner adds
   secrets to a shared environment.
4. In the task's settings, select that environment.

A listed host is reachable even under **Limited** network access, so you need no allowed-domain entry.
Self-hosted Claude environments have no network secrets. See
<https://code.claude.com/docs/en/cloud-environments.md#add-network-secrets>.

SonarQube Server accepts Bearer tokens from version 10.0. Older servers expect Basic authentication
with the token as the user name and an empty password; try the **Username and password** secret type,
which we have not tested.

**Checking it.** Click **Run now** and read the transcript: a task shown as succeeded only means the
session ended. On SonarQube Cloud a public project can be read without a token, so a successful run
there does not show that the secret works.
