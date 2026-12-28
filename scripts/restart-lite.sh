#!/usr/bin/env bash
# Stop API + web, optionally rebuild web, then start pre-built web (low RAM).
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
WEB_JS="${ROOT}/school_erp_app/build/web/main.dart.js"
REBUILD=false

for arg in "$@"; do
  case "$arg" in
    --rebuild|-r) REBUILD=true ;;
    -h|--help)
      echo "Usage: $0 [--rebuild]"
      echo "  --rebuild  Run flutter build web before start (needed after UI code changes)"
      exit 0
      ;;
  esac
done

"${ROOT}/scripts/stop-all.sh"

if [[ "${REBUILD}" == "true" ]]; then
  "${ROOT}/scripts/rebuild-web.sh"
elif [[ -f "${WEB_JS}" ]] && ! grep -q 'system-owner/dashboard' "${WEB_JS}" 2>/dev/null; then
  echo ""
  echo "==> Web build is OUTDATED (Platform dashboard and other fixes not in build/web)."
  echo "    Run:  ./scripts/restart-lite.sh --rebuild"
  echo "    Or:   ./scripts/rebuild-web.sh && ./scripts/restart-lite.sh"
  echo ""
  exit 1
fi

exec "${ROOT}/scripts/start-lite.sh"
