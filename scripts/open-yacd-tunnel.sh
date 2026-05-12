#!/usr/bin/env bash
set -euo pipefail

# Set these environment variables before running, or edit a local copy.
# Do not commit real server information.

SSH_PORT="${SSH_PORT:-<SSH_PORT>}"
SSH_USER="${SSH_USER:-<USER>}"
SSH_HOST="${SSH_HOST:-<SERVER_HOST>}"
LOCAL_CONTROLLER_PORT="${LOCAL_CONTROLLER_PORT:-39090}"
REMOTE_CONTROLLER_HOST="${REMOTE_CONTROLLER_HOST:-127.0.0.1}"
REMOTE_CONTROLLER_PORT="${REMOTE_CONTROLLER_PORT:-9090}"

if [[ "${SSH_PORT}" == "<SSH_PORT>" || "${SSH_USER}" == "<USER>" || "${SSH_HOST}" == "<SERVER_HOST>" ]]; then
  echo "Please provide SSH_PORT, SSH_USER, and SSH_HOST." >&2
  echo "Example:" >&2
  echo "  SSH_PORT=11122 SSH_USER=root SSH_HOST=<SERVER_IP> bash scripts/open-yacd-tunnel.sh" >&2
  exit 1
fi

echo "Forwarding local 127.0.0.1:${LOCAL_CONTROLLER_PORT} to remote ${REMOTE_CONTROLLER_HOST}:${REMOTE_CONTROLLER_PORT}"
echo "Open: https://yacd.metacubex.one/#/proxies"

ssh -N -o ExitOnForwardFailure=yes \
  -L "${LOCAL_CONTROLLER_PORT}:${REMOTE_CONTROLLER_HOST}:${REMOTE_CONTROLLER_PORT}" \
  -p "${SSH_PORT}" "${SSH_USER}@${SSH_HOST}"

