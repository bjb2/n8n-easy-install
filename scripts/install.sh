#!/usr/bin/env bash
# n8n Easy Setup — macOS installer
# Verifies Docker Desktop, starts n8n, opens browser.
set -euo pipefail

SCRIPT_DIR="$( cd "$( dirname "${BASH_SOURCE[0]}" )" && pwd )"
ROOT="$( cd "$SCRIPT_DIR/.." && pwd )"
cd "$ROOT"

C_CYAN='\033[1;36m'; C_GREEN='\033[1;32m'; C_YELLOW='\033[1;33m'; C_RED='\033[1;31m'; C_MAGENTA='\033[1;35m'; C_RESET='\033[0m'
step() { printf "${C_CYAN}==> %s${C_RESET}\n" "$1"; }
ok()   { printf "${C_GREEN}[OK] %s${C_RESET}\n" "$1"; }
warn() { printf "${C_YELLOW}[!]  %s${C_RESET}\n" "$1"; }
err()  { printf "${C_RED}[X]  %s${C_RESET}\n" "$1"; }

echo
printf "${C_MAGENTA}  n8n Easy Setup — macOS${C_RESET}\n"
printf "${C_MAGENTA}  ======================${C_RESET}\n"
echo

# 1. Docker check
step "Checking for Docker Desktop..."
if ! command -v docker >/dev/null 2>&1; then
    err "Docker Desktop is not installed."
    echo
    echo "  Please install Docker Desktop, then re-run this installer:"
    echo "    https://www.docker.com/products/docker-desktop/"
    echo
    read -r -p "Press Enter to open the download page... " _
    open "https://www.docker.com/products/docker-desktop/"
    exit 1
fi
ok "Docker CLI found."

# 2. Engine running?
step "Checking that Docker is running..."
if ! docker info >/dev/null 2>&1; then
    warn "Docker is installed but not running. Attempting to start Docker Desktop..."
    open -a Docker || true
    echo "  Waiting up to 90s for Docker to come online..."
    for _ in $(seq 1 30); do
        sleep 3
        if docker info >/dev/null 2>&1; then break; fi
    done
    if ! docker info >/dev/null 2>&1; then
        err "Docker did not start in time. Please start Docker Desktop manually and re-run."
        exit 1
    fi
fi
ok "Docker engine is running."

# 3. Pull latest image
step "Pulling latest n8n image (this may take a few minutes the first time)..."
docker pull docker.n8n.io/n8nio/n8n:latest
ok "Image ready."

# 4. .env / files folder
mkdir -p "$ROOT/files"
if [ ! -f "$ROOT/.env" ]; then
    TZ_ID="$(readlink /etc/localtime 2>/dev/null | sed 's|.*/zoneinfo/||')"
    : "${TZ_ID:=UTC}"
    echo "GENERIC_TIMEZONE=$TZ_ID" > "$ROOT/.env"
    ok "Created .env (timezone: $TZ_ID)."
fi

# 5. Start n8n
step "Starting n8n..."
docker compose up -d

# 6. Wait for n8n
step "Waiting for n8n to be ready..."
ready=0
for _ in $(seq 1 30); do
    if curl -fsS -o /dev/null --max-time 2 "http://localhost:5678" 2>/dev/null \
       || curl -sS -o /dev/null -w "%{http_code}" --max-time 2 "http://localhost:5678" 2>/dev/null | grep -qE '^[2-4]'; then
        ready=1; break
    fi
    sleep 2
done

echo
if [ "$ready" -eq 1 ]; then
    ok "n8n is running at http://localhost:5678"
    open "http://localhost:5678"
else
    warn "n8n container started but did not respond on port 5678 within 60s."
    echo "  Check status:  docker compose logs -f"
fi

echo
printf "${C_CYAN}  Useful commands (run from this folder):${C_RESET}\n"
echo "    Stop:    docker compose down"
echo "    Start:   docker compose up -d"
echo "    Update:  docker compose pull && docker compose up -d"
echo "    Logs:    docker compose logs -f"
echo
read -r -p "Press Enter to close... " _
