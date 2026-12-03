#!/usr/bin/env bash
# =============================================================================
# Polybar Bar Selector - Switch between bar themes
# Usage: bar-selector [rofi|fzf] [minimal|detailed]
# =============================================================================

set -euo pipefail

THEMES_DIR="${HOME}/.config/polybar/themes"
CONFIG_FILE="${HOME}/.config/polybar/config.ini"
BASE_CONFIG_FILE="${HOME}/.config/polybar/config.base.ini"
CURRENT_THEME_FILE="${HOME}/.config/polybar/current-theme"

# Get available themes
get_themes() {
    find "$THEMES_DIR" -name "*.ini" -printf '%f\n' 2>/dev/null | sed 's/\.ini$//' | sort
}

# Apply theme by rebuilding config from base + theme
apply_theme() {
    local theme="$1"
    local theme_file="${THEMES_DIR}/${theme}.ini"
    
    if [[ ! -f "$theme_file" ]]; then
        echo "Theme not found: $theme" >&2
        return 1
    fi
    
    # Backup current config
    cp "$CONFIG_FILE" "${CONFIG_FILE}.bak" 2>/dev/null || true
    
    # Read the new bar/main section from theme file
    local new_bar_section
    new_bar_section=$(sed -n '/^\[bar\/main\]/,/^\[/p' "$theme_file" | head -n -1)
    
    # Read custom module definitions from theme file (everything after the first non-bar section)
    local custom_modules
    custom_modules=$(sed -n '/^\[module\//,$p' "$theme_file")
    
    # Rebuild config: base config + new bar section (replacing the bar/main section in base) + custom modules
    awk -v new_section="$new_bar_section" -v custom_modules="$custom_modules" '
        BEGIN { in_bar = 0; replacement_done = 0; printed_custom = 0 }
        /^\[bar\/main\]/ {
            if (!replacement_done) {
                print new_section
                replacement_done = 1
            }
            in_bar = 1
            next
        }
        /^\[.*\]/ && in_bar {
            in_bar = 0
        }
        !in_bar {
            print
        }
        END {
            if (custom_modules != "") {
                print ""
                print custom_modules
            }
        }
    ' "$BASE_CONFIG_FILE" > "$CONFIG_FILE"
    
    echo "Applied polybar theme: $theme"
    echo "$theme" > "$CURRENT_THEME_FILE"
    
    # Reload polybar
    ~/.config/polybar/launch.sh &
    
    notify-send "Polybar Theme" "Applied: $theme" -i preferences-desktop-theme 2>/dev/null || true
}

# Rofi mode
rofi_mode() {
    local themes
    themes=$(get_themes)
    local selected
    selected=$(echo "$themes" | rofi -dmenu -p "Polybar Theme" -theme ~/.config/rofi/catppuccin-mocha.rasi 2>/dev/null)
    [[ -n "$selected" ]] && apply_theme "$selected"
}

# FZF mode
fzf_mode() {
    local themes
    themes=$(get_themes)
    local selected
    selected=$(echo "$themes" | fzf --prompt="Bar Theme: " --height=40% --reverse --border 2>/dev/null)
    [[ -n "$selected" ]] && apply_theme "$selected"
}

# Direct apply
direct_mode() {
    [[ -n "$1" ]] && apply_theme "$1"
}

# Get available themes
get_themes() {
    find "$THEMES_DIR" -name "*.ini" -printf '%f\n' 2>/dev/null | sed 's/\.ini$//' | sort
}

# Main
case "${1:-rofi}" in
    rofi)     rofi_mode ;;
    fzf)      fzf_mode ;;
    minimal|detailed) direct_mode "$1" ;;
    *)        echo "Usage: $0 [rofi|fzf|minimal|detailed]"; exit 1 ;;
esac