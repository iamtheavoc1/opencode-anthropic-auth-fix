#!/usr/bin/env bash
set -euo pipefail

SSH_HOST="${1:-${OCAUTH_REMOTE_HOST:-}}"
SESSION_NAME="${OCAUTH_REMOTE_SESSION:-opencode}"

if [ -z "$SSH_HOST" ]; then
  printf 'Usage: %s <ssh-host>\n' "$0" >&2
  printf 'Or set OCAUTH_REMOTE_HOST in your environment.\n' >&2
  exit 2
fi

exec ssh -t "$SSH_HOST" "command -v tmux >/dev/null 2>&1 || { echo 'tmux is required on the remote host' >&2; exit 1; }; tmux new -As '$SESSION_NAME'"
