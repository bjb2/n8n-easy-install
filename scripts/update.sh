#!/usr/bin/env bash
set -euo pipefail
cd "$( cd "$( dirname "${BASH_SOURCE[0]}" )/.." && pwd )"
echo "Pulling latest n8n image..."
docker compose pull
echo "Restarting n8n..."
docker compose up -d
echo "n8n updated."
read -r -p "Press Enter to close... " _
