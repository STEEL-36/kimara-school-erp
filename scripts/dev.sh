#!/usr/bin/env bash
# Run School ERP stack from one terminal: API server + Flutter app.
# Optional: Docker MySQL/Redis with --docker
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
SERVER_DIR="$ROOT_DIR/school_erp_server"
APP_DIR="$ROOT_DIR/school_erp_app"
LOG_DIR="$ROOT_DIR/.logs"
SERVER_LOG="$LOG_DIR/server.log"

DEVICE="${FLUTTER_DEVICE:-chrome}"
WEB_PORT="${WEB_PORT:-7357}"
API_URL="${API_BASE_URL:-http://127.0.0.1:8080}"
WITH_DOCKER=false
SERVER_PID=""

usage() {
  cat <<'EOF'
Usage: ./scripts/dev.sh [options]

Starts the backend API in the background, waits until /health responds,
then runs the Flutter app in the foreground. Press Ctrl+C to stop both.

Options:
  --docker          Start MySQL + Redis via docker compose (optional)
  --device=NAME     Flutter device (default: chrome). Examples: linux, web-server
  --api-url=URL     API base URL (default: http://localhost:8080)
  -h, --help        Show this help

Examples:
  ./scripts/dev.sh
  ./scripts/dev.sh --device=linux
  ./scripts/dev.sh --docker
  FLUTTER_DEVICE=chrome ./scripts/dev.sh

EOF
}

for arg in "$@"; do
  case "$arg" in
    --docker) WITH_DOCKER=true ;;
    --device=*) DEVICE="${arg#*=}" ;;
    --api-url=*) API_URL="${arg#*=}" ;;
    -h|--help)
      usage
      exit 0
      ;;
    *)
      echo "Unknown option: $arg" >&2
      usage >&2
      exit 1
      ;;
  esac
done

cleanup() {
  if [[ -n "${SERVER_PID:-}" ]] && kill -0 "$SERVER_PID" 2>/dev/null; then
    echo ""
    echo "==> Stopping API server (pid $SERVER_PID)"
    kill "$SERVER_PID" 2>/dev/null || true
    wait "$SERVER_PID" 2>/dev/null || true
  fi
}
trap cleanup EXIT INT TERM

require_cmd() {
  if ! command -v "$1" >/dev/null 2>&1; then
    echo "ERROR: '$1' not found. Install it and try again." >&2
    exit 1
  fi
}

require_cmd dart
require_cmd flutter
require_cmd curl

mkdir -p "$LOG_DIR"

if [[ ! -f "$SERVER_DIR/.env" ]]; then
  cp "$SERVER_DIR/.env.example" "$SERVER_DIR/.env"
  echo "==> Created school_erp_server/.env"
fi

if $WITH_DOCKER; then
  require_cmd docker
  echo "==> Starting MySQL + Redis (docker compose)"
  (cd "$ROOT_DIR" && docker compose up -d mysql redis)
  # Local dart process must reach MySQL on the host, not the docker network alias.
  if grep -q '^DB_HOST=mysql' "$SERVER_DIR/.env" 2>/dev/null; then
    echo "==> Tip: set DB_HOST=127.0.0.1 in school_erp_server/.env when API runs on host"
  fi
fi

echo "==> Installing dependencies"
(cd "$SERVER_DIR" && dart pub get)
(cd "$APP_DIR" && flutter pub get)

echo "==> Starting API server (log: $SERVER_LOG)"
: >"$SERVER_LOG"
(cd "$SERVER_DIR" && dart run bin/main.dart >>"$SERVER_LOG" 2>&1) &
SERVER_PID=$!

echo "==> Waiting for API at $API_URL/health"
ready=false
for _ in $(seq 1 45); do
  if curl -sf "$API_URL/health" >/dev/null 2>&1; then
    ready=true
    break
  fi
  if ! kill -0 "$SERVER_PID" 2>/dev/null; then
    echo "ERROR: API process exited. Last log lines:" >&2
    tail -n 30 "$SERVER_LOG" >&2 || true
    exit 1
  fi
  sleep 1
done

if ! $ready; then
  echo "ERROR: API did not become ready in time. See $SERVER_LOG" >&2
  tail -n 30 "$SERVER_LOG" >&2 || true
  exit 1
fi

echo "==> API ready (pid $SERVER_PID)"
echo "==> Starting Flutter on device: $DEVICE"
echo "    Press Ctrl+C to stop API + Flutter"
echo ""

FLUTTER_ARGS=(--dart-define=API_BASE_URL="$API_URL")
if [[ "$DEVICE" == "chrome" || "$DEVICE" == "web-server" ]]; then
  FLUTTER_ARGS+=(--web-port="$WEB_PORT" --web-hostname=127.0.0.1)
  echo "==> Web URL (open this if the browser tab is blank):"
  echo "    http://127.0.0.1:$WEB_PORT"
  echo ""
fi

(cd "$APP_DIR" && flutter run -d "$DEVICE" "${FLUTTER_ARGS[@]}")
