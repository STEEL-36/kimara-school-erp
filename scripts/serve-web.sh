#!/usr/bin/env bash
# Serve a pre-built web app (use after: cd school_erp_app && flutter build web)
set -euo pipefail
ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
BUILD_DIR="$ROOT_DIR/school_erp_app/build/web"
PORT="${PORT:-7357}"

if [[ ! -f "$BUILD_DIR/index.html" ]]; then
  echo "Building web app first..."
  (cd "$ROOT_DIR/school_erp_app" && flutter build web)
fi

echo "Serving School ERP at http://127.0.0.1:$PORT"
echo "Start API separately: cd school_erp_server && dart run bin/main.dart"
cd "$BUILD_DIR"
python3 -m http.server "$PORT"
