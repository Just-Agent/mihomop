#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
BIN_DIR="${ROOT_DIR}/bin"
VERSION="${MIHOMO_VERSION:-latest}"

mkdir -p "${BIN_DIR}"

if ! command -v curl >/dev/null 2>&1; then
  echo "curl is required." >&2
  exit 1
fi

if [[ "${VERSION}" == "latest" ]]; then
  API_URL="https://api.github.com/repos/MetaCubeX/mihomo/releases/latest"
else
  API_URL="https://api.github.com/repos/MetaCubeX/mihomo/releases/tags/${VERSION}"
fi

ASSET_URL="$(
  curl -fsSL "${API_URL}" |
    grep -Eo 'https://[^"]+mihomo-linux-amd64[^"]+\.gz' |
    head -n 1
)"

if [[ -z "${ASSET_URL}" ]]; then
  echo "Could not find a linux-amd64 Mihomo asset for ${VERSION}." >&2
  exit 1
fi

TMP_GZ="$(mktemp)"
curl -fL "${ASSET_URL}" -o "${TMP_GZ}"
gzip -dc "${TMP_GZ}" > "${BIN_DIR}/mihomo"
rm -f "${TMP_GZ}"
chmod +x "${BIN_DIR}/mihomo"

echo "Installed ${BIN_DIR}/mihomo"

