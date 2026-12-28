#!/usr/bin/env bash
# Start MySQL via Docker and run the API with persistent repositories.
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"

echo "==> Starting MySQL (Docker)..."
docker compose -f "${ROOT}/docker-compose.yml" up -d mysql

echo "==> Waiting for MySQL..."
for i in $(seq 1 40); do
  if docker compose -f "${ROOT}/docker-compose.yml" exec -T mysql mysqladmin ping -h localhost -uschool_erp_user -pschool_erp_pass --silent 2>/dev/null; then
    echo "    MySQL ready"
    break
  fi
  sleep 2
  if [[ "$i" -eq 40 ]]; then
    echo "MySQL did not become ready in time."
    exit 1
  fi
done

echo "==> Applying catalog schema/seed (safe if already applied)..."
docker compose -f "${ROOT}/docker-compose.yml" exec -T mysql mysql -uschool_erp_user -pschool_erp_pass school_erp 2>/dev/null <<'SQL' || true
CREATE TABLE IF NOT EXISTS erp_catalog_records (
  id VARCHAR(64) PRIMARY KEY,
  resource_type VARCHAR(64) NOT NULL,
  data_json TEXT NOT NULL,
  created_at DATETIME NOT NULL,
  updated_at DATETIME NOT NULL,
  INDEX idx_catalog_resource (resource_type)
);
CREATE TABLE IF NOT EXISTS audit_events (
  id CHAR(36) PRIMARY KEY,
  actor_user_id VARCHAR(64) NOT NULL,
  actor_role VARCHAR(64) NOT NULL,
  action VARCHAR(64) NOT NULL,
  resource_type VARCHAR(64) NOT NULL,
  resource_id VARCHAR(64) NULL,
  before_json TEXT NULL,
  after_json TEXT NULL,
  metadata_json TEXT NULL,
  created_at DATETIME NOT NULL,
  INDEX idx_audit_created_at (created_at),
  INDEX idx_audit_actor (actor_user_id),
  INDEX idx_audit_action (action),
  INDEX idx_audit_resource (resource_type)
);
CREATE TABLE IF NOT EXISTS login_attempts (
  lock_key VARCHAR(255) PRIMARY KEY,
  failure_count INT NOT NULL DEFAULT 0,
  first_failure_at DATETIME NULL,
  last_failure_at DATETIME NULL,
  lock_until DATETIME NULL,
  updated_at DATETIME NOT NULL
);
SQL

docker compose -f "${ROOT}/docker-compose.yml" exec -T mysql mysql -uschool_erp_user -pschool_erp_pass school_erp < "${ROOT}/school_erp_server/sql/seed_catalog.sql" 2>/dev/null || true

echo "==> Applying migrations..."
DB_HOST=127.0.0.1 DB_PORT=3307 "${ROOT}/scripts/apply-migrations.sh"

echo "==> Starting API with USE_MYSQL_REPOSITORIES=true..."
cd "${ROOT}/school_erp_server"
export USE_MYSQL_REPOSITORIES=true
export DB_HOST=127.0.0.1
export DB_PORT=3307
export DB_NAME=school_erp
export DB_USER=school_erp_user
export DB_PASS=school_erp_pass

dart run bin/main.dart
