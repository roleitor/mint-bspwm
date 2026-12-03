#!/usr/bin/env bash
# =============================================================================
# Scratchpad Manager - Multiple scratchpad types
# Usage: scratchpad [terminal|editor|calc|notes|music]
# =============================================================================

SCRATCHPAD_DIR="${HOME}/.local/share/scratchpads"
mkdir -p "$SCRATCHPAD_DIR"

# Apply scratchpad properties to a window
apply_scratchpad_props() {
    local node_id="$1"
    local rect="${2:-1200x700+center}"
    bspc node "$node_id" -g sticky=on -g floating=on -g hidden=on
    bspc node "$node_id" -z "$rect"
}

# Get node ID of a window by class and title
get_node_by_class_title() {
    local class="$1"
    local title="$2"
    bspc query -N -n ".window.!hidden" | while read -r node; do
        local cls=$(bspc query -T -n "$node" | jq -r '.client.className')
        local tit=$(bspc query -T -n "$node" | jq -r '.client.title')
        if [[ "$cls" == "$class" && "$tit" == "$title" ]]; then
            echo "$node"
            return
        fi
    done
}

# Terminal scratchpad (kitty)
scratch_terminal() {
    local class="scratchpad"
    local title="scratchpad_terminal"
    
    # Check if scratchpad already exists (hidden)
    local existing
    existing=$(bspc query -N -n .sticky.hidden | xargs -I{} bspc query -T -n {} 2>/dev/null | jq -r '.client.className' | grep -x "$class" | head -1)
    if [[ -n "$existing" ]]; then
        bspc node "$existing" -g hidden=off -g sticky=on -f
        return
    fi
    
    # Create new scratchpad
    kitty --class=scratchpad --title="$title" zsh -c 'tmux new -A -s scratch_terminal' &
    sleep 1
    
    # Find the new window and apply properties
    local node_id
    for i in {1..10}; do
        node_id=$(bspc query -N -n .window | xargs -I{} sh -c 'bspc query -T -n {} | jq -r ".client.className + \" \" + .client.title"' | grep -E "^scratchpad scratchpad_terminal$" | cut -d' ' -f1 | head -1)
        [[ -n "$node_id" ]] && break
        sleep 0.2
    done
    
    if [[ -n "$node_id" ]]; then
        apply_scratchpad_props "$node_id"
    fi
}

# Editor scratchpad (nvim)
scratch_editor() {
    local class="scratchpad_editor"
    local title="scratchpad_editor"
    
    local existing
    existing=$(bspc query -N -n .sticky.hidden | xargs -I{} bspc query -T -n {} 2>/dev/null | jq -r '.client.className' | grep -x "$class" | head -1)
    if [[ -n "$existing" ]]; then
        bspc node "$existing" -g hidden=off -g sticky=on -f
        return
    fi
    
    kitty --class="$class" --title="$title" zsh -c "nvim '$SCRATCHPAD_DIR/scratch.md'" &
    sleep 1
    
    local node_id
    for i in {1..10}; do
        node_id=$(bspc query -N -n .window | xargs -I{} sh -c 'bspc query -T -n {} | jq -r ".client.className + \" \" + .client.title"' | grep -E "^$class $title$" | cut -d' ' -f1 | head -1)
        [[ -n "$node_id" ]] && break
        sleep 0.2
    done
    
    if [[ -n "$node_id" ]]; then
        apply_scratchpad_props "$node_id"
    fi
}

# Calculator scratchpad (bc/ipython)
scratch_calc() {
    local class="scratchpad_calc"
    local title="scratchpad_calc"
    
    local existing
    existing=$(bspc query -N -n .sticky.hidden | xargs -I{} bspc query -T -n {} 2>/dev/null | jq -r '.client.className' | grep -x "$class" | head -1)
    if [[ -n "$existing" ]]; then
        bspc node "$existing" -g hidden=off -g sticky=on -f
        return
    fi
    
    kitty --class="$class" --title="$title" python3 -ic '
import math
print("Python Calculator - type expressions, Ctrl+D to exit")
while True:
    try:
        expr = input(">>> ")
        if expr.strip():
            print(eval(expr))
    except (EOFError, KeyboardInterrupt):
        break
    except Exception as e:
        print(f"Error: {e}")
' &
    sleep 1
    
    local node_id
    for i in {1..10}; do
        node_id=$(bspc query -N -n .window | xargs -I{} sh -c 'bspc query -T -n {} | jq -r ".client.className + \" \" + .client.title"' | grep -E "^$class $title$" | cut -d' ' -f1 | head -1)
        [[ -n "$node_id" ]] && break
        sleep 0.2
    done
    
    if [[ -n "$node_id" ]]; then
        apply_scratchpad_props "$node_id"
    fi
}

# Notes scratchpad (nvim with notes dir)
scratch_notes() {
    local class="scratchpad_notes"
    local title="scratchpad_notes"
    
    local existing
    existing=$(bspc query -N -n .sticky.hidden | xargs -I{} bspc query -T -n {} 2>/dev/null | jq -r '.client.className' | grep -x "$class" | head -1)
    if [[ -n "$existing" ]]; then
        bspc node "$existing" -g hidden=off -g sticky=on -f
        return
    fi
    
    kitty --class="$class" --title="$title" zsh -c "cd $HOME/Notes || mkdir -p $HOME/Notes && cd $HOME/Notes && nvim" &
    sleep 1
    
    local node_id
    for i in {1..10}; do
        node_id=$(bspc query -N -n .window | xargs -I{} sh -c 'bspc query -T -n {} | jq -r ".client.className + \" \" + .client.title"' | grep -E "^$class $title$" | cut -d' ' -f1 | head -1)
        [[ -n "$node_id" ]] && break
        sleep 0.2
    done
    
    if [[ -n "$node_id" ]]; then
        apply_scratchpad_props "$node_id"
    fi
}

# Music player scratchpad (ncspot/mpd)
scratch_music() {
    local class="scratchpad_music"
    local title="scratchpad_music"
    
    local existing
    existing=$(bspc query -N -n .sticky.hidden | xargs -I{} bspc query -T -n {} 2>/dev/null | jq -r '.client.className' | grep -x "$class" | head -1)
    if [[ -n "$existing" ]]; then
        bspc node "$existing" -g hidden=off -g sticky=on -f
        return
    fi
    
    if command -v ncspot >/dev/null; then
        kitty --class="$class" --title="$title" --detach ncspot &
    elif command -v ncmpcpp >/dev/null; then
        kitty --class="$class" --title="$title" --detach ncmpcpp &
    fi
    sleep 1
    
    local node_id
    for i in {1..10}; do
        node_id=$(bspc query -N -n .window | xargs -I{} sh -c 'bspc query -T -n {} | jq -r ".client.className + \" \" + .client.title"' | grep -E "^$class $title$" | cut -d' ' -f1 | head -1)
        [[ -n "$node_id" ]] && break
        sleep 0.2
    done
    
    if [[ -n "$node_id" ]]; then
        apply_scratchpad_props "$node_id"
    fi
}

# Toggle visibility (show/hide)
toggle_scratchpad() {
    local type="${1:-terminal}"
    local class
    case "$type" in
        terminal|term|t)    class="scratchpad" ;;
        editor|edit|e)      class="scratchpad_editor" ;;
        calc|calculator|c)  class="scratchpad_calc" ;;
        notes|note|n)       class="scratchpad_notes" ;;
        music|m)            class="scratchpad_music" ;;
        *)                  class="$type" ;;
    esac
    
    # Try to show hidden scratchpad
    local hidden_node
    hidden_node=$(bspc query -N -n .sticky.hidden | xargs -I{} bspc query -T -n {} 2>/dev/null | jq -r 'select(.client.className == "'"$class"'") | .id' | head -1)
    if [[ -n "$hidden_node" ]]; then
        bspc node "$hidden_node" -g hidden=off -g sticky=on -f
        return
    fi
    
    # Try to hide visible scratchpad
    local visible_node
    visible_node=$(bspc query -N -n .sticky | xargs -I{} bspc query -T -n {} 2>/dev/null | jq -r 'select(.client.className == "'"$class"'" and .hidden == false) | .id' | head -1)
    if [[ -n "$visible_node" ]]; then
        bspc node "$visible_node" -g hidden=on
        return
    fi
}

# Main
case "${1:-terminal}" in
    terminal|term|t)    scratch_terminal ;;
    editor|edit|e)      scratch_editor ;;
    calc|calculator|c)  scratch_calc ;;
    notes|note|n)       scratch_notes ;;
    music|m)            scratch_music ;;
    toggle|hide|show)   toggle_scratchpad "${2:-scratchpad}" ;;
    *)                  echo "Usage: $0 [terminal|editor|calc|notes|music|toggle]"; exit 1 ;;
esac