#!/usr/bin/env bash
# Production VPS bootstrap & update script for Kimara School ERP.
# Usage:
#   chmod +x scripts/deploy-vps.sh
#   APP_DOMAIN=erp.yourschool.tz ./scripts/deploy-vps.sh
# Or without a domain yet (HTTP over VPS IP):
#   VPS_IP=1.2.3.4 ./scripts/deploy-vps.sh
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"

if ! command -v docker >/dev/null 2>&1; then
  echo "==> Installing Docker Engine + Compose plugin..."
  curl -fsSL https://get.docker.com | sh
fi

if ! docker compose version >/dev/null 2>&1; then
  echo "ERROR: Docker Compose v2 is required." >&2
  exit 1
fi

ENV_FILE="${ROOT}/.env"
if [[ ! -f "$ENV_FILE" ]]; then
  DOMAIN="${APP_DOMAIN:-}"
  if [[ -z "$DOMAIN" ]]; then
    if [[ -n "${VPS_IP:-}" ]]; then
      DOMAIN=":80"
      ORIGIN="http://${VPS_IP}"
    else
      VPS_IP_DETECTED="$(curl -fsS https://api.ipify.org 2>/dev/null || hostname -I | awk '{print $1}')"
      DOMAIN=":80"
      ORIGIN="http://${VPS_IP_DETECTED}"
    fi
  else
    ORIGIN="https://${DOMAIN}"
  fi

  rand_secret() {
    openssl rand -hex 24 2>/dev/null || tr -dc 'A-Za-z0-9' </dev/urandom | head -c 40
  }

  cat > "$ENV_FILE" <<EOF
APP_DOMAIN=${DOMAIN}
CORS_ALLOWED_ORIGINS=${ORIGIN}
DB_NAME=school_erp
DB_USER=school_erp_user
MYSQL_ROOT_PASSWORD=$(rand_secret)
DB_PASS=$(rand_secret)
REDIS_PASSWORD=$(rand_secret)
JWT_SECRET=$(rand_secret)$(rand_secret)
BACKUP_RETENTION_DAYS=14
EOF
  chmod 600 "$ENV_FILE"
  echo "==> Generated ${ENV_FILE} (APP_DOMAIN=${DOMAIN}, CORS_ALLOWED_ORIGINS=${ORIGIN})"
else
  echo "==> Using existing ${ENV_FILE}"
fi

echo "==> Building and starting production stack..."
docker compose -f docker-compose.yml -f docker-compose.prod.yml up -d --build

echo "==> Waiting for server container health..."
for i in $(seq 1 40); do
  if docker exec school_erp_server curl -fsS http://127.0.0.1:8080/health/ready >/dev/null 2>&1; then
    echo "    API ready!"
    break
  fi
  sleep 3
  if [[ "$i" -eq 40 ]]; then
    echo "WARNING: Server health check timed out; inspect logs with: docker compose logs -f server"
  fi
done

echo ""
# Bootstrap Platform System Owner if users table is empty.
set -a; source "$ENV_FILE"; set +a
USER_COUNT="$(docker exec school_erp_mysql mysql -N -s -u "${DB_USER}" -p"${DB_PASS}" "${DB_NAME}" -e "SELECT COUNT(*) FROM users;" 2>/dev/null || echo "0")"
if [[ "${USER_COUNT}" == "0" ]]; then
  OWNER_EMAIL="${OWNER_EMAIL:-owner@kimara.tz}"
  GENERATED_PW=""
  if [[ -z "${OWNER_PASSWORD:-}" ]]; then
    OWNER_PASSWORD="Owner$(openssl rand -hex 8)!"
    GENERATED_PW="yes"
  fi
  OWNER_HASH="$(docker exec school_erp_server /app/bin/hash_password "${OWNER_PASSWORD}")"
  docker exec -i school_erp_mysql mysql -u "${DB_USER}" -p"${DB_PASS}" "${DB_NAME}" <<SQL
INSERT INTO users (id, email, password_hash, full_name, is_active, created_at, updated_at)
VALUES ('owner-001', '${OWNER_EMAIL}', '${OWNER_HASH}', 'Platform System Owner', 1, NOW(), NOW())
ON DUPLICATE KEY UPDATE email = VALUES(email), password_hash = VALUES(password_hash), is_active = 1, updated_at = NOW();
INSERT INTO user_roles (id, user_id, role_id, created_at)
SELECT UUID(), 'owner-001', r.id, NOW() FROM roles r WHERE r.code = 'superAdmin'
ON DUPLICATE KEY UPDATE user_id = user_id;
SQL
  echo "==> Created Platform System Owner:"
  echo "    Email: ${OWNER_EMAIL}"
  if [[ -n "$GENERATED_PW" ]]; then
    echo "    Temp Password: ${OWNER_PASSWORD} (save this now!)"
  fi
fi

echo ""
echo "Deployment complete! Open ${CORS_ALLOWED_ORIGINS%%,*}"
