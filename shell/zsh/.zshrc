#!/usr/bin/env zsh
# =============================================================================
# Native ZSH Config - Optimized for Speed (<50ms startup)
# No Oh-My-Zsh, no plugin managers - pure native performance
# =============================================================================

# --- Instant Prompt (Powerlevel10k) - MUST BE FIRST ---
if [[ -r "${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-${(%):-%n}.zsh" ]]; then
  source "${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-${(%):-%n}.zsh"
fi

# --- Basic Options ---
setopt autocd              # cd by typing directory name
setopt interactive_comments # allow comments in interactive shell
setopt no_beep             # no bell on error
stty stop undef 2>/dev/null # disable Ctrl+S freeze

# --- History ---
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

# --- Completion System (Fast: cache + compile) ---
autoload -Uz compinit
_zcompdump="${ZSH_COMPDUMP:-${XDG_CACHE_HOME:-$HOME/.cache}/zsh/zcompdump}"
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

# --- Load Modular Config Files ---
source "$HOME/.config/zsh/profile"
source "$HOME/.config/zsh/aliasrc"
source "$HOME/.config/zsh/functions.zsh"

# --- Oh-My-Zsh REPLACEMENT: Native plugins ---
# Load fzf-tab (MUST be after compinit, before syntax highlighting)
if command -v fzf >/dev/null 2>&1; then
  source <(fzf --zsh 2>/dev/null)
  [[ -f "${ZSH_CUSTOM:-$HOME/.oh-my-zsh/custom}/plugins/fzf-tab/fzf-tab.plugin.zsh" ]] && \
    source "${ZSH_CUSTOM:-$HOME/.oh-my-zsh/custom}/plugins/fzf-tab/fzf-tab.plugin.zsh"
fi

# Fast Syntax Highlighting (replace slow zsh-syntax-highlighting)
if [[ -f "${ZSH_CUSTOM:-$HOME/.oh-my-zsh/custom}/plugins/fast-syntax-highlighting/fast-syntax-highlighting.plugin.zsh" ]]; then
  source "${ZSH_CUSTOM:-$HOME/.oh-my-zsh/custom}/plugins/fast-syntax-highlighting/fast-syntax-highlighting.plugin.zsh"
elif [[ -f /usr/share/zsh/plugins/fast-syntax-highlighting/fast-syntax-highlighting.plugin.zsh ]]; then
  source /usr/share/zsh/plugins/fast-syntax-highlighting/fast-syntax-highlighting.plugin.zsh
fi

# zsh-history-substring-search
if [[ -f "${ZSH_CUSTOM:-$HOME/.oh-my-zsh/custom}/plugins/zsh-history-substring-search/zsh-history-substring-search.zsh" ]]; then
  source "${ZSH_CUSTOM:-$HOME/.oh-my-zsh/custom}/plugins/zsh-history-substring-search/zsh-history-substring-search.zsh"
fi

# zsh-autosuggestions
if [[ -f "${ZSH_CUSTOM:-$HOME/.oh-my-zsh/custom}/plugins/zsh-autosuggestions/zsh-autosuggestions.zsh" ]]; then
  source "${ZSH_CUSTOM:-$HOME/.oh-my-zsh/custom}/plugins/zsh-autosuggestions/zsh-autosuggestions.zsh"
fi

# --- Powerlevel10k Prompt ---
[[ -f ~/.p10k.zsh ]] && source ~/.p10k.zsh

# --- Keybindings (load AFTER plugins) ---
source "$HOME/.config/zsh/keybindings.zsh"

# --- External Tools Integration ---
# Atuin (History sync, encrypted)
command -v atuin >/dev/null && eval "$(atuin init zsh --disable-up-arrow)"

# SDKMAN (Lazy Load)
sdk() {
  unfunction sdk
  export SDKMAN_DIR="$HOME/.sdkman"
  [[ -s "$SDKMAN_DIR/bin/sdkman-init.sh" ]] && source "$SDKMAN_DIR/bin/sdkman-init.sh"
  sdk "$@"
}

# NVM (Lazy Load)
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

# Zoxide (Fast directory jumping)
command -v zoxide >/dev/null && eval "$(zoxide init zsh)"

# Direnv (Project env)
command -v direnv >/dev/null && eval "$(direnv hook zsh)"

# =============================================================================