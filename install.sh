#!/usr/bin/env bash
set -euo pipefail

MODE="recurring-local"

while [ $# -gt 0 ]; do
  case "$1" in
    --mode=manual) MODE="manual" ;;
    --mode=recurring|--mode=recurring-local) MODE="recurring-local" ;;
    --help|-h)
      cat <<'EOF'
Usage: ./install.sh [--mode=manual|recurring-local]

Modes:
  manual           install doctor + wrapper only; no local daemon
  recurring-local  install the local refresh daemon as well (default)

For remote/offloaded refresh, see docs/REMOTE-VPS.md and use install-vps-daemon.sh.
EOF
      exit 0
      ;;
    *)
      printf 'Unknown argument: %s\n' "$1" >&2
      exit 2
      ;;
  esac
  shift
done

SCRIPT_DIR="$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)"
OCAUTH_INSTALL_MODE="$MODE" bash "$SCRIPT_DIR/fix-opencode.sh"
