# n8n Easy Setup

One-click local install of [n8n](https://n8n.io) — the open-source workflow automation tool — for **Windows** and **macOS**. Runs n8n in Docker with a persistent data volume, so your workflows and credentials survive restarts and updates.

---

## ⚠️ Before you start: install Docker Desktop

This project needs **Docker Desktop**. If you don't already have it, install it first — it's free for personal use, and it's the only thing you need to install yourself. Everything else is automatic.

- **Windows:** <https://www.docker.com/products/docker-desktop/> → download → run the installer → **launch Docker Desktop at least once** and wait for the whale icon in your system tray to stop animating.
- **macOS:** <https://www.docker.com/products/docker-desktop/> → choose Apple Silicon or Intel → drag to Applications → **open Docker once from Applications** and wait for the whale icon in your menu bar to stop animating.

If you skip this step and run the installer anyway, it will detect that Docker is missing and open the download page for you — but it's smoother to install Docker first.

> Docker Desktop is what actually runs n8n on your machine. You don't need to learn how to use it; just install it and leave it running in the background.

---

## What you get

- n8n at **http://localhost:5678** (auto-opens in your browser)
- Persistent storage in a Docker volume (`n8n_data`)
- A shared `files/` folder mounted into the container at `/files` for reading/writing files from your workflows
- One-click installer, stop, and update scripts

---

## Install (Windows)

1. **Docker Desktop must be installed and have been opened at least once** (see top of this README).
2. Double-click **`Install n8n (Windows).bat`**.
3. The first run pulls the n8n image (a few minutes). After that, the browser opens to n8n.

To stop: **`Stop n8n (Windows).bat`**
To update: **`Update n8n (Windows).bat`**

## Install (macOS)

1. **Docker Desktop must be installed and running** (see top of this README).
2. Double-click **`Install n8n (macOS).command`**.
   - First time only: macOS Gatekeeper may block it. Right-click → **Open** → **Open** to approve, or run `chmod +x "Install n8n (macOS).command"` in Terminal.
3. The first run pulls the n8n image (a few minutes). After that, the browser opens to n8n.

To stop: **`Stop n8n (macOS).command`**
To update: **`Update n8n (macOS).command`**

---

## First-time setup in n8n

When the n8n UI loads, you'll be asked to create an owner account (email + password). This is local-only — no data leaves your machine.

---

## Where is my data?

- **Workflows, credentials, executions** — stored in the Docker named volume `n8n_data`. Survives reboots, image updates, and restarts.
- **Shared files** — the `files/` folder next to this README is mounted into the container at `/files`. Drop CSVs / attachments / outputs here and reference them from workflow nodes via `/files/yourfile.csv`.

To back up: `docker run --rm -v n8n_data:/data -v ${PWD}:/backup alpine tar czf /backup/n8n-backup.tgz -C /data .`

---

## Optional configuration

Copy `.env.example` to `.env` and edit. The installer creates a minimal `.env` with your detected timezone. Common things you might add:

```
GENERIC_TIMEZONE=America/Los_Angeles
N8N_BASIC_AUTH_ACTIVE=true
N8N_BASIC_AUTH_USER=admin
N8N_BASIC_AUTH_PASSWORD=change-me
```

After editing, restart with the **Stop** then **Install** scripts (or `docker compose up -d` from a terminal in this folder).

---

## Manual command reference

If you have a terminal open in this folder, the standard Compose commands work directly:

| Action  | Command                                       |
| ------- | --------------------------------------------- |
| Start   | `docker compose up -d`                        |
| Stop    | `docker compose down`                         |
| Update  | `docker compose pull && docker compose up -d` |
| Logs    | `docker compose logs -f`                      |
| Status  | `docker compose ps`                           |

---

## Troubleshooting

- **"docker: command not found"** — Docker Desktop isn't installed (or its CLI isn't on PATH). Install it and re-run.
- **"Cannot connect to the Docker daemon"** — Docker Desktop is installed but not running. Open it from your Applications/Start menu and wait for the whale icon to be steady.
- **Port 5678 already in use** — something else is bound to that port. Either stop the other process, or edit `docker-compose.yml` to map a different host port (e.g. `"5679:5678"`) and access n8n at `http://localhost:5679`.
- **macOS blocks the `.command` file** — right-click → **Open** the first time, or run `chmod +x "Install n8n (macOS).command"`.
- **Workflows missing after reinstall** — they're in the `n8n_data` Docker volume; they're not deleted by `docker compose down`. They are deleted by `docker compose down -v`.

---

## For users with an AI coding assistant

A skill bundle for AI coding tools (Claude Code, Cursor, Copilot Chat, etc.) lives in [`skill/n8n-easy-setup/`](skill/n8n-easy-setup/). Point your tool at that folder (or copy `SKILL.md` into your skills/agents directory) to get an assistant that knows how this setup is structured, how to extend it (Postgres backend, queue mode, reverse proxy, custom nodes), and how to debug common issues.

You don't need an AI assistant to use this project — the scripts above are self-contained.

---

## License

MIT — see [LICENSE](LICENSE). Use it, share it, modify it; just keep the copyright notice. n8n itself is distributed under its own [Sustainable Use License](https://docs.n8n.io/sustainable-use-license/) and is not covered by this license.
