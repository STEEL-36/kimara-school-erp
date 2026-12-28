#!/usr/bin/env bash
# Apply school_erp_server SQL migrations in order (skips payment migration 022 by default).
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
MIG_DIR="${ROOT}/school_erp_server/sql/migrations"
ENV_FILE="${ROOT}/school_erp_server/.env"

if [[ -f "$ENV_FILE" ]]; then
  set -a
  # shellcheck disable=SC1091
  source "$ENV_FILE"
  set +a
fi

DB_HOST="${DB_HOST:-127.0.0.1}"
DB_PORT="${DB_PORT:-3307}"
DB_NAME="${DB_NAME:-school_erp}"
DB_USER="${DB_USER:-school_erp_user}"
DB_PASS="${DB_PASS:-school_erp_pass}"

INCLUDE_PAYMENTS="${INCLUDE_PAYMENTS:-false}"

mysql_cmd() {
  mysql -h "$DB_HOST" -P "$DB_PORT" -u "$DB_USER" -p"$DB_PASS" "$DB_NAME" "$@"
}

echo "==> Waiting for MySQL at ${DB_HOST}:${DB_PORT}..."
for i in $(seq 1 40); do
  if mysql_cmd -e "SELECT 1" >/dev/null 2>&1; then
    echo "    MySQL ready"
    break
  fi
  sleep 2
  if [[ "$i" -eq 40 ]]; then
    echo "ERROR: MySQL not reachable. Start it with: docker compose up -d mysql"
    exit 1
  fi
done

echo "==> Applying migrations from ${MIG_DIR}"
for f in $(ls "$MIG_DIR"/*.sql | sort); do
  base="$(basename "$f")"
  if [[ "$base" == "022_payment_transactions.sql" && "$INCLUDE_PAYMENTS" != "true" ]]; then
    echo "    skip $base (set INCLUDE_PAYMENTS=true to apply)"
    continue
  fi
  echo "    -> $base"
  set +e
  err="$(mysql_cmd <"$f" 2>&1)"
  code=$?
  set -e
  if [[ "$code" -ne 0 ]]; then
    if echo "$err" | grep -qE 'ERROR (1060|1061|1050|1062)'; then
      echo "       (already applied — skipped)"
    else
      echo "$err" >&2
      exit 1
    fi
  fi
done

echo "==> Done. Create your admin user, then run ./scripts/start-all.sh"
