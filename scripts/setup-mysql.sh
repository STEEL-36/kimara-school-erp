#!/usr/bin/env bash
# One-time: start Docker MySQL, wait until ready, apply migrations.
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
ENV_FILE="${ROOT}/school_erp_server/.env"

if [[ -f "$ENV_FILE" ]]; then
  set -a
  # shellcheck disable=SC1091
  source "$ENV_FILE"
  set +a
fi

if ! command -v docker >/dev/null 2>&1; then
  echo "ERROR: docker is required. Install Docker or point .env at an existing MySQL instance."
  exit 1
fi

if ! docker info >/dev/null 2>&1; then
  echo "ERROR: Docker daemon is not running. Start Docker, then re-run: ./scripts/setup-mysql.sh"
  exit 1
fi

echo "==> Starting MySQL (host port ${DB_PORT:-3307})..."
docker compose -f "${ROOT}/docker-compose.yml" up -d mysql

echo "==> Waiting for MySQL inside container..."
for i in $(seq 1 60); do
  if docker compose -f "${ROOT}/docker-compose.yml" exec -T mysql \
    mysqladmin ping -h localhost -u"${DB_USER:-school_erp_user}" -p"${DB_PASS:-school_erp_pass}" --silent 2>/dev/null; then
    echo "    MySQL ready"
    break
  fi
  sleep 2
  if [[ "$i" -eq 60 ]]; then
    echo "ERROR: MySQL did not become ready. Check: docker logs school_erp_mysql"
    exit 1
  fi
done

export DB_HOST="${DB_HOST:-127.0.0.1}"
export DB_PORT="${DB_PORT:-3307}"
"${ROOT}/scripts/apply-migrations.sh"

echo ""
echo "==> Setup complete"
echo "    Database: ${DB_NAME:-school_erp} @ ${DB_HOST}:${DB_PORT}"
echo "    Next: create your admin user in MySQL, then:"
echo "      ./scripts/start-all.sh"
