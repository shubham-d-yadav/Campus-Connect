#!/usr/bin/env bash
set -euo pipefail

# Usage:
#   MYSQL_HOST=... MYSQL_PORT=3306 MYSQL_DB=campusconnect_restore_drill MYSQL_USER=... MYSQL_PASSWORD=... ./scripts/restore_mysql.sh <backup.sql.gz>

BACKUP_FILE="${1:?Path to .sql.gz backup file is required}"
MYSQL_HOST="${MYSQL_HOST:-127.0.0.1}"
MYSQL_PORT="${MYSQL_PORT:-3306}"
MYSQL_DB="${MYSQL_DB:?MYSQL_DB target database is required}"
MYSQL_USER="${MYSQL_USER:?MYSQL_USER is required}"
MYSQL_PASSWORD="${MYSQL_PASSWORD:?MYSQL_PASSWORD is required}"

if [ -f "${BACKUP_FILE}.sha256" ]; then
  sha256sum -c "${BACKUP_FILE}.sha256"
fi

MYSQL_PWD="$MYSQL_PASSWORD" mysql \
  --host="$MYSQL_HOST" \
  --port="$MYSQL_PORT" \
  --user="$MYSQL_USER" \
  -e "CREATE DATABASE IF NOT EXISTS \`${MYSQL_DB}\`;"

gunzip -c "$BACKUP_FILE" | MYSQL_PWD="$MYSQL_PASSWORD" mysql \
  --host="$MYSQL_HOST" \
  --port="$MYSQL_PORT" \
  --user="$MYSQL_USER" \
  "$MYSQL_DB"

echo "Restore completed into database: $MYSQL_DB"
