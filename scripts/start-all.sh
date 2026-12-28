#!/usr/bin/env bash
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
API_PORT="${API_PORT:-8080}"
WEB_PORT="${WEB_PORT:-7357}"
API_URL="http://127.0.0.1:${API_PORT}"

if [[ -f "${ROOT}/school_erp_server/.env" ]]; then
  set -a
  # shellcheck disable=SC1091
  source "${ROOT}/school_erp_server/.env"
  set +a
fi

API_PID=""
if curl -sf "${API_URL}/health" >/dev/null 2>&1; then
  echo "==> API already running at ${API_URL} (skipping start)"
else
  if command -v ss >/dev/null 2>&1 && ss -ltn "sport = :${API_PORT}" 2>/dev/null | grep -q LISTEN; then
    echo "Port ${API_PORT} is in use but ${API_URL}/health did not respond."
    echo "Stop the process on that port or fix the API, then retry."
    exit 1
  fi
  echo "==> School ERP — starting API on ${API_URL}"
  echo "    USE_MYSQL_REPOSITORIES=${USE_MYSQL_REPOSITORIES:-false}"
  cd "${ROOT}/school_erp_server"
  dart run bin/main.dart &
  API_PID=$!
  cd "${ROOT}"

  echo "==> Waiting for API health..."
  for i in $(seq 1 30); do
    if curl -sf "${API_URL}/health" >/dev/null 2>&1; then
      echo "    API ready"
      break
    fi
    sleep 1
    if [[ "$i" -eq 30 ]]; then
      echo "API did not start. Check port ${API_PORT} and server logs."
      [[ -n "${API_PID}" ]] && kill "${API_PID}" 2>/dev/null || true
      exit 1
    fi
  done
fi

cleanup() {
  if [[ -n "${API_PID}" ]]; then
    echo "==> Stopping API (pid ${API_PID})"
    kill "${API_PID}" 2>/dev/null || true
  fi
}
trap cleanup INT TERM

echo "==> Starting Flutter web on http://127.0.0.1:${WEB_PORT}"
cd "${ROOT}/school_erp_app"
flutter run -d web-server \
  --web-port="${WEB_PORT}" \
  --web-hostname=127.0.0.1 \
  --dart-define=API_BASE_URL="${API_URL}"
