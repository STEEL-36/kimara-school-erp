#!/bin/bash
# Applies incremental SQL migrations on first Docker MySQL boot (after 01-init.sql).
set -euo pipefail

MIGRATIONS_DIR="/migrations"
if [[ ! -d "$MIGRATIONS_DIR" ]]; then
  echo "No migrations mount at $MIGRATIONS_DIR — skipping"
  exit 0
fi

echo "Applying SQL migrations from $MIGRATIONS_DIR"
for f in $(ls "$MIGRATIONS_DIR"/*.sql 2>/dev/null | sort); do
  base="$(basename "$f")"
  if [[ "$base" == "022_payment_transactions.sql" ]]; then
    echo "  skip $base (optional payments migration)"
    continue
  fi
  echo "  -> $base"
  mysql -u"${MYSQL_USER}" -p"${MYSQL_PASSWORD}" "${MYSQL_DATABASE}" <"$f" || {
    code=$?
    echo "  warning: migration $base exited $code (may already be applied)"
  }
done
echo "Migrations pass complete"
