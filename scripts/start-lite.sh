#!/usr/bin/env bash
# Low-RAM startup: API + pre-built web (no "flutter run" compile).
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
API_PORT="${API_PORT:-8080}"
WEB_PORT="${WEB_PORT:-7357}"
API_URL="http://127.0.0.1:${API_PORT}"
WEB_URL="http://127.0.0.1:${WEB_PORT}"
WEB_DIR="${ROOT}/school_erp_app/build/web"

if [[ ! -f "${WEB_DIR}/main.dart.js" ]]; then
  echo "Missing ${WEB_DIR}/main.dart.js"
  echo "Build once: ./scripts/rebuild-web.sh"
  exit 1
fi

if ! grep -q 'system-owner/dashboard' "${WEB_DIR}/main.dart.js" 2>/dev/null; then
  echo "ERROR: build/web is outdated (UI fixes not compiled in)."
  echo "Run:  ./scripts/rebuild-web.sh"
  echo "Then: ./scripts/restart-lite.sh"
  exit 1
fi

if [[ -f "${ROOT}/school_erp_server/.env" ]]; then
  set -a
  # shellcheck disable=SC1091
  source "${ROOT}/school_erp_server/.env"
  set +a
fi

_port_in_use() {
  command -v ss >/dev/null 2>&1 && ss -ltn "sport = :$1" 2>/dev/null | grep -q LISTEN
}

API_PID=""
WEB_PID=""

cleanup() {
  [[ -n "${WEB_PID}" ]] && kill "${WEB_PID}" 2>/dev/null || true
  [[ -n "${API_PID}" ]] && kill "${API_PID}" 2>/dev/null || true
}
trap cleanup INT TERM

if curl -sf "${API_URL}/health" >/dev/null 2>&1; then
  echo "==> API already running at ${API_URL}"
else
  if _port_in_use "${API_PORT}"; then
    echo "Port ${API_PORT} is in use but ${API_URL}/health did not respond."
    echo "Stop it: fuser -k ${API_PORT}/tcp 2>/dev/null || true"
    exit 1
  fi
  echo "==> Starting API on ${API_URL}"
  cd "${ROOT}/school_erp_server"
  dart run bin/main.dart &
  API_PID=$!
  cd "${ROOT}"
  for i in $(seq 1 30); do
    curl -sf "${API_URL}/health" >/dev/null 2>&1 && break
    sleep 1
    [[ "$i" -eq 30 ]] && { echo "API failed to start."; exit 1; }
  done
  echo "    API ready"
fi

if curl -sf "${WEB_URL}/" >/dev/null 2>&1; then
  echo "==> Web already running at ${WEB_URL}"
else
  if _port_in_use "${WEB_PORT}"; then
    echo "Port ${WEB_PORT} is in use but ${WEB_URL} did not respond."
    echo "Stop it: fuser -k ${WEB_PORT}/tcp 2>/dev/null || true"
    exit 1
  fi
  echo "==> Serving pre-built web on ${WEB_URL}"
  echo "    (no flutter compile — use start-all.sh only when changing Dart UI)"
  cd "${WEB_DIR}"
  python3 -m http.server "${WEB_PORT}" --bind 127.0.0.1 &
  WEB_PID=$!
  cd "${ROOT}"
fi

echo ""
echo "Open: ${WEB_URL}"
echo "Platform dashboard: ${WEB_URL}/system-owner/dashboard"

if [[ -z "${WEB_PID}" && -z "${API_PID}" ]]; then
  echo ""
  echo "Stack already running. Fresh restart (stop + start, low RAM):"
  echo "  ./scripts/restart-lite.sh"
  exit 0
fi

echo "Press Ctrl+C to stop processes this script started."

if [[ -n "${WEB_PID}" ]]; then
  wait "${WEB_PID}"
elif [[ -n "${API_PID}" ]]; then
  wait "${API_PID}"
fi
