#!/usr/bin/env bash
set -euo pipefail

# Non-destructive backup verification drill:
# Picks the latest MySQL dump under BACKUP_DIR, checks gzip integrity,
# restores into an isolated temporary schema, validates core table row counts,
# and drops the temporary schema cleanly.

BACKUP_DIR="${BACKUP_DIR:-/opt/kimara-erp/backups}"
MYSQL_CONTAINER="${MYSQL_CONTAINER:-school_erp_mysql}"
DB_USER="${DB_USER:-root}"
DB_PASS="${DB_PASS:-${MYSQL_ROOT_PASSWORD:-}}"
VERIFY_DB="school_erp_restore_verify"

LATEST_DUMP="$(ls -1t "${BACKUP_DIR}"/*.sql.gz 2>/dev/null | head -n 1 || true)"
if [[ -z "${LATEST_DUMP}" ]]; then
  echo "ERROR: No *.sql.gz backup found in ${BACKUP_DIR}" >&2
  exit 1
fi

echo "==> Verifying gzip integrity: ${LATEST_DUMP}"
gzip -t "${LATEST_DUMP}"

if [[ -z "${DB_PASS}" ]]; then
  echo "ERROR: Set DB_PASS or MYSQL_ROOT_PASSWORD to run MySQL restore drill" >&2
  exit 1
fi

echo "==> Creating temporary verification database: ${VERIFY_DB}"
docker exec -i "${MYSQL_CONTAINER}" mysql -u"${DB_USER}" -p"${DB_PASS}" -e \
  "DROP DATABASE IF EXISTS \`${VERIFY_DB}\`; CREATE DATABASE \`${VERIFY_DB}\`;"

cleanup() {
  docker exec -i "${MYSQL_CONTAINER}" mysql -u"${DB_USER}" -p"${DB_PASS}" -e \
    "DROP DATABASE IF EXISTS \`${VERIFY_DB}\`;" >/dev/null 2>&1 || true
}
trap cleanup EXIT

echo "==> Restoring dump into ${VERIFY_DB}"
gzip -dc "${LATEST_DUMP}" | docker exec -i "${MYSQL_CONTAINER}" mysql -u"${DB_USER}" -p"${DB_PASS}" "${VERIFY_DB}"

echo "==> Checking restored table counts"
docker exec -i "${MYSQL_CONTAINER}" mysql -u"${DB_USER}" -p"${DB_PASS}" "${VERIFY_DB}" -e \
  "SELECT 'users' AS tbl, COUNT(*) AS rows_cnt FROM users
   UNION ALL SELECT 'students', COUNT(*) FROM students
   UNION ALL SELECT 'schools', COUNT(*) FROM schools;"

echo "OK: Backup restore verification succeeded for ${LATEST_DUMP}"
