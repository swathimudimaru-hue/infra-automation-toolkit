#!/usr/bin/env bash
#
# deploy_app.sh - Deploy an application artifact with backup and auto-rollback.
#
# Steps:
#   1. Back up the current deployment
#   2. Copy the new artifact into place
#   3. Restart the service and verify it comes back active
#   4. Roll back automatically if the restart fails
#
# Usage:
#   ./deploy_app.sh --artifact <path> --target <dir> --service <name>
#
set -euo pipefail

ARTIFACT=""
TARGET=""
SERVICE=""

while [[ $# -gt 0 ]]; do
    case "$1" in
        --artifact) ARTIFACT="$2"; shift 2 ;;
        --target)   TARGET="$2";   shift 2 ;;
        --service)  SERVICE="$2";  shift 2 ;;
        *) echo "Unknown option: $1" >&2; exit 2 ;;
    esac
done

if [[ -z "${ARTIFACT}" || -z "${TARGET}" || -z "${SERVICE}" ]]; then
    echo "Usage: $0 --artifact <path> --target <dir> --service <name>" >&2
    exit 2
fi

[[ -f "${ARTIFACT}" ]] || { echo "[ERROR] Artifact not found: ${ARTIFACT}" >&2; exit 2; }

TS="$(date +%Y%m%d_%H%M%S)"
BACKUP="${TARGET}.bak_${TS}"

echo "[INFO] Backing up current deployment to ${BACKUP}"
if [[ -e "${TARGET}" ]]; then
    cp -a "${TARGET}" "${BACKUP}"
fi

echo "[INFO] Deploying ${ARTIFACT} -> ${TARGET}"
cp -a "${ARTIFACT}" "${TARGET}"

echo "[INFO] Restarting service ${SERVICE}"
if sudo systemctl restart "${SERVICE}" && systemctl is-active --quiet "${SERVICE}"; then
    echo "[OK] Deployment successful; ${SERVICE} is active."
    exit 0
fi

echo "[FAIL] Service did not come back up. Rolling back..." >&2
if [[ -e "${BACKUP}" ]]; then
    rm -rf "${TARGET}"
    mv "${BACKUP}" "${TARGET}"
    sudo systemctl restart "${SERVICE}" || true
    echo "[INFO] Rolled back to previous deployment."
fi
exit 1
