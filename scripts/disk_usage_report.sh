#!/usr/bin/env bash
#
# disk_usage_report.sh - Report the largest directories under a given path.
#
# Usage: ./disk_usage_report.sh [path] [top_n]
#   path  : directory to scan (default: current directory)
#   top_n : how many entries to show (default: 10)
#
set -euo pipefail

PATH_TO_SCAN="${1:-.}"
TOP_N="${2:-10}"

[[ -d "${PATH_TO_SCAN}" ]] || { echo "[ERROR] Not a directory: ${PATH_TO_SCAN}" >&2; exit 2; }

echo "==================================================="
echo " Disk usage report for: ${PATH_TO_SCAN}"
echo " Top ${TOP_N} directories by size - $(date)"
echo "==================================================="

du -h --max-depth=1 "${PATH_TO_SCAN}" 2>/dev/null | sort -rh | head -n "$((TOP_N + 1))"
