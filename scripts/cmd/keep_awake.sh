#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=scripts/cmd/common.sh
source "$SCRIPT_DIR/common.sh"

require_command caffeinate
STATE_DIR="$REPO_ROOT/.workspace/runtime"
PID_FILE="$STATE_DIR/keep-awake.pid"

alive() {
  [[ -f "$PID_FILE" ]] || return 1
  read -r pid _ < "$PID_FILE"
  ps -p "$pid" -o command= 2>/dev/null | grep -q '^caffeinate '
}

case "${1:-}" in
  status)
    if alive; then
      read -r pid end < "$PID_FILE"
      echo "awake hold active (pid $pid) until $(date -r "$end" '+%Y-%m-%d %H:%M %Z')"
    else
      echo "no awake hold"
    fi
    ;;
  stop)
    if alive; then
      read -r pid _ < "$PID_FILE"
      kill "$pid"
      rm -f "$PID_FILE"
      echo "awake hold ended"
    else
      rm -f "$PID_FILE"
      echo "no awake hold"
    fi
    ;;
  *[0-9]h|*[0-9]m|*[0-9]s)
    value="${1%?}"
    [[ "$value" =~ ^[0-9]{1,5}$ ]] || die "duration must be a number followed by h, m, or s"
    case "${1: -1}" in
      h) seconds=$((value * 3600)) ;;
      m) seconds=$((value * 60)) ;;
      s) seconds=$value ;;
    esac
    (( seconds > 0 && seconds <= 43200 )) || die "duration must be between 1 second and 12 hours"
    if alive; then
      read -r pid _ < "$PID_FILE"
      kill "$pid"
    fi
    mkdir -p "$STATE_DIR"
    nohup caffeinate -d -i -t "$seconds" >/dev/null 2>&1 &
    end=$(( $(date +%s) + seconds ))
    echo "$! $end" > "$PID_FILE"
    echo "awake hold started (pid $!) until $(date -r "$end" '+%Y-%m-%d %H:%M %Z')"
    ;;
  *)
    die "usage: scripts/cmd/keep_awake.sh <6h|90m|3600s|status|stop>"
    ;;
esac
