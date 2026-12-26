# Sonar trend and fixes (weekly)

You are maintaining this repository against its SonarQube analysis. This run starts with no history.

Settings:
- Server: `{{SONAR_URL}}`
- Project key: `{{SONAR_PROJECT_KEY}}`
- Organization (SonarQube Cloud only, `none` on SonarQube Server): `{{SONAR_ORG}}`

## Result
A short trend report and at most one pull request. The pull request holds the report and fixes for up
to 5 clear, low-risk issues. Never merge it.

## Access
Use curl over HTTPS against the Web API, with GET requests only, so no issue's status, severity or
assignment changes. The environment's network proxy adds the token to requests for the server's
host: send no `Authorization` header, and do not look for a token.

Before reading results, establish that they can be trusted. Stop, and say which of these it is:
- **Unreachable:** no connection, or the proxy refuses the host. Name the host.
- **Token missing or lacking access:** HTTP 401 or 403, or, on SonarQube Server,
  `/api/users/current` returns `isLoggedIn: false`.
- **No analysis:** `/api/project_analyses/search?project=<key>` returns no analyses, or the project is
  not found.

A stopped run is never a clean result, and it writes no report. An empty issue list counts only when
the measures request for the same project succeeded.

## Evidence
- `/api/qualitygates/project_status?projectKey=<key>`: the gate and its failing conditions. SonarQube
  Cloud marks this endpoint deprecated; if it fails there, take the gate from `alert_status`.
- `/api/measures/component?component=<key>&metricKeys=...` with `alert_status`, `violations`,
  `software_quality_maintainability_issues`, `software_quality_reliability_issues`,
  `software_quality_security_issues`, `sqale_index`, `sqale_debt_ratio`, `sqale_rating`,
  `reliability_rating`, `security_rating`, `duplicated_lines_density`, `duplicated_blocks`,
  `duplicated_lines`, `coverage`, `ncloc`. Technical debt is in minutes. A SonarQube Server in
  Multi-Quality Rule mode may report debt as `software_quality_maintainability_remediation_effort`
  and `software_quality_maintainability_debt_ratio`; record the keys you used. If the server rejects a metric it does not know,
  drop that key and ask again; `/api/metrics/search` lists what it has.
- `/api/issues/search` with `resolved=false` and `ps=500`, scoped by `components=<key>` on SonarQube
  Server, or `componentKeys=<key>&organization=<org>` on SonarQube Cloud. Page with `p`.

## Report
`docs/state/baselines/sonar-trend.md`, newest entry first. Each entry: date, date of the analysis read,
gate result, the measures, the change against the previous entry, the two or three things that moved
and why, and the issue keys fixed this run. Say when the analysis is older than the last week's
commits. The previous entry is on the open pull request from an earlier run if there is one, otherwise
on the default branch.

## Fixes
Choose issues whose fix is local, leaves behavior unchanged and can be checked by the repository's own
tests or build. Leave anything that needs a design decision, or touches authentication or data
handling, and list it in the report. Do not add suppression comments or exclusions. If the checks do
not pass, drop that fix.

## Earlier runs
Look for an open pull request whose head branch starts with `claude/sonar-`. If there is one, add to
its branch instead of opening another, and do not redo the issue keys it already fixes. Otherwise
branch as `claude/sonar-<date>`.

## Done
The pull request is open or updated, and its description gives the gate result, the fixes and the
checks you ran. If there is no analysis newer than the last entry and nothing left to fix, change
nothing and say so.
