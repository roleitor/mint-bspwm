#!/usr/bin/env bash
# =============================================================================
# Rofi Power Menu - System power actions
# =============================================================================

rofi -dmenu -p "Power" -theme ~/.config/rofi/catppuccin-mocha.rasi << 'EOF' | while read -r action; do
🔒 Lock
🚪 Logout
🔄 Reboot
⏻ Shutdown
💤 Suspend
💾 Hibernate
EOF
case "$action" in
    "🔒 Lock")     betterlockscreen -l dimblur || i3lock -c 1e1e2e ;;
    "🚪 Logout")   bspc quit ;;
    "🔄 Reboot")   systemctl reboot ;;
    "⏻ Shutdown")  systemctl poweroff ;;
    "💤 Suspend")  systemctl suspend ;;
    "💾 Hibernate") systemctl hibernate ;;
esac
done