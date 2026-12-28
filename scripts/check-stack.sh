#!/usr/bin/env bash
set -euo pipefail
API="${API_BASE_URL:-http://127.0.0.1:8080}"
WEB="${WEB_URL:-http://127.0.0.1:7357}"

echo "Checking School ERP stack..."
if curl -sf "$API/health" >/dev/null; then
  echo "[OK] API $API"
else
  echo "[FAIL] API not running at $API"
  echo "       Run: cd school_erp_server && dart run bin/main.dart"
fi

code=$(curl -sf -o /dev/null -w "%{http_code}" "$WEB/" 2>/dev/null || echo "000")
if [[ "$code" == "200" ]]; then
  echo "[OK] Flutter web $WEB"
else
  echo "[FAIL] Flutter web not on $WEB (got HTTP $code)"
  echo "       Run: cd school_erp_app && flutter run -d web-server --web-port=7357 --web-hostname=127.0.0.1 --dart-define=API_BASE_URL=$API"
fi
