# Mint BSPWM - Zsh + Oh My Zsh + Catppuccin
export EDITOR="nvim"
export VISUAL="$EDITOR"
export TERMINAL="kitty"
export FZF_DEFAULT_OPTS="--height 40% --layout=reverse --border --color=bg+:#313244,bg:#1e1e2e,spinner:#f5e0dc,hl:#f38ba8,fg:#cdd6f4,header:#f38ba8,info:#cba6f7,pointer:#f5e0dc,marker:#a6e3a1,fg+:#cdd6f4,prompt:#cba6f7,hl+:#f38ba8"

export ZSH="$HOME/.oh-my-zsh"
ZSH_THEME="powerlevel10k/powerlevel10k"

# Historial amplio y compartido entre terminales
HISTSIZE=50000
SAVEHIST=50000
setopt SHARE_HISTORY INC_APPEND_HISTORY HIST_IGNORE_DUPS HIST_IGNORE_SPACE
plugins=(
  git
  docker
  kubectl
  mvn
  npm
  sudo
  colored-man-pages
  command-not-found
  zsh-autosuggestions
  zsh-syntax-highlighting
)

# Powerlevel10k instant prompt (debe ir antes de Oh My Zsh)
if [[ -r "${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-${(%):-%n}.zsh" ]]; then
  source "${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-${(%):-%n}.zsh"
fi

[[ -f "$ZSH/oh-my-zsh.sh" ]] && source "$ZSH/oh-my-zsh.sh"

# Catppuccin prompt palette is configured by Powerlevel10k wizard.
[[ -f "$HOME/.p10k.zsh" ]] && source "$HOME/.p10k.zsh"

# SDKMAN
export SDKMAN_DIR="$HOME/.sdkman"
[[ -s "$SDKMAN_DIR/bin/sdkman-init.sh" ]] && source "$SDKMAN_DIR/bin/sdkman-init.sh"

# NVM
export NVM_DIR="$HOME/.nvm"
[[ -s "$NVM_DIR/nvm.sh" ]] && source "$NVM_DIR/nvm.sh"

# Useful aliases
alias ll='eza -lah --group-directories-first 2>/dev/null || ls -lah'
alias la='eza -a 2>/dev/null || ls -A'
alias ls='eza 2>/dev/null || command ls'
alias cat='batcat --paging=never 2>/dev/null || bat --paging=never 2>/dev/null || command cat'
alias ..='cd ..'
alias ...='cd ../..'
alias gst='git status -sb'
alias gl='git log --oneline --graph --decorate -15'
alias gco='git checkout'
alias dps='docker ps'
alias dcu='docker compose up -d'
alias dcd='docker compose down'
alias k='kubectl'
alias kns='kubectl config set-context --current --namespace'
alias mvnc='mvn clean'
alias mvnp='mvn clean package'

# zoxide
command -v zoxide >/dev/null && eval "$(zoxide init zsh)"
# fzf
command -v fzf >/dev/null && source <(fzf --zsh 2>/dev/null || true)
export PATH="$HOME/.opencode/bin:$PATH"
