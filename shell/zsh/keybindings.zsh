#!/usr/bin/env zsh
# =============================================================================
# Keybindings — vi-mode, fzf integration, history substring search
# =============================================================================

# --- Vi Mode -----------------------------------------------------------------
bindkey -v
export KEYTIMEOUT=1

# Cursor shape per mode (beam for insert, block for normal)
function zle-keymap-select() {
    case $KEYMAP in
        vicmd) printf '\e[1 q';;      # block cursor
        viins|main) printf '\e[5 q';; # beam cursor
    esac
}
zle -N zle-keymap-select

function zle-line-init() {
    zle -K viins
    printf '\e[5 q'
}
zle -N zle-line-init

# Cursor initialization - runs after instant prompt via precmd
_zsh_cursor_init() {
    printf '\e[5 q'
}
precmd_functions+=(_zsh_cursor_init)

# --- Vi keys in completion menu ---------------------------------------------
zmodload zsh/complist
bindkey -M menuselect 'h' vi-backward-char
bindkey -M menuselect 'k' vi-up-line-or-history
bindkey -M menuselect 'l' vi-forward-char
bindkey -M menuselect 'j' vi-down-line-or-history
bindkey -v '^?' backward-delete-char

# --- Edit command line in $EDITOR (Ctrl+e) ----------------------------------
autoload -Uz edit-command-line
zle -N edit-command-line
bindkey '^e' edit-command-line
bindkey -M vicmd '^e' edit-command-line

# --- History Substring Search (Up/Down arrows) -------------------------------
# Requires zsh-history-substring-search plugin
bindkey '^[[A' history-substring-search-up
bindkey '^[[B' history-substring-search-down

# Alternative bindings for terminals where arrow keys differ
bindkey '^[OA' history-substring-search-up
bindkey '^[OB' history-substring-search-down

# --- FZF Integration ---------------------------------------------------------
# Ctrl+o: lf file manager with cd on quit
lfcd() {
    local tmp
    tmp="$(mktemp -uq)"
    trap 'rm -f "$tmp" >/dev/null 2>&1; trap - HUP INT QUIT TERM PWR EXIT' HUP INT QUIT TERM PWR EXIT
    command lf -last-dir-path="$tmp" "$@"
    if [ -f "$tmp" ]; then
        local dir
        dir="$(cat "$tmp")"
        [ -d "$dir" ] && [ "$dir" != "$(pwd)" ] && cd "$dir"
    fi
}
zle -N lfcd
bindkey '^o' lfcd

# Ctrl+f: fzf cd into directory
fzf-cd() {
    local dir
    dir=$(find "${1:-.}" -type d 2>/dev/null | fzf +m) && cd "$dir"
    zle reset-prompt
}
zle -N fzf-cd
bindkey '^f' fzf-cd

# Ctrl+g: fzf git log (requires git)
fzf-git-log() {
    local commit
    commit=$(git log --oneline --color=always -50 2>/dev/null | fzf --ansi --no-sort --reverse --tiebreak=index --preview 'git show --color=always {1}' --bind 'enter:execute(git show --color=always {1} | less -R)') &&
    echo "$commit" | awk '{print $1}' | xargs -r git show --color=always | less -R
    zle reset-prompt
}
zle -N fzf-git-log
bindkey '^g' fzf-git-log

# Ctrl+k: fzf kill process
fzf-kill() {
    local pid
    pid=$(ps -ef | sed 1d | fzf -m --header='[kill:process]' | awk '{print $2}') &&
    kill -"${1:-9}" "$pid"
    zle reset-prompt
}
zle -N fzf-kill
bindkey '^k' fzf-kill

# --- Delete key fix ----------------------------------------------------------
bindkey '^[[3~' delete-char
bindkey '^[[H' beginning-of-line
bindkey '^[[F' end-of-line

# =============================================================================
# ADDITIONAL DEV BINDINGS
# =============================================================================

# Ctrl+p: project switcher
bindkey '^p' fzf-cd

# Ctrl+]: insert last command's output
insert-last-command-output() {
  zle vi-cmd-mode
  zle .push-line
  BUFFER="$(fc -ln -1)"
  CURSOR=$#BUFFER
  zle .accept-line
}
zle -N insert-last-command-output
bindkey '^]' insert-last-command-output

# Alt+.: insert last arg
bindkey '^[.' insert-last-word

# Quick directory stack
bindkey '^u' push-line-or-edit

# Accept autosuggestion with Ctrl+Space (requires zsh-autosuggestions)
bindkey '^ ' autosuggest-accept 2>/dev/null || true

# Expand alias with Ctrl+Alt+e
expand-alias() { zle _expand_alias; zle self-insert; }
zle -N expand-alias
bindkey '^[e' expand-alias

# Git shortcuts
bindkey '^g^l' fzf-git-log

# =============================================================================