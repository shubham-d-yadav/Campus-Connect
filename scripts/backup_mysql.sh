#!/usr/bin/env bash
set -euo pipefail
umask 077

# Usage:
#   MYSQL_HOST=... MYSQL_PORT=3306 MYSQL_DB=campusconnect_db MYSQL_USER=... MYSQL_PASSWORD=... ./scripts/backup_mysql.sh [output_dir]
# Security: Keep backups on the server only (chmod 600); never commit or download to developer laptops.

MYSQL_HOST="${MYSQL_HOST:-127.0.0.1}"
MYSQL_PORT="${MYSQL_PORT:-3306}"
MYSQL_DB="${MYSQL_DB:-campusconnect_db}"
MYSQL_USER="${MYSQL_USER:?MYSQL_USER is required}"
MYSQL_PASSWORD="${MYSQL_PASSWORD:?MYSQL_PASSWORD is required}"
OUT_DIR="${1:-./backups}"

mkdir -p "$OUT_DIR"
STAMP="$(date -u +%Y%m%dT%H%M%SZ)"
OUT_FILE="${OUT_DIR}/campusconnect_${STAMP}.sql.gz"

MYSQL_PWD="$MYSQL_PASSWORD" mysqldump \
  --host="$MYSQL_HOST" \
  --port="$MYSQL_PORT" \
  --user="$MYSQL_USER" \
  --single-transaction \
  --routines \
  --triggers \
  --set-gtid-purged=OFF \
  "$MYSQL_DB" | gzip -c > "$OUT_FILE"

sha256sum "$OUT_FILE" > "${OUT_FILE}.sha256"
chmod 600 "$OUT_FILE" "${OUT_FILE}.sha256"
echo "Backup created: $OUT_FILE"
