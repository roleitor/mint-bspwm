#!/usr/bin/env bash
set -Eeuo pipefail
NET_INTERFACE="$(ip -o route get 1.1.1.1 2>/dev/null | awk '{for (i=1;i<=NF;i++) if ($i=="dev") {print $(i+1); exit}}')"
export NET_INTERFACE="${NET_INTERFACE:-lo}"
killall -q polybar 2>/dev/null || true
while pgrep -u "$UID" -x polybar >/dev/null; do sleep 0.2; done

# Start one bar on each connected X11 monitor.
mapfile -t MONITORS < <(polybar --list-monitors | cut -d: -f1)
if ((${#MONITORS[@]} == 0)); then
  polybar main &
else
  for monitor in "${MONITORS[@]}"; do
    MONITOR="$monitor" polybar main &
  done
fi
