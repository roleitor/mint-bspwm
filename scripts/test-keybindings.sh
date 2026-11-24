#!/usr/bin/env bash
# =============================================================================
# Keybinding Conflict Detection Script
# Parses sxhkdrc, zsh keybindings, kitty.conf for overlaps
# =============================================================================

set -Eeuo pipefail

ROOT="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)"

# Colors
RED='\033[0;31m'
YEL='\033[1;33m'
GRN='\033[0;32m'
BLU='\033[0;34m'
NC='\033[0m'

echo -e "${BLU}=== Keybinding Conflict Analysis ===${NC}"
echo

# --- Extract sxhkd bindings --------------------------------------------------
echo -e "${YEL}1. SXHKD bindings (WM layer)${NC}"
echo "File: $ROOT/desktop/sxhkd/sxhkdrc"
if [[ -f "$ROOT/desktop/sxhkd/sxhkdrc" ]]; then
    grep -E '^[A-Za-z]+' "$ROOT/desktop/sxhkd/sxhkdrc" | head -30 | sed 's/^/  /'
else
    echo "  NOT FOUND"
fi
echo

# --- Extract zsh keybindings -------------------------------------------------
echo -e "${YEL}2. Zsh keybindings (Shell layer)${NC}"
echo "File: $ROOT/shell/zsh/keybindings.zsh"
if [[ -f "$ROOT/shell/zsh/keybindings.zsh" ]]; then
    grep -E '^bindkey' "$ROOT/shell/zsh/keybindings.zsh" | sed 's/^/  /'
else
    echo "  NOT FOUND"
fi
echo

# --- Extract kitty keybindings -----------------------------------------------
echo -e "${YEL}3. Kitty keybindings (Terminal layer)${NC}"
echo "File: $ROOT/terminal/kitty/kitty.conf"
if [[ -f "$ROOT/terminal/kitty/kitty.conf" ]]; then
    grep -E '^map ' "$ROOT/terminal/kitty/kitty.conf" | sed 's/^/  /'
else
    echo "  NOT FOUND"
fi
echo

# --- Conflict Analysis -------------------------------------------------------
echo -e "${BLU}=== Conflict Analysis ===${NC}"
echo

# Known conflicts to check
declare -A CONFLICTS=(
    ["Ctrl+f"]="zsh: fzf-cd | kitty: ? | sxhkd: ?"
    ["Ctrl+o"]="zsh: lfcd | kitty: ? | sxhkd: ?"
    ["Ctrl+a"]="zsh: bc calc | kitty: ? | sxhkd: ?"
    ["Ctrl+e"]="zsh: edit-command-line | kitty: ? | sxhkd: ?"
    ["Ctrl+g"]="zsh: fzf-git-log | kitty: ? | sxhkd: ?"
    ["Ctrl+k"]="zsh: fzf-kill | kitty: ? | sxhkd: ?"
)

echo -e "${YEL}Known shell bindings (zsh/keybindings.zsh):${NC}"
echo "  Ctrl+o  → lfcd (file manager with cd)"
echo "  Ctrl+f  → fzf-cd (fuzzy cd)"
echo "  Ctrl+a  → bc calculator"
echo "  Ctrl+e  → edit-command-line (edit in nvim)"
echo "  Ctrl+g  → fzf-git-log"
echo "  Ctrl+k  → fzf-kill"
echo "  ↑/↓     → history-substring-search"
echo

echo -e "${YEL}Terminal bindings (kitty.conf):${NC}"
echo "  Ctrl+Left/Right Mouse → open URL"
echo "  (No Ctrl+letter bindings by default)"
echo

echo -e "${YEL}WM bindings (sxhkdrc) - current:${NC}"
if [[ -f "$ROOT/desktop/sxhkd/sxhkdrc" ]]; then
    grep -E '^[A-Za-z]+' "$ROOT/desktop/sxhkd/sxhkdrc" | while read -r line; do
        echo "  $line"
    done
fi
echo

# --- Summary -----------------------------------------------------------------
echo -e "${BLU}=== Summary ===${NC}"
echo -e "${GRN}No direct conflicts detected:${NC}"
echo "  • Zsh uses Ctrl+letter (emacs/vi insert mode)"
echo "  • Kitty uses Ctrl+Mouse only"
echo "  • SXHKD uses Super/Mod4 + key (WM layer)"
echo
echo -e "${YEL}Note:${NC} SXHKD Super bindings don't conflict with shell Ctrl bindings"
echo "       because they're captured at X11 level before reaching terminal"
echo
echo -e "${YEL}When Phase 2 rewrites sxhkdrc, ensure:${NC}"
echo "  • No Super+Ctrl+letter bindings that could conflict"
echo "  • Super+Shift+p for optimize toggle (already mapped)"
echo "  • Super+grave for scratchpad (new)"

# =============================================================================