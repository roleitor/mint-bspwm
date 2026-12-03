#!/usr/bin/env bash
# =============================================================================
# Rofi Screenshot Tool - flameshot/maim via rofi
# =============================================================================

rofi -dmenu -p "Screenshot" -theme ~/.config/rofi/catppuccin-mocha.rasi << 'EOF' | while read -r action; do
📸 Full Screen
🖱️  Select Area
🪟 Active Window
📋 Copy to Clipboard
💾 Save to File
EOF
case "$action" in
    "📸 Full Screen")
        flameshot full -c -p ~/Pictures/Screenshots
        ;;
    "🖱️  Select Area")
        flameshot gui -p ~/Pictures/Screenshots
        ;;
    "🪟 Active Window")
        maim -i "$(xdotool getactivewindow)" ~/Pictures/Screenshots/window-$(date +%s).png
        ;;
    "📋 Copy to Clipboard")
        flameshot gui -c
        ;;
    "💾 Save to File")
        flameshot gui -p ~/Pictures/Screenshots
        ;;
esac
done