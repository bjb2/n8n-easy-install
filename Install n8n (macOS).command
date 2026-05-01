#!/usr/bin/env bash
# Double-click launcher for macOS users.
DIR="$( cd "$( dirname "${BASH_SOURCE[0]}" )" && pwd )"
chmod +x "$DIR/scripts/install.sh" 2>/dev/null || true
exec "$DIR/scripts/install.sh"
