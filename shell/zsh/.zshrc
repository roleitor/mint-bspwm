#!/usr/bin/env zsh
# =============================================================================
# Mint BSPWM — Zsh Optimized for Speed (<100ms startup)
# vi-mode, fzf-tab, history-substring-search, compiled compdump
# =============================================================================

# --- Powerlevel10k Instant Prompt (MUST BE FIRST) ---------------------------
if [[ -r "${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-${(%):-%n}.zsh" ]]; then
  source "${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-${(%):-%n}.zsh"
fi

# --- Basic Options (no output) ----------------------------------------------
setopt autocd              # cd by typing directory name
setopt interactive_comments # allow comments in interactive shell
stty stop undef 2>/dev/null # disable Ctrl+S freeze (suppress output)

# --- History -----------------------------------------------------------------
HISTFILE="${XDG_CACHE_HOME:-$HOME/.cache}/zsh/history"
HISTSIZE=100000
SAVEHIST=100000
setopt SHARE_HISTORY
setopt INC_APPEND_HISTORY
setopt HIST_IGNORE_DUPS
setopt HIST_IGNORE_SPACE
setopt HIST_REDUCE_BLANKS
setopt HIST_VERIFY
setopt EXTENDED_HISTORY

# --- Completion System (Fast: cache + compile, no output) -------------------
autoload -Uz compinit
_zcompdump="${ZSH_COMPDUMP:-${XDG_CACHE_HOME:-$HOME/.cache}/zsh/zcompdump}"

# Ensure cache directory exists
[[ -d "${_zcompdump:h}" ]] || mkdir -p "${_zcompdump:h}"

# Recompile if dump is older than 24h or missing .zwc
if [[ -n "$_zcompdump"(#qN.mh+24) || ! -f "${_zcompdump}.zwc" || "$_zcompdump" -nt "${_zcompdump}.zwc" ]]; then
  compinit -d "$_zcompdump"
  zcompile -M "$_zcompdump" >/dev/null 2>&1
else
  compinit -C -d "$_zcompdump"
fi

# Completion styling
zstyle ':completion:*' menu select
zstyle ':completion:*' matcher-list 'm:{a-zA-Z}={A-Za-z}' 'r:|[._-]=* r:|=*' 'l:|=* r:|=*'
zstyle ':completion:*' group-name ''
zstyle ':completion:*:descriptions' format '%F{#cba6f7}%d%f'
zstyle ':completion:*:corrections' format '%F{#a6e3a1}%d (errors: %e)%f'
zstyle ':completion:*:default' list-colors '${(s.:.)LS_COLORS}'

# --- Load Modular Config Files (no output) ----------------------------------
source "$HOME/.config/zsh/profile"
source "$HOME/.config/zsh/aliasrc"
source "$HOME/.config/zsh/functions.zsh"

# --- Oh My Zsh ---------------------------------------------------------------
export ZSH="$HOME/.oh-my-zsh"
ZSH_THEME="powerlevel10k/powerlevel10k"
DISABLE_AUTO_UPDATE="true"
DISABLE_UPDATE_PROMPT="true"

# Minimal plugins — each adds startup time
plugins=(
  git
  docker
  docker-compose
  kubectl
  sudo
  colored-man-pages
  command-not-found
  zsh-autosuggestions
)

[[ -f "$ZSH/oh-my-zsh.sh" ]] && source "$ZSH/oh-my-zsh.sh"

# --- Powerlevel10k Prompt ----------------------------------------------------
[[ -f ~/.p10k.zsh ]] && source ~/.p10k.zsh

# --- fzf-tab (MUST be after compinit, before syntax highlighting) -----------
if command -v fzf >/dev/null 2>&1; then
  source <(fzf --zsh 2>/dev/null)
  # fzf-tab plugin
  if [[ -f "${ZSH_CUSTOM:-$HOME/.oh-my-zsh/custom}/plugins/fzf-tab/fzf-tab.plugin.zsh" ]]; then
    source "${ZSH_CUSTOM:-$HOME/.oh-my-zsh/custom}/plugins/fzf-tab/fzf-tab.plugin.zsh"
  fi
fi

# --- Fast Syntax Highlighting (replace slow zsh-syntax-highlighting) ---------
if [[ -f "${ZSH_CUSTOM:-$HOME/.oh-my-zsh/custom}/plugins/fast-syntax-highlighting/fast-syntax-highlighting.plugin.zsh" ]]; then
  source "${ZSH_CUSTOM:-$HOME/.oh-my-zsh/custom}/plugins/fast-syntax-highlighting/fast-syntax-highlighting.plugin.zsh"
elif [[ -f /usr/share/zsh/plugins/fast-syntax-highlighting/fast-syntax-highlighting.plugin.zsh ]]; then
  source /usr/share/zsh/plugins/fast-syntax-highlighting/fast-syntax-highlighting.plugin.zsh
else
  # Fallback to OMZ plugin (slower)
  source "${ZSH_CUSTOM:-$HOME/.oh-my-zsh/custom}/plugins/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh" 2>/dev/null || true
fi

# --- zsh-history-substring-search (bindings in keybindings.zsh) -------------
if [[ -f "${ZSH_CUSTOM:-$HOME/.oh-my-zsh/custom}/plugins/zsh-history-substring-search/zsh-history-substring-search.zsh" ]]; then
  source "${ZSH_CUSTOM:-$HOME/.oh-my-zsh/custom}/plugins/zsh-history-substring-search/zsh-history-substring-search.zsh"
fi

# --- Load keybindings AFTER plugins (autosuggestions, etc.) ------------------
source "$HOME/.config/zsh/keybindings.zsh"

# --- Atuin (History sync, encrypted) -----------------------------------------
command -v atuin >/dev/null && eval "$(atuin init zsh --disable-up-arrow)"

# --- Atuin (History sync, encrypted) -----------------------------------------
command -v atuin >/dev/null && eval "$(atuin init zsh --disable-up-arrow)"

# --- SDKMAN (Lazy Load) -----------------------------------------------------
sdk() {
  unfunction sdk
  export SDKMAN_DIR="$HOME/.sdkman"
  [[ -s "$SDKMAN_DIR/bin/sdkman-init.sh" ]] && source "$SDKMAN_DIR/bin/sdkman-init.sh"
  sdk "$@"
}

# --- NVM (Lazy Load) ---------------------------------------------------------
nvm() {
  unfunction nvm node npm npx
  export NVM_DIR="$HOME/.nvm"
  [[ -s "$NVM_DIR/nvm.sh" ]] && source "$NVM_DIR/nvm.sh"
  [[ -s "$NVM_DIR/bash_completion" ]] && source "$NVM_DIR/bash_completion"
  nvm "$@"
}
node() { nvm use default >/dev/null 2>&1; node "$@"; }
npm() { nvm use default >/dev/null 2>&1; npm "$@"; }
npx() { nvm use default >/dev/null 2>&1; npx "$@"; }

# --- zoxide (Fast directory jumping) ----------------------------------------
command -v zoxide >/dev/null && eval "$(zoxide init zsh)"

# --- direnv (Project env) ----------------------------------------------------
command -v direnv >/dev/null && eval "$(direnv hook zsh)"

# =============================================================================