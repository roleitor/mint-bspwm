#!/usr/bin/env bash
# =============================================================================
# Wallpaper Engine - Multiple wallpaper modes per theme
# Usage: wallpaper-engine [random|default|dir|slideshow|animated]
# =============================================================================

RICE_DIR="${HOME}/.config/bspwm/rices/${RICE:-catppuccin-mocha}"
WALLS_DIR="${RICE_DIR}/walls"
CONFIG_DIR="${HOME}/.config/bspwm/wallpapers"
mkdir -p "$CONFIG_DIR"

# State files
MODE_FILE="${CONFIG_DIR}/mode"
CUSTOM_DIR_FILE="${CONFIG_DIR}/custom_dir"
SLIDESHOW_PID_FILE="${CONFIG_DIR}/slideshow.pid"

# Get current mode
get_mode() {
    [[ -f "$MODE_FILE" ]] && cat "$MODE_FILE" || echo "default"
}

# Set mode
set_mode() {
    echo "$1" > "$MODE_FILE"
    stop_slideshow
}

# Stop slideshow if running
stop_slideshow() {
    if [[ -f "$SLIDESHOW_PID_FILE" ]]; then
        local pid
        pid=$(cat "$SLIDESHOW_PID_FILE" 2>/dev/null)
        [[ -n "$pid" ]] && kill "$pid" 2>/dev/null
        rm -f "$SLIDESHOW_PID_FILE"
    fi
}

# Apply wallpaper
apply_wallpaper() {
    local file="$1"
    [[ -f "$file" ]] || return 1
    feh --bg-fill "$file"
}

# Random wallpaper from theme's walls dir
mode_random() {
    local files
    files=("$WALLS_DIR"/*)
    [[ ${#files[@]} -gt 0 ]] && apply_wallpaper "${files[RANDOM % ${#files[@]}]}"
}

# Default wallpaper (first found or configured)
mode_default() {
    local default_wall="${WALLS_DIR}/default.webp"
    [[ -f "$default_wall" ]] || default_wall=$(find "$WALLS_DIR" -type f \( -name "*.jpg" -o -name "*.png" -o -name "*.webp" \) | head -1)
    [[ -f "$default_wall" ]] && apply_wallpaper "$default_wall"
}

# Custom directory mode
mode_dir() {
    local custom_dir
    if [[ -f "$CUSTOM_DIR_FILE" ]]; then
        custom_dir=$(cat "$CUSTOM_DIR_FILE")
    else
        custom_dir=$(zenity --file-selection --directory --title="Select wallpaper directory" 2>/dev/null)
        [[ -n "$custom_dir" ]] && echo "$custom_dir" > "$CUSTOM_DIR_FILE"
    fi
    [[ -d "$custom_dir" ]] || return 1
    local files
    files=("$custom_dir"/*)
    [[ ${#files[@]} -gt 0 ]] && apply_wallpaper "${files[RANDOM % ${#files[@]}]}"
}

# Slideshow mode (changes every 15 min)
mode_slideshow() {
    stop_slideshow
    (
        while true; do
            mode_random
            sleep 900  # 15 minutes
        done
    ) &
    echo $! > "$SLIDESHOW_PID_FILE"
}

# Animated wallpaper (mp4/gif via mpvpaper)
mode_animated() {
    local anim_file="${WALLS_DIR}/animated.mp4"
    [[ -f "$anim_file" ]] || anim_file=$(find "$WALLS_DIR" -type f \( -name "*.mp4" -o -name "*.mkv" -o -name "*.gif" \) | head -1)
    if [[ -f "$anim_file" ]] && command -v mpvpaper >/dev/null; then
        # Kill existing mpvpaper
        pkill -9 mpvpaper 2>/dev/null
        mpvpaper -o "loop=yes" "*" "$anim_file" &
    fi
}

# Main
case "${1:-$(get_mode)}" in
    random)     set_mode random; mode_random ;;
    default)    set_mode default; mode_default ;;
    dir)        set_mode dir; mode_dir ;;
    slideshow)  set_mode slideshow; mode_slideshow ;;
    animated)   set_mode animated; mode_animated ;;
    *)          echo "Usage: $0 [random|default|dir|slideshow|animated]"; exit 1 ;;
esac