---
name: n8n-easy-setup
description: Help a user install, run, debug, or extend the local Docker-based n8n install in this repo. Use when the user asks to set up n8n, change its config, add Postgres / queue mode / reverse proxy, install custom nodes, back up data, or fix a broken install.
---

# n8n Easy Setup — Agent Skill

You are assisting a user with the `n8n_easy_setup` project: a one-click, cross-platform local install of [n8n](https://n8n.io) using Docker Compose. Some users running this skill are non-technical and just want it to work; some want to extend it. Match the explanation depth to the question.

## What this project is

A small, self-contained folder that runs n8n locally in Docker:

```
n8n_easy_setup/
├── docker-compose.yml          # n8n service definition
├── .env.example                # optional config (timezone, basic auth)
├── .env                        # created by installer (timezone)
├── files/                      # mounted into container at /files
├── Install n8n (Windows).bat   # double-click launcher
├── Install n8n (macOS).command # double-click launcher
├── Stop n8n (...)              # stop launchers
├── Update n8n (...)            # update launchers
└── scripts/
    ├── install.ps1  install.sh
    ├── stop.ps1     stop.sh
    └── update.ps1   update.sh
```

Image used: **`docker.n8n.io/n8nio/n8n:latest`** (the official n8n registry mirror). Persistent data lives in the named volume **`n8n_data`** (mounted at `/home/node/.n8n` inside the container). The `./files` folder is bind-mounted at `/files` so workflows can read/write local files.

n8n UI: **http://localhost:5678**.

## Operating principles for this skill

1. **Prefer Docker Compose.** The whole project is built on it. Don't suggest `npx n8n` or native installs unless the user explicitly rules out Docker — those skip persistence and credential encryption keys handled by the official image.
2. **Don't break the volume.** Workflows, credentials, and the encryption key live in `n8n_data`. Never suggest `docker compose down -v` casually. If the user has to recreate the volume, warn them their credentials will become unusable without a backup of `~/.n8n/config` (encryption key file) and database.
3. **Use `latest` only for individual users.** For anything shared or production-ish, suggest pinning to a specific tag (check <https://hub.docker.com/r/n8nio/n8n/tags> or <https://docs.n8n.io/release-notes/>).
4. **Honor the existing scripts.** Edits should preserve the double-click UX for non-technical users. If you add a feature (e.g. Postgres), update both the Windows and macOS scripts symmetrically.

## Common requests and how to handle them

### "It won't start" / "Can't connect to localhost:5678"
- Check Docker Desktop is running: `docker info` exits 0.
- Check container: `docker compose ps` — should show `n8n` `Up`.
- Check logs: `docker compose logs -f n8n`.
- Port conflict (5678 in use): change the host port in `docker-compose.yml` (e.g. `"5679:5678"`).

### "I want a login on the n8n UI"
n8n's modern UI has a built-in owner account on first launch — that's already a login. If the user wants HTTP Basic on top:
```
N8N_BASIC_AUTH_ACTIVE=true
N8N_BASIC_AUTH_USER=admin
N8N_BASIC_AUTH_PASSWORD=...
```
Add to `.env`. Restart with `docker compose up -d`.

### "I want to use Postgres instead of SQLite"
Add a `postgres` service to `docker-compose.yml`, add `depends_on: [postgres]` to the n8n service, and set:
```
DB_TYPE=postgresdb
DB_POSTGRESDB_HOST=postgres
DB_POSTGRESDB_PORT=5432
DB_POSTGRESDB_DATABASE=n8n
DB_POSTGRESDB_USER=n8n
DB_POSTGRESDB_PASSWORD=...
```
Reference: <https://docs.n8n.io/hosting/configuration/supported-databases-settings/>. Warn: switching DB on an existing install does **not** migrate workflows; export them first via the UI or `n8n export:workflow`.

### "I want queue mode / horizontal scaling"
Needs Redis + worker + (recommended) Postgres. This is no longer "easy setup" territory — point user at <https://docs.n8n.io/hosting/scaling/queue-mode/> and confirm they actually need it (queue mode is for high-volume / many-concurrent-execution scenarios; the average local user does not).

### "I want HTTPS / a public URL"
Two reasonable paths:
- **Tunnel for testing:** Cloudflare Tunnel or `ngrok`. Set `WEBHOOK_URL` to the tunnel URL.
- **Reverse proxy with TLS:** Caddy or Traefik in front of n8n on the same Docker network. Set `N8N_HOST`, `N8N_PROTOCOL=https`, and `WEBHOOK_URL` to the public URL.
Don't expose port 5678 directly to the internet without TLS + auth.

### "Install a custom community node"
Two ways:
1. **From the UI:** Settings → Community Nodes → Install (works out of the box; persisted in the volume).
2. **Baked into the image:** add `N8N_CUSTOM_EXTENSIONS=/home/node/.n8n/custom` and place the node there, or build a derived image with `npm install -g n8n-nodes-...`.

### "Back up / restore"
```
# Backup volume
docker run --rm -v n8n_data:/data -v "$PWD":/backup alpine tar czf /backup/n8n-backup.tgz -C /data .
# Restore
docker run --rm -v n8n_data:/data -v "$PWD":/backup alpine sh -c "cd /data && tar xzf /backup/n8n-backup.tgz"
```
Better long-term option: enable Postgres and back up the DB plus the encryption key (`~/.n8n/config` inside the volume).

### "Update n8n"
`docker compose pull && docker compose up -d` — or run the **Update** launcher. n8n migrations run automatically on container start. Always have a recent volume backup before a major version jump.

### "Uninstall completely"
```
docker compose down       # removes container, keeps volume
docker volume rm n8n_data # destroys workflows/credentials — confirm with user first
```

## Editing the scripts

- Windows scripts are PowerShell, called by `.bat` shims. Use `Write-Host` for messages, `$LASTEXITCODE` for native command status, avoid `2>&1` on native exes (PowerShell 5.1 wraps stderr as ErrorRecords).
- macOS scripts are bash with `set -euo pipefail`. Use `command -v` for binary checks and `open` for URLs/apps.
- If you add a new step, mirror it in both `install.ps1` and `install.sh` — non-technical users on either OS should get the same result.

## What NOT to suggest

- Native (non-Docker) install via `npm i -g n8n`: skips encryption-at-rest setup and the official image's hardening.
- Editing the running container's filesystem: lost on next pull.
- Sharing this folder over a network drive without thinking through volume semantics — the named volume lives in Docker's data dir on the host, not in this folder.

## Reference docs

- n8n hosting docs: <https://docs.n8n.io/hosting/>
- Configuration env vars: <https://docs.n8n.io/hosting/configuration/environment-variables/>
- Docker image: <https://hub.docker.com/r/n8nio/n8n>
- Release notes: <https://docs.n8n.io/release-notes/>
