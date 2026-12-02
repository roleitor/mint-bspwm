#!/usr/bin/env zsh
# =============================================================================
# Productivity Functions — terminal workflow helpers for developers
# =============================================================================

# Unalias grep/psg to avoid 'defining function based on alias' error
unalias grep psg 2>/dev/null

# --- Directory Navigation ----------------------------------------------------
mkcd() { mkdir -p "$1" && cd "$1"; }

# --- Archive Extraction ------------------------------------------------------
extract() {
    if [ -f "$1" ]; then
        case "$1" in
            *.tar.bz2)   tar xjf "$1" ;;
            *.tar.gz)    tar xzf "$1" ;;
            *.bz2)       bunzip2 "$1" ;;
            *.rar)       unrar x "$1" ;;
            *.gz)        gunzip "$1" ;;
            *.tar)       tar xf "$1" ;;
            *.tbz2)      tar xjf "$1" ;;
            *.tgz)       tar xzf "$1" ;;
            *.zip)       unzip "$1" ;;
            *.Z)         uncompress "$1" ;;
            *.7z)        7z x "$1" ;;
            *)           echo "'$1' cannot be extracted via extract()" ;;
        esac
    else
        echo "'$1' is not a valid file"
    fi
}

# --- Edit Script in ~/.local/bin via fzf ------------------------------------
se() {
    local choice
    choice=$(find "$HOME/.local/bin" -mindepth 1 -type f -printf '%P\n' 2>/dev/null | fzf --height 40% --reverse --border --prompt='Edit script: ') &&
    [ -f "$HOME/.local/bin/$choice" ] && $EDITOR "$HOME/.local/bin/$choice"
}

# --- FZF Git Log with Preview -----------------------------------------------
fzf-git-log() {
    git log --oneline --color=always -50 2>/dev/null |
    fzf --ansi --no-sort --reverse --tiebreak=index \
        --preview 'git show --color=always {1}' \
        --bind 'enter:execute(git show --color=always {1} | less -R)' \
        --header 'Git Log (Enter: show, Esc: cancel)' &&
    zle reset-prompt
}
zle -N fzf-git-log

# --- FZF Kill Process --------------------------------------------------------
fzf-kill() {
    local pid
    pid=$(ps -ef | sed 1d | fzf -m --header='[kill:process]' | awk '{print $2}') &&
    kill -"${1:-9}" "$pid"
    zle reset-prompt
}
zle -N fzf-kill

# --- Quick Weather -----------------------------------------------------------
wttr() { curl -s "wttr.in/${1:-}?format=3"; }

# --- IP Info -----------------------------------------------------------------
myip_f() { curl -s ifconfig.me; echo; }

# --- Port Check --------------------------------------------------------------
port() { ss -tulanp | command grep ":$1"; }

# --- Directory Size ----------------------------------------------------------
dush() { du -h --max-depth=1 "${1:-.}" | sort -hr; }

# --- Process Search ----------------------------------------------------------
psg() { ps aux | command grep -v grep | command grep -i "$1"; }

# --- Git Shortcuts -----------------------------------------------------------
gac() { git add -A && git commit -m "$1"; }
gacp() { git add -A && git commit -m "$1" && git push; }

# --- Docker Shortcuts --------------------------------------------------------
dclean() { docker system prune -af --volumes; }

# --- Kubernetes Shortcuts ----------------------------------------------------
kexec() { kubectl exec -it "$1" -- "${2:-/bin/bash}"; }
klogs() { kubectl logs -f "$1" "${2:---all-containers}"; }

# --- Systemd -----------------------------------------------------------------
sysr() { systemctl --user "$@"; }
sysrs() { sudo systemctl "$@"; }

# =============================================================================
# ADVANCED DEV FUNCTIONS
# =============================================================================

# --- Project Management ------------------------------------------------------
proj() {
  local dir
  dir=$(find ~/Projects ~/Dev ~/Code -maxdepth 2 -type d 2>/dev/null | fzf --height 50% --reverse --border --prompt='Project: ') && cd "$dir"
}

# --- Docker Functions ---
dsh() { docker exec -it "$1" "${2:-/bin/bash}"; }
dip() { docker inspect "$1" | jq -r '.[0].NetworkSettings.IPAddress'; }
dclean() { docker system prune -af --volumes; docker image prune -af; }
dlogsf() { docker logs -f "$1" --tail 100; }

# --- K8s Functions ---
kexec() { kubectl exec -it "$1" -- "${2:-/bin/bash}"; }
klogs() { kubectl logs -f "$1" --all-containers --tail=100; }
kport() { kubectl port-forward "$1" "$2"; }
kctxs() { kubectl config get-contexts -o name | fzf --height 30% --reverse | xargs kubectl config use-context; }
knss() { kubectl get ns -o name | sed 's/namespace\///' | fzf --height 30% --reverse | xargs kubectl config set-context --current --namespace; }

# --- Git Functions ---
gpr() { gh pr create --web; }
gprc() { gh pr checkout "$(gh pr list --json number,title --jq '.[] | "\(.number)\t\(.title)"' | fzf --height 30% --reverse | cut -f1)"; }
gcoi() { git checkout "$(git branch -a | fzf --height 40% --reverse | sed 's/^[* ]*//' | sed 's/remotes\/origin\///')"; }
gtag() { git tag -a "v$1" -m "Release v$1" && git push origin "v$1"; }
gstats() { git log --author="$(git config user.name)" --pretty=tformat: --numstat | awk '{add+=$1; subs+=$2; loc+=$1-$2} END {printf "Added: %s, Removed: %s, Net: %s\n", add, subs, loc}'; }

# --- Cargo/Rust ---
crun() { cargo run -- "$@"; }
ctest() { cargo test -- "$@" 2>&1 | head -100; }
cwatch() { cargo watch -x "run" -x "test"; }

# --- Search/Edit ---
fe() { fd --type f --hidden --exclude .git | fzf --height 50% --reverse --preview 'bat --color=always {}' | xargs -r nvim; }
fre() { rg --files --hidden --glob '!.git' | fzf --height 50% --reverse --preview 'bat --color=always {}' | xargs -r nvim; }

# --- Directory ---
cdf() { cd "$(fd --type d --hidden --exclude .git | fzf --height 40% --reverse --preview 'eza -T --icons -L 2 {}')"; }

# --- Process ---
fport() { ss -tulanp | fzf --height 40% --reverse --header='[port:process]'; }

# --- Utils ---
cheat() { curl -s "cheat.sh/$1"; }
tldrf() { tldr "$1" 2>/dev/null || curl -s "cheat.sh/$1"; }

# --- Benchmark ---
bench() { hyperfine --warmup 3 "$@"; }

# --- Code Stats ---
cstats() { tokei "$@" | head -30; }

# =============================================================================