#!/usr/bin/env bash
# =============================================================================
# Rofi WiFi Applet - Network Manager via rofi
# =============================================================================

rofi -show wifi -modi "wifi:rofi-wifi-menu" -theme ~/.config/rofi/catppuccin-mocha.rasi 2>/dev/null || \
rofi -show wifi -modi "wifi:nmcli device wifi list | rofi -dmenu -p 'WiFi'" -theme ~/.config/rofi/catppuccin-mocha.rasi