#!/usr/bin/env bash
# One-time / after UI changes: compile Flutter web into build/web (heavy on RAM).
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
API_URL="${API_BASE_URL:-http://127.0.0.1:8080}"

echo "==> Building Flutter web (this uses a lot of RAM — close extra apps)"
echo "    API_BASE_URL=${API_URL}"
cd "${ROOT}/school_erp_app"
flutter build web --dart-define=API_BASE_URL="${API_URL}"

if grep -q 'system-owner/dashboard' "${ROOT}/school_erp_app/build/web/main.dart.js"; then
  echo "==> Build OK (platform dashboard route included)"
else
  echo "WARN: Build finished but expected routes may be missing — check compile output." >&2
fi

echo ""
echo "Restart stack: ./scripts/restart-lite.sh"
