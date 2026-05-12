#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
MIHOMO_BIN="${MIHOMO_BIN:-${ROOT_DIR}/bin/mihomo}"
CONFIG_PATH="${CONFIG_PATH:-${ROOT_DIR}/config.yaml}"
WORK_DIR="${WORK_DIR:-${ROOT_DIR}/runtime}"

if [[ ! -x "${MIHOMO_BIN}" ]]; then
  echo "Mihomo binary not found or not executable: ${MIHOMO_BIN}" >&2
  echo "Run: bash scripts/install-mihomo-linux-amd64.sh" >&2
  exit 1
fi

if [[ ! -f "${CONFIG_PATH}" ]]; then
  echo "Config not found: ${CONFIG_PATH}" >&2
  echo "Run: cp examples/config.example.yaml config.yaml" >&2
  exit 1
fi

mkdir -p "${WORK_DIR}"
exec "${MIHOMO_BIN}" -d "${WORK_DIR}" -f "${CONFIG_PATH}"

