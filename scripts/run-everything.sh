#!/usr/bin/env bash
# Run tests, free ports, start API + Flutter web.
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
API_PORT="${API_PORT:-8080}"
WEB_PORT="${WEB_PORT:-7357}"

echo "==> Server tests"
cd "${ROOT}/school_erp_server"
dart test

echo "==> Free ports ${API_PORT} / ${WEB_PORT}"
fuser -k "${API_PORT}/tcp" 2>/dev/null || true
fuser -k "${WEB_PORT}/tcp" 2>/dev/null || true
sleep 1

echo "==> Starting stack (API + Flutter web)"
exec "${ROOT}/scripts/start-all.sh"
