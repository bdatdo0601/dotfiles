#!/bin/zsh
set -u
unsetopt BG_NICE

LOG_FILE="/var/log/ac-lid-awake.log"
PMSET="/usr/bin/pmset"
IOREG="/usr/sbin/ioreg"

log() {
  printf '%s %s\n' "$(/bin/date '+%Y-%m-%d %H:%M:%S')" "$1" >> "$LOG_FILE" 2>/dev/null || true
}

is_ac_power() {
  "$PMSET" -g ps 2>/dev/null | /usr/bin/grep -q "'AC Power'"
}

is_lid_closed() {
  "$IOREG" -r -k AppleClamshellState -d 4 2>/dev/null | /usr/bin/grep -q '"AppleClamshellState" = Yes'
}

current_source=""

apply_ac() {
  if [[ "$current_source" != "AC" ]]; then
    "$PMSET" -a disablesleep 1
    current_source="AC"
    log "Power: AC -> disablesleep=1 (lid-closed awake enabled)"
  fi
}

apply_battery() {
  local allow_sleepnow="${1:-0}"
  if [[ "$current_source" != "Battery" ]]; then
    "$PMSET" -a disablesleep 0
    current_source="Battery"
    log "Power: Battery -> disablesleep=0 (normal sleep restored)"
    if [[ "$allow_sleepnow" == "1" ]] && is_lid_closed; then
      /bin/sleep 5
      if ! is_ac_power && is_lid_closed; then
        log "Unplugged with lid closed -> triggering sleepnow"
        "$PMSET" sleepnow
      fi
    fi
  fi
}

tmpdir="$(/usr/bin/mktemp -d /tmp/ac-lid-awake.XXXXXX)"
fifo="$tmpdir/pslog.fifo"
/usr/bin/mkfifo "$fifo"
pslog_pid=""

cleanup() {
  if [[ -n "$pslog_pid" ]]; then
    kill "$pslog_pid" 2>/dev/null || true
  fi
  /bin/rm -rf "$tmpdir"
  "$PMSET" -a disablesleep 0 2>/dev/null || true
  log "Daemon stopped -> restored disablesleep=0"
  exit 0
}

trap cleanup TERM INT

# Sync initial state on startup
if is_ac_power; then
  apply_ac
else
  apply_battery 0
fi

# Event-driven power source monitor (uses IOPSNotificationCreateRunLoopSource)
"$PMSET" -g pslog > "$fifo" 2>&1 &
pslog_pid=$!

exec 3< "$fifo"
while IFS= read -r -u 3 line; do
  case "$line" in
    *"Now drawing from 'AC Power'"*)
      apply_ac
      ;;
    *"Now drawing from 'Battery Power'"*)
      apply_battery 1
      ;;
  esac
done

/bin/rm -rf "$tmpdir"
log "pmset -g pslog exited unexpectedly; exiting for launchd restart"
exit 1
