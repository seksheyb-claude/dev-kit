# Deploy setup

Run once per project, and again when the user asks. A re-run replaces the section. Never print API keys or tokens.

## Detect

- Platform config: `fly.toml`, `render.yaml`, `vercel.json` or `.vercel`, `netlify.toml`, `Procfile` (Heroku), `railway.json` or `railway.toml`.
- Deploy, release and staging workflows in `.github/workflows/`.
- Project type: a CLI or library may have nothing to deploy.
- URL and status command, where the platform gives them (Fly: `https://<app>.fly.dev`, `fly status --app <app>`; Render: `https://<service>.onrender.com`). Confirm the URL; many apps use a custom domain.

Ask for what cannot be detected: how a deploy is triggered, the production URL, how success is checked (health URL, command or workflow), and any pre- or post-merge hooks. If the project does not deploy, still write the section with `Platform: none`, so that the question is not asked again.

## Write

Add or replace this section in CLAUDE.md. Other steps find it by its heading.

```markdown
## Deploy Configuration (configured by /land-and-deploy)
- Platform: {platform}
- Production URL: {url}
- Staging URL: {url or "none"}
- Deploy workflow: {workflow file or "auto-deploy on push"}
- Deploy status command: {command or "HTTP health check"}
- Merge method: {squash/merge/rebase}
- Project type: {web app / API / CLI / library}
- Post-deploy health check: {URL or command}
```

## Confirm

Try the health URL (`curl -sf <url> -o /dev/null -w "%{http_code}"`) and the status command. A failure here is a warning, not a blocker. Show what was detected, the results, what will happen on a deploy and the merge method, and ask the user to confirm or correct it.
