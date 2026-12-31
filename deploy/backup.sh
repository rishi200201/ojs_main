#!/usr/bin/env bash
set -euo pipefail

# Daily automated backup for BJISA OJS production deployment
BACKUP_DIR="${BACKUP_DIR:-/var/backups/bjisa-ojs}"
COMPOSE_FILE="${COMPOSE_FILE:-$(dirname "$0")/docker-compose.prod.yml}"
RETENTION_DAYS="${RETENTION_DAYS:-30}"
STAMP="$(date -u +%Y%m%dT%H%M%SZ)"

mkdir -p "$BACKUP_DIR"

echo "[$(date -u)] Starting BJISA backup ($STAMP)..."

# 1. MariaDB consistent dump
docker compose -f "$COMPOSE_FILE" exec -T db sh -c \
  'mariadb-dump --single-transaction --routines --triggers -u"$MARIADB_USER" -p"$MARIADB_PASSWORD" "$MARIADB_DATABASE"' \
  | gzip > "$BACKUP_DIR/db-${STAMP}.sql.gz"

# 2. Private submission files volume
docker compose -f "$COMPOSE_FILE" exec -T app tar -czf - -C /var/ojs files \
  > "$BACKUP_DIR/files-${STAMP}.tar.gz"

# 3. Public uploaded files volume
docker compose -f "$COMPOSE_FILE" exec -T app tar -czf - -C /var/www/html public \
  > "$BACKUP_DIR/public-${STAMP}.tar.gz"

# 4. Production config
cp "$(dirname "$0")/config.prod.inc.php" "$BACKUP_DIR/config-${STAMP}.inc.php"
chmod 600 "$BACKUP_DIR/config-${STAMP}.inc.php" "$BACKUP_DIR/db-${STAMP}.sql.gz"

# 5. Enforce retention
find "$BACKUP_DIR" -type f -mtime +"$RETENTION_DAYS" -delete

echo "[$(date -u)] Backup completed in $BACKUP_DIR"
