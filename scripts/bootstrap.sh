#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
SERVER_DIR="$ROOT_DIR/school_erp_server"
APP_DIR="$ROOT_DIR/school_erp_app"

echo "==> school_erp bootstrap started"

if ! command -v docker >/dev/null 2>&1; then
  echo "ERROR: docker is not installed."
  exit 1
fi

if ! command -v dart >/dev/null 2>&1; then
  echo "ERROR: dart is not installed."
  exit 1
fi

if ! command -v flutter >/dev/null 2>&1; then
  echo "ERROR: flutter is not installed."
  exit 1
fi

echo "==> Preparing server env"
if [[ ! -f "$SERVER_DIR/.env" ]]; then
  cp "$SERVER_DIR/.env.example" "$SERVER_DIR/.env"
  echo "Created $SERVER_DIR/.env from .env.example"
fi

echo "==> Installing backend dependencies"
(cd "$SERVER_DIR" && dart pub get)

echo "==> Installing frontend dependencies"
(cd "$APP_DIR" && flutter pub get)

echo "==> Starting infrastructure containers"
(cd "$ROOT_DIR" && docker compose up -d mysql redis)

echo "==> Bootstrap completed"
echo "Next steps:"
echo "1) Start backend: cd school_erp_server && dart run bin/main.dart"
echo "2) Start app (web): cd school_erp_app && flutter run -d chrome"
