#!/usr/bin/env bash
set -Eeuo pipefail
options=$'Lock\nLogout\nSuspend\nReboot\nShutdown'
choice="$(printf '%s\n' "$options" | rofi -dmenu -i -p 'Power')"
case "$choice" in
  Lock) if command -v cinnamon-screensaver-command >/dev/null; then cinnamon-screensaver-command --lock; else loginctl lock-session; fi ;;
  Logout) bspc quit ;;
  Suspend) systemctl suspend ;;
  Reboot) systemctl reboot ;;
  Shutdown) systemctl poweroff ;;
  *) exit 0 ;;
esac
