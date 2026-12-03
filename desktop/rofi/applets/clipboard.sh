#!/usr/bin/env bash
# =============================================================================
# Rofi Clipboard Manager - greenclip via rofi
# =============================================================================

# Check if greenclip is available
if command -v greenclip >/dev/null 2>&1; then
    greenclip print | rofi -dmenu -p "Clipboard" -theme ~/.config/rofi/catppuccin-mocha.rasi | xargs -r greenclip set
else
    # Fallback: use xclip history if available
    rofi -dmenu -p "Clipboard" -theme ~/.config/rofi/catppuccin-mocha.rasi <<< "Install greenclip for clipboard history"
fi