#!/usr/bin/env bash
set -euo pipefail

PLUGIN_DIR="${OPENCODE_ANTHROPIC_AUTH_DIR:-$HOME/.local/share/opencode-anthropic-auth}"
DOCTOR="$PLUGIN_DIR/doctor.mjs"
NODE_BIN="${OCAUTH_NODE:-$(command -v node 2>/dev/null || true)}"
[ -z "$NODE_BIN" ] && [ -x /opt/homebrew/bin/node ] && NODE_BIN=/opt/homebrew/bin/node
[ -z "$NODE_BIN" ] && [ -x /usr/local/bin/node ] && NODE_BIN=/usr/local/bin/node

if [ ! -r "$DOCTOR" ]; then
  echo "doctor.mjs is not installed yet." >&2
  echo "Run: ./install.sh --mode=manual   or   ./install.sh --mode=recurring-local" >&2
  exit 2
fi

if [ -z "$NODE_BIN" ]; then
  echo "node is required to run $DOCTOR" >&2
  exit 2
fi

NODE_NO_WARNINGS=1 "$NODE_BIN" "$DOCTOR" "$@"
