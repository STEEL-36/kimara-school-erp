#!/usr/bin/env bash
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
API_PORT="${API_PORT:-8080}"
API_URL="http://127.0.0.1:${API_PORT}"

echo "==> Starting School ERP API on ${API_URL}"
cd "${ROOT}/school_erp_server"
exec dart run bin/main.dart
