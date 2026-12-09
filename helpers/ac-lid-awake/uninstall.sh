#!/bin/zsh
set -euo pipefail

if [[ "$EUID" -ne 0 ]]; then
  echo "Please run with sudo: sudo $0" >&2
  exit 1
fi

LABEL="com.datdo.ac-lid-awake"
/bin/launchctl bootout "system/${LABEL}" 2>/dev/null || true
/bin/rm -f "/Library/LaunchDaemons/${LABEL}.plist" "/usr/local/libexec/ac-lid-awake.sh"
/usr/bin/pmset -a disablesleep 0

echo "Uninstalled ${LABEL} and restored disablesleep=0."
/usr/bin/pmset -g | /usr/bin/grep -E 'SleepDisabled|sleep ' || true
