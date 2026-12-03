#!/usr/bin/env bash
# =============================================================================
# Rofi Bluetooth Applet - bluetoothctl via rofi
# =============================================================================

rofi -show bluetooth -modi "bluetooth:rofi-bluetooth-menu" -theme ~/.config/rofi/catppuccin-mocha.rasi 2>/dev/null || \
rofi -show bluetooth -modi "bluetooth:~/.config/rofi/applets/rofi-bluetooth-menu.sh" -theme ~/.config/rofi/catppuccin-mocha.rasi