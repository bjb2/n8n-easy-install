#!/usr/bin/env bash
DIR="$( cd "$( dirname "${BASH_SOURCE[0]}" )" && pwd )"
chmod +x "$DIR/scripts/stop.sh" 2>/dev/null || true
exec "$DIR/scripts/stop.sh"
