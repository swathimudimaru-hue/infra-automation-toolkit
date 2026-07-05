#!/usr/bin/env bash
#
# cleanup_logs.sh - Delete log files older than a retention window.
#
# Usage: ./cleanup_logs.sh <log_dir> <days>
#
set -euo pipefail

if [[ $# -ne 2 ]]; then
    echo "Usage: $0 <log_dir> <days>" >&2
    exit 2
fi

LOG_DIR="$1"
DAYS="$2"

[[ -d "${LOG_DIR}" ]] || { echo "[ERROR] Directory not found: ${LOG_DIR}" >&2; exit 2; }

echo "[INFO] Removing *.log files older than ${DAYS} day(s) in ${LOG_DIR}"

count=$(find "${LOG_DIR}" -type f -name "*.log" -mtime +"${DAYS}" | wc -l)
find "${LOG_DIR}" -type f -name "*.log" -mtime +"${DAYS}" -print -delete

echo "[OK] Removed ${count} old log file(s)."
