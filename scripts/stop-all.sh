#!/usr/bin/env bash
# Stop School ERP API + web dev servers (ports only — does not touch MySQL/Docker).
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
API_PORT="${API_PORT:-8080}"
WEB_PORT="${WEB_PORT:-7357}"

_killed=0

_kill_port() {
  local port="$1"
  local label="$2"
  if ! command -v fuser >/dev/null 2>&1; then
    echo "WARN: fuser not found; cannot free port ${port}" >&2
    return
  fi
  if fuser "${port}/tcp" >/dev/null 2>&1; then
    echo "==> Stopping ${label} (port ${port})"
    fuser -k "${port}/tcp" >/dev/null 2>&1 || true
    _killed=1
  fi
}

_kill_matching() {
  local pattern="$1"
  local label="$2"
  local pids
  pids="$(pgrep -f "${pattern}" 2>/dev/null || true)"
  if [[ -n "${pids}" ]]; then
    echo "==> Stopping ${label}"
    # shellcheck disable=SC2086
    kill ${pids} 2>/dev/null || true
    _killed=1
  fi
}

echo "==> School ERP — stopping local stack (RAM-friendly, no Flutter compile)"

_kill_port "${API_PORT}" "API"
_kill_port "${WEB_PORT}" "web"

# Leftover project processes (if not bound to port yet)
_kill_matching "${ROOT}/school_erp_server.*bin/main\\.dart" "Dart API (school_erp_server)"
_kill_matching "python3 -m http.server ${WEB_PORT}" "Python static web"
_kill_matching "flutter run.*school_erp_app.*web-server" "Flutter web-server (heavy — frees RAM)"
_kill_matching "flutter_tools.*web-server.*${WEB_PORT}" "Flutter tooling on :${WEB_PORT}"

if [[ "${_killed}" -eq 0 ]]; then
  echo "    Nothing was listening on ${API_PORT} / ${WEB_PORT} (already stopped)."
else
  sleep 1
  echo "    Ports freed."
fi

echo ""
echo "MySQL (Docker) is still running — use: docker compose stop mysql  (only if you want DB down too)"
echo "Start again (light):  ./scripts/start-lite.sh"
echo "Start again (dev):    ./scripts/start-all.sh   # uses more RAM (flutter compile)"
