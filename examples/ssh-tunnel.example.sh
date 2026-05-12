#!/usr/bin/env bash
set -euo pipefail

# Example only. Replace placeholders with your own server information.
# This maps local 127.0.0.1:39090 to remote server 127.0.0.1:9090.

SSH_PORT="${SSH_PORT:-<SSH_PORT>}"
SSH_USER="${SSH_USER:-<USER>}"
SSH_HOST="${SSH_HOST:-<SERVER_HOST>}"
LOCAL_CONTROLLER_PORT="${LOCAL_CONTROLLER_PORT:-39090}"
REMOTE_CONTROLLER_HOST="${REMOTE_CONTROLLER_HOST:-127.0.0.1}"
REMOTE_CONTROLLER_PORT="${REMOTE_CONTROLLER_PORT:-9090}"

ssh -N -o ExitOnForwardFailure=yes \
  -L "${LOCAL_CONTROLLER_PORT}:${REMOTE_CONTROLLER_HOST}:${REMOTE_CONTROLLER_PORT}" \
  -p "${SSH_PORT}" "${SSH_USER}@${SSH_HOST}"

