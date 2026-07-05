#!/usr/bin/env bash
#
# db_backup.sh - Timestamped PostgreSQL backup with retention pruning.
#
# Usage: ./db_backup.sh <db_name> <backup_dir> <retention_count>
#
# Requires: pg_dump on PATH. Connection settings can be provided via the
# standard PG* environment variables (PGHOST, PGUSER, PGPASSWORD, ...).
#
set -euo pipefail

if [[ $# -ne 3 ]]; then
    echo "Usage: $0 <db_name> <backup_dir> <retention_count>" >&2
    exit 2
fi

DB_NAME="$1"
BACKUP_DIR="$2"
RETENTION="$3"

mkdir -p "${BACKUP_DIR}"
TS="$(date +%Y%m%d_%H%M%S)"
OUT="${BACKUP_DIR}/${DB_NAME}_${TS}.sql.gz"

echo "[INFO] Backing up database '${DB_NAME}' -> ${OUT}"
pg_dump "${DB_NAME}" | gzip > "${OUT}"

echo "[INFO] Pruning old backups (keeping newest ${RETENTION})"
# shellcheck disable=SC2012
ls -1t "${BACKUP_DIR}/${DB_NAME}_"*.sql.gz 2>/dev/null | tail -n +"$((RETENTION + 1))" | while read -r old; do
    echo "[INFO] Removing ${old}"
    rm -f "${old}"
done

echo "[OK] Backup complete: ${OUT}"
