#!/bin/sh
# =============================================================================
# Theme.sh — Rice loader + module runner + bar launcher
# =============================================================================

# Note: set -e is disabled for thunar daemon section
set -eu

# Default rice
RICE_FILE="${HOME}/.config/bspwm/.rice"
RICE="${RICE:-catppuccin-mocha}"

# Read current rice from file
if [ -r "${RICE_FILE}" ]; then
    RICE=$(cat "${RICE_FILE}")
fi

# Paths
RICE_DIR="${HOME}/.config/bspwm/rices/${RICE}"
THEME_CONFIG="${RICE_DIR}/theme-config.bash"
MODULE_DIR="${HOME}/.config/bspwm/config/modules"

# Function to wait for process termination
wait_for_termination() {
    process_name="$1"
    # Use pgrep -x for exact match, avoid matching ourselves
    timeout=10
    while [ $timeout -gt 0 ] && pgrep -x "$process_name" >/dev/null 2>&1; do
        sleep 0.1
        timeout=$((timeout - 1))
    done
    # Force kill if still running (ignore exit code)
    pkill -9 -x "$process_name" 2>/dev/null || true
}

# Atomic write function
_write() {
    target=$1
    dir=$(dirname "$target")
    mkdir -p "$dir"
    tmp=$(mktemp "$dir/.tmp.XXXXXX") || return 1
    cat >"$tmp" || { rm -f "$tmp"; return 1; }
    mv -f "$tmp" "$target" || { rm -f "$tmp"; return 1; }
}

# Main
main() {
    # Save current rice
    _write "${RICE_FILE}" <<EOF
${RICE}
EOF

    # Load theme configuration
    if [ -r "${THEME_CONFIG}" ]; then
        . "${THEME_CONFIG}"
    else
        echo "Theme.sh: Theme config not found: ${THEME_CONFIG}" >&2
        exit 1
    fi

    # Kill existing bars and daemons gracefully
    if pgrep -x polybar >/dev/null 2>&1; then
        polybar-msg cmd quit >/dev/null 2>&1
        wait_for_termination polybar
    else
        # Force kill any remaining (ignore exit code)
        pkill -9 -x polybar 2>/dev/null || true
    fi

    if pgrep -x eww >/dev/null 2>&1; then
        pkill -f "eww.*bar" >/dev/null 2>&1
        wait_for_termination "eww.*bar"
    fi

    if pgrep -x picom >/dev/null 2>&1; then
        pkill -x picom >/dev/null 2>&1
        wait_for_termination picom
    else
        pkill -9 -x picom 2>/dev/null || true
    fi

    if pgrep -x dunst >/dev/null 2>&1; then
        pkill -x dunst >/dev/null 2>&1
        wait_for_termination dunst
    else
        pkill -9 -x dunst 2>/dev/null || true
    fi

    # Run module generators
    if [ -d "${MODULE_DIR}" ]; then
        for module in "${MODULE_DIR}"/*.sh; do
            [ -e "$module" ] || continue
            . "$module"
        done
    fi

    # Apply bspwm config from rice (via 01-bspwm.sh which runs bspc config)
    # This is handled by the module 01-bspwm.sh

    # Set wallpaper using wallpaper engine
    export RICE="${RICE}"
    if command -v "${HOME}/.config/bspwm/scripts/wallpaper-engine.sh" >/dev/null 2>&1; then
        "${HOME}/.config/bspwm/scripts/wallpaper-engine.sh" &
    elif [ -n "${DEFAULT_WALL:-}" ] && [ -f "${DEFAULT_WALL}" ]; then
        feh --bg-fill "${DEFAULT_WALL}" &
    fi

    # Launch polybar (uses single config.ini with per-monitor bars)
    export MAIN_BAR="${main_bar:-minimal}"
    "${HOME}/.config/polybar/launch.sh" &

    # Restart picom
    if command -v picom >/dev/null 2>&1; then
        picom --config "${HOME}/.config/picom/picom.conf" --daemon &
    fi

    # Restart dunst
    if command -v dunst >/dev/null 2>&1; then
        dunst -config "${HOME}/.config/dunst/dunstrc" &
    fi

    # Apply GTK theme (dark mode)
    if command -v gsettings >/dev/null 2>&1; then
        gsettings set org.gnome.desktop.interface gtk-theme "catppuccin-mocha-lavender-standard+default" 2>/dev/null || true
        gsettings set org.gnome.desktop.interface icon-theme "Papirus-Dark" 2>/dev/null || true
        gsettings set org.gnome.desktop.interface color-scheme "prefer-dark" 2>/dev/null || true
        gsettings set org.gnome.desktop.interface cursor-theme "Adwaita" 2>/dev/null || true
    fi

    # Restart Thunar to pick up theme (non-daemon, quick)
    pkill -x thunar 2>/dev/null
    sleep 0.5
    # Run thunar daemon in background - disable set -e temporarily
    set +e
    (GTK_THEME=catppuccin-mocha-lavender-standard+default:dark thunar --daemon &>/dev/null &)
    set -e

    echo "Theme.sh: Applied rice '${RICE}' with bar '${MAIN_BAR}'"
}

main "$@"

# =============================================================================