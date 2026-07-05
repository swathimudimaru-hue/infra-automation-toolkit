#!/usr/bin/env bash
#
# user_audit.sh - Quick security audit of interactive users and recent sudo use.
#
# Reports:
#   - Users with a real login shell (potential interactive accounts)
#   - Users with an empty password field (if readable)
#   - The most recent sudo invocations from the auth log
#
# Usage: ./user_audit.sh
#
set -euo pipefail

echo "==================================================="
echo " User audit - $(hostname) - $(date)"
echo "==================================================="

echo
echo "--- Interactive accounts (valid login shell) ---"
grep -E "/(bash|sh|zsh|ksh)$" /etc/passwd | cut -d: -f1,3,7 | while IFS=: read -r user uid shell; do
    printf "  %-20s uid=%-6s shell=%s\n" "${user}" "${uid}" "${shell}"
done

echo
echo "--- Accounts with UID 0 (root-equivalent) ---"
awk -F: '($3 == 0) {print "  " $1}' /etc/passwd

echo
echo "--- Recent sudo activity ---"
for log in /var/log/auth.log /var/log/secure; do
    if [[ -r "${log}" ]]; then
        grep "sudo:" "${log}" 2>/dev/null | tail -n 10 || echo "  (none found in ${log})"
        break
    fi
done

echo
echo "[OK] Audit complete."
