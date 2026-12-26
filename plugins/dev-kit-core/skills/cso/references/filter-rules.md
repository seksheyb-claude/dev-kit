# Filter rules

Apply these to every candidate finding, and pass everything below this line to the verifiers as `fpRules`.

Discard:

1. Denial of service, rate limiting and resource exhaustion. Keep LLM cost amplification: it costs money.
2. Secrets on disk that are encrypted or permission-protected.
3. Missing input validation on a field with no shown security effect.
4. CI problems that untrusted input cannot trigger. Keep unpinned third-party actions, `pull_request_target`
   and script injection.
5. Missing hardening or best practice without a concrete weakness. Keep unpinned third-party actions and
   missing CODEOWNERS on workflows.
6. Race conditions and timing attacks without a concrete way to exploit them.
7. Single outdated-library CVEs; phase 3 reports them together. Also dependency CVEs under CVSS 4.0 with no
   known exploit.
8. Memory safety in Rust, Go, Java or C#.
9. Test-only files that no other code imports, and notebooks that untrusted input cannot reach.
10. Log spoofing, and missing audit logs.
11. SSRF where the attacker controls only the path, not the host or protocol.
12. User content in the user-message position of an AI conversation.
13. ReDoS on code that never sees untrusted input. On user strings it is real.
14. Findings in `*.md` documentation. Keep skill and agent instruction files: they are executable prompts.
15. Weak randomness where security does not depend on it, such as UI element IDs.
16. A secret both added and removed within the same initial-setup PR.
17. Docker problems in `Dockerfile.dev` or `Dockerfile.local`, unless a production deployment uses them.
18. Archived or disabled workflows.
19. Skills that ship with DevKit itself, checked by their resolved path.

Precedents:

- Secrets logged in plaintext are a vulnerability. Logged URLs and non-personal data are not.
- UUIDs cannot be guessed. Environment variables and command-line flags are trusted input.
- React and Angular escape by default, so report only their escape hatches. Rails has CSRF tokens by default.
- Client-side code needs no authorization check; the server does.
- Shell injection needs a concrete path from untrusted input.
- A root container is fine in local docker-compose and a finding in production.
- Subtle web vulnerabilities need very high confidence and a concrete exploit.
