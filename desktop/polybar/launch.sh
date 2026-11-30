#!/usr/bin/env bash
set -Eeuo pipefail

# Source system variables (set by SetSysVars)
SYS_VARS_FILE="${HOME}/.config/bspwm/sysvars"
if [ -r "$SYS_VARS_FILE" ]; then
    # shellcheck source=/dev/null
    . "$SYS_VARS_FILE"
fi

# Fallback if sysvars not set
if [ -z "${NET_INTERFACE:-}" ]; then
    NET_INTERFACE=$(ip -o route get 1.1.1.1 2>/dev/null | awk '{for(i=1;i<=NF;i++) if($i=="dev") {print $(i+1); exit}}')
fi
NET_INTERFACE="${NET_INTERFACE:-lo}"

export NET_INTERFACE
export PRIMARY_MONITOR="${PRIMARY_MONITOR:-}"
export MONITOR_COUNT="${MONITOR_COUNT:-1}"

killall -q polybar 2>/dev/null || true
while pgrep -u "$UID" -x polybar >/dev/null; do sleep 0.2; done

# Start one bar on each connected X11 monitor.
# Use config.ini explicitly (polybar defaults to 'config')
mapfile -t MONITORS < <(polybar --list-monitors | cut -d: -f1)
CONFIG_FILE="${HOME}/.config/polybar/config.ini"
if ((${#MONITORS[@]} == 0)); then
    polybar -c "$CONFIG_FILE" main &
else
    for monitor in "${MONITORS[@]}"; do
        MONITOR="$monitor" polybar -c "$CONFIG_FILE" main &
    done
fi

# =============================================================================