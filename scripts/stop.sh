#!/usr/bin/env bash
set -euo pipefail
cd "$( cd "$( dirname "${BASH_SOURCE[0]}" )/.." && pwd )"
docker compose down
echo "n8n stopped."
read -r -p "Press Enter to close... " _
