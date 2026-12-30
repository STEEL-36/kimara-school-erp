#!/usr/bin/env bash
# Production VPS bootstrap & update script for Kimara School ERP.
# Runs behind existing BillNasi Nginx reverse proxy on ports 80/443 via billnasi_billnasi_internal.
# Usage:
#   chmod +x scripts/deploy-vps.sh
#   ./scripts/deploy-vps.sh
# First-time install with custom domain:
#   APP_DOMAIN=chawasmati.cloud ./scripts/deploy-vps.sh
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

EXTERNAL_NETWORK="${KIMARA_EXTERNAL_NETWORK:-billnasi_billnasi_internal}"
if ! docker network inspect "$EXTERNAL_NETWORK" >/dev/null 2>&1; then
  echo "ERROR: External Docker network '${EXTERNAL_NETWORK}' does not exist." >&2
  echo "       BillNasi must provide '${EXTERNAL_NETWORK}' before deploying Kimara." >&2
  exit 1
fi

ENV_FILE="${ROOT}/.env"
if [[ ! -f "$ENV_FILE" ]]; then
  DOMAIN="${APP_DOMAIN:-}"
  if [[ -z "$DOMAIN" ]]; then
    if [[ -n "${VPS_IP:-}" ]]; then
      ORIGIN="http://${VPS_IP}"
    else
      VPS_IP_DETECTED="$(curl -fsS https://api.ipify.org 2>/dev/null || hostname -I | awk '{print $1}')"
      ORIGIN="http://${VPS_IP_DETECTED}"
    fi
  else
    ORIGIN="https://${DOMAIN}"
  fi

  rand_secret() {
    openssl rand -hex 24 2>/dev/null || tr -dc 'A-Za-z0-9' </dev/urandom | head -c 40
  }

  cat > "$ENV_FILE" <<EOF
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
  echo "==> Generated ${ENV_FILE} (CORS_ALLOWED_ORIGINS=${ORIGIN})"
else
  echo "==> Using existing ${ENV_FILE}"
fi

set -a
# shellcheck source=/dev/null
source "$ENV_FILE"
set +a

COMPOSE_FILES=(-f docker-compose.yml -f docker-compose.prod.yml)
KIMARA_SERVICES=(mysql redis server flutter_web prometheus db_backup)

# Clean up only the removed Kimara Caddy container if present from an older deployment.
if docker ps -a --format '{{.Names}}' | grep -qx 'school_erp_caddy'; then
  echo "==> Removing legacy school_erp_caddy container (BillNasi Nginx handles 80/443)..."
  docker rm -f school_erp_caddy >/dev/null
fi

echo "==> Validating Kimara production Compose configuration..."
docker compose "${COMPOSE_FILES[@]}" config -q

echo "==> Building Kimara images (server, flutter_web)..."
docker compose "${COMPOSE_FILES[@]}" build server flutter_web

echo "==> Updating Kimara production services without touching BillNasi containers..."
docker compose "${COMPOSE_FILES[@]}" up -d --remove-orphans "${KIMARA_SERVICES[@]}"

wait_for_healthy() {
  local container="$1"
  local max_attempts="${2:-40}"
  local status=""
  for _ in $(seq 1 "$max_attempts"); do
    status="$(docker inspect -f '{{if .State.Health}}{{.State.Health.Status}}{{else}}{{.State.Status}}{{end}}' "$container" 2>/dev/null || echo "missing")"
    if [[ "$status" == "healthy" ]]; then
      echo "    [OK] ${container} is healthy"
      return 0
    fi
    if [[ "$status" == "exited" || "$status" == "dead" || "$status" == "missing" ]]; then
      echo "ERROR: Container '${container}' is '${status}'." >&2
      docker logs --tail 50 "$container" >&2 || true
      return 1
    fi
    sleep 3
  done
  echo "ERROR: Timed out waiting for '${container}' to become healthy (last status: ${status})." >&2
  docker logs --tail 50 "$container" >&2 || true
  return 1
}

verify_network_alias() {
  local container="$1"
  local expected_alias="$2"
  local aliases
  aliases="$(docker inspect -f "{{with index .NetworkSettings.Networks \"${EXTERNAL_NETWORK}\"}}{{range .Aliases}}{{.}} {{end}}{{end}}" "$container" 2>/dev/null || true)"
  if ! grep -qw "$expected_alias" <<<"$aliases"; then
    echo "ERROR: Container '${container}' is missing alias '${expected_alias}' on '${EXTERNAL_NETWORK}' (got: '${aliases}')." >&2
    return 1
  fi
  echo "    [OK] ${container} reachable on ${EXTERNAL_NETWORK} as ${expected_alias}"
}

verify_no_public_ports() {
  local container="$1"
  local bound_ports
  bound_ports="$(docker port "$container" 2>/dev/null || true)"
  if [[ -n "$bound_ports" ]]; then
    echo "ERROR: Expected '${container}' ports to stay private, but found published ports:" >&2
    echo "$bound_ports" >&2
    return 1
  fi
  echo "    [OK] ${container} ports remain private"
}

echo "==> Running Kimara deployment health checks..."
wait_for_healthy school_erp_mysql 40
wait_for_healthy school_erp_redis 30
wait_for_healthy school_erp_server 40
wait_for_healthy school_erp_flutter_web 30

if ! docker exec school_erp_server curl -fsS http://127.0.0.1:8080/health/live >/dev/null 2>&1 || \
   ! docker exec school_erp_server curl -fsS http://127.0.0.1:8080/health/ready >/dev/null 2>&1; then
  echo "ERROR: Kimara backend API failed internal /health/live or /health/ready check." >&2
  docker logs --tail 50 school_erp_server >&2 || true
  exit 1
fi
echo "    [OK] Backend API /health/live and /health/ready passed (kimara-api:8080)"

if ! docker exec school_erp_flutter_web wget -q -O /dev/null http://127.0.0.1/index.html || \
   ! docker exec school_erp_flutter_web wget -q -O /dev/null http://127.0.0.1/health; then
  echo "ERROR: Kimara frontend failed Nginx /index.html or /health proxy check." >&2
  docker logs --tail 50 school_erp_flutter_web >&2 || true
  exit 1
fi
echo "    [OK] Frontend web & API proxy check passed (kimara-web:80)"

verify_network_alias school_erp_flutter_web kimara-web
verify_network_alias school_erp_server kimara-api
verify_no_public_ports school_erp_mysql
verify_no_public_ports school_erp_redis
verify_no_public_ports school_erp_server
verify_no_public_ports school_erp_flutter_web

echo ""
# Bootstrap Platform System Owner only when users table is completely empty.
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
echo "Deployment complete!"
echo "  Internal frontend: http://kimara-web (network: ${EXTERNAL_NETWORK})"
echo "  Internal backend:  http://kimara-api:8080 (network: ${EXTERNAL_NETWORK})"
echo "  Public origin(s):  ${CORS_ALLOWED_ORIGINS}"
