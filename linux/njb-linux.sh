#!/usr/bin/env bash
# Linux needs no app: Chrome/Chromium/Brave read managed-policy JSON files natively.
# Usage: sudo ./njb-linux.sh apply | remove | status
set -euo pipefail
DIRS=(/etc/opt/chrome/policies/managed /etc/chromium/policies/managed /etc/brave/policies/managed)
FILE=not_just_blocker.json
case "${1:-}" in
  apply)
    for d in "${DIRS[@]}"; do
      mkdir -p "$d"
      echo '{ "IncognitoModeAvailability": 1 }' > "$d/$FILE"
      chmod 644 "$d/$FILE"
    done
    echo "Applied. Restart the browsers, then check chrome://policy and brave://policy." ;;
  remove)
    for d in "${DIRS[@]}"; do rm -f "$d/$FILE"; done
    echo "Removed." ;;
  status)
    for d in "${DIRS[@]}"; do [ -f "$d/$FILE" ] && echo "active: $d/$FILE" || echo "none:   $d"; done ;;
  *) echo "usage: sudo $0 apply|remove|status"; exit 1 ;;
esac
