#!/usr/bin/env bash
# Create Platform System Owner (superAdmin) in MySQL from the terminal.
#
# Usage:
#   ./scripts/create-system-owner.sh
#   ./scripts/create-system-owner.sh owner@dello.tz 'YourPassword1' 'Platform Owner'
#   EMAIL=owner@x.tz PASSWORD=secret ./scripts/create-system-owner.sh
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
SERVER="${ROOT}/school_erp_server"
for ENV_FILE in "${ROOT}/.env" "${SERVER}/.env"; do
  if [[ -f "$ENV_FILE" ]]; then
    set -a
    # shellcheck disable=SC1091
    source "$ENV_FILE"
    set +a
  fi
done

DB_HOST="${DB_HOST:-127.0.0.1}"
DB_PORT="${DB_PORT:-3307}"
DB_NAME="${DB_NAME:-school_erp}"
DB_USER="${DB_USER:-school_erp_user}"
DB_PASS="${DB_PASS:-school_erp_pass}"

EMAIL="${1:-${EMAIL:-}}"
PASSWORD="${2:-${PASSWORD:-}}"
FULL_NAME="${3:-${FULL_NAME:-Platform System Owner}}"
USER_ID="${USER_ID:-owner-001}"

if [[ -z "$EMAIL" ]]; then
  read -r -p "System owner email: " EMAIL
fi
if [[ -z "$PASSWORD" ]]; then
  read -r -s -p "Password: " PASSWORD
  echo
  read -r -s -p "Confirm password: " PASSWORD2
  echo
  if [[ "$PASSWORD" != "$PASSWORD2" ]]; then
    echo "ERROR: Passwords do not match." >&2
    exit 1
  fi
fi
if [[ -z "$PASSWORD" ]]; then
  echo "ERROR: Password is required." >&2
  exit 1
fi

echo "==> Generating bcrypt hash..."
if docker ps --format '{{.Names}}' 2>/dev/null | grep -qx 'school_erp_server'; then
  HASH="$(docker exec school_erp_server /app/bin/hash_password "$PASSWORD")"
else
  HASH="$(cd "$SERVER" && dart run tool/hash_password.dart "$PASSWORD")"
fi

# Escape single quotes for SQL
EMAIL_SQL="${EMAIL//\'/\'\'}"
NAME_SQL="${FULL_NAME//\'/\'\'}"
HASH_SQL="${HASH//\'/\'\'}"

SQL_FILE="$(mktemp)"
trap 'rm -f "$SQL_FILE"' EXIT

cat >"$SQL_FILE" <<EOF
USE ${DB_NAME};

SET @user_id = '${USER_ID}';
SET @email = '${EMAIL_SQL}';
SET @password_hash = '${HASH_SQL}';
SET @full_name = '${NAME_SQL}';

INSERT INTO users (id, email, password_hash, full_name, is_active, created_at, updated_at)
VALUES (@user_id, @email, @password_hash, @full_name, 1, NOW(), NOW())
ON DUPLICATE KEY UPDATE email = VALUES(email), password_hash = VALUES(password_hash), full_name = VALUES(full_name), is_active = 1, updated_at = NOW();

INSERT INTO user_roles (id, user_id, role_id, created_at)
SELECT UUID(), @user_id, r.id, NOW()
FROM roles r
WHERE r.code = 'superAdmin'
ON DUPLICATE KEY UPDATE user_id = user_id;
EOF

run_mysql() {
  if docker ps --format '{{.Names}}' 2>/dev/null | grep -qx 'school_erp_mysql'; then
    docker exec -i school_erp_mysql mysql -u "$DB_USER" -p"$DB_PASS" "$DB_NAME" "$@"
  else
    mysql -h "$DB_HOST" -P "$DB_PORT" -u "$DB_USER" -p"$DB_PASS" "$DB_NAME" "$@"
  fi
}

echo "==> Writing user to MySQL..."
if ! run_mysql <"$SQL_FILE"; then
  echo "ERROR: MySQL failed. Is Docker MySQL running? Try: docker compose up -d mysql" >&2
  exit 1
fi

echo "==> Verifying..."
run_mysql -e "
  SELECT u.id, u.email, u.full_name, r.code AS role
  FROM users u
  JOIN user_roles ur ON ur.user_id = u.id
  JOIN roles r ON r.id = ur.role_id
  WHERE u.id = '${USER_ID}';
"

echo ""
echo "System owner created."
echo "  Email:    ${EMAIL}"
echo "  Role:     superAdmin (System Owner)"
echo "  Login at: http://127.0.0.1:7357  →  System Owner → Schools"
echo ""
echo "Start stack: ./scripts/start-all.sh"
