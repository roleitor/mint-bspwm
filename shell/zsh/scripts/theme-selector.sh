#!/usr/bin/env bash
# =============================================================================
# Theme Selector - Switch rice themes on the fly via rofi/fzf
# Usage: theme-selector [rofi|fzf]
# =============================================================================

set -euo pipefail

RICES_DIR="${HOME}/.config/bspwm/rices"
THEME_SCRIPT="${HOME}/.config/bspwm/bin/Theme.sh"

# Get available themes
get_themes() {
    find "$RICES_DIR" -mindepth 1 -maxdepth 1 -type d -printf '%f\n' 2>/dev/null | sort
}

# Apply theme
apply_theme() {
    local theme="$1"
    if [[ -d "$RICES_DIR/$theme" ]]; then
        export RICE="$theme"
        "$THEME_SCRIPT" &
        notify-send "Theme changed" "Applied: $theme" -i preferences-desktop-theme 2>/dev/null || true
        echo "Applied theme: $theme"
    else
        echo "Theme not found: $theme" >&2
        return 1
    fi
}

# Rofi mode
rofi_mode() {
    local themes
    themes=$(get_themes)
    local selected
    selected=$(echo "$themes" | rofi -dmenu -p "Theme" -theme ~/.config/rofi/catppuccin-mocha.rasi 2>/dev/null)
    [[ -n "$selected" ]] && apply_theme "$selected"
}

# FZF mode
fzf_mode() {
    local themes
    themes=$(get_themes)
    local selected
    selected=$(echo "$themes" | fzf --prompt="Theme: " --height=40% --reverse --border 2>/dev/null)
    [[ -n "$selected" ]] && apply_theme "$selected"
}

# Main
case "${1:-rofi}" in
    rofi)  rofi_mode  ;;
    fzf)   fzf_mode   ;;
    *)     echo "Usage: $0 [rofi|fzf]" >&2; exit 1 ;;
esac