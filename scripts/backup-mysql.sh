#!/usr/bin/env bash
set -euo pipefail

BACKUP_DIR="${BACKUP_DIR:-/backups}"
DB_HOST="${DB_HOST:-127.0.0.1}"
DB_PORT="${DB_PORT:-3307}"
DB_NAME="${DB_NAME:-school_erp}"
DB_USER="${DB_USER:-school_erp_user}"
DB_PASS="${DB_PASS:-}"
RETENTION_DAYS="${BACKUP_RETENTION_DAYS:-14}"

mkdir -p "$BACKUP_DIR"
STAMP="$(date -u +%Y%m%d-%H%M%S)"
OUT_SQL="${BACKUP_DIR}/${DB_NAME}-${STAMP}.sql"
OUT_GZ="${OUT_SQL}.gz"

MYSQL_PWD="$DB_PASS" mysqldump \
  --host="$DB_HOST" \
  --port="$DB_PORT" \
  --user="$DB_USER" \
  --single-transaction \
  --no-tablespaces \
  --routines \
  --triggers \
  --events \
  "$DB_NAME" | gzip -9 > "$OUT_GZ"

sha256sum "$OUT_GZ" > "${OUT_GZ}.sha256"
echo "Backup written: ${OUT_GZ} ($(wc -c < "$OUT_GZ") bytes)"

find "$BACKUP_DIR" -type f \( -name "${DB_NAME}-*.sql.gz" -o -name "${DB_NAME}-*.sql.gz.sha256" \) -mtime "+${RETENTION_DAYS}" -delete
