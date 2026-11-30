#!/usr/bin/env bash
set -euo pipefail

PLUGIN_DIR="${OPENCODE_ANTHROPIC_AUTH_DIR:-$HOME/.local/share/opencode-anthropic-auth}"
RESET="$PLUGIN_DIR/reset.sh"

if [ ! -x "$RESET" ]; then
  echo "reset helper is not installed yet." >&2
  echo "Run: ./install.sh --mode=manual   or   ./install.sh --mode=recurring-local" >&2
  exit 2
fi

exec "$RESET" "$@"
