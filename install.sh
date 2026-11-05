#!/usr/bin/env bash
set -Eeuo pipefail

ROOT="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
STATE="${XDG_STATE_HOME:-$HOME/.local/state}/mint-bspwm"
BACKUP="$STATE/backups/$(date +%Y%m%d-%H%M%S)"
DRY_RUN=0
declare -a MODULES=()

usage() {
  cat <<'EOF'
Uso: ./install.sh [--dry-run] (--desktop|--shell|--development|--devops|--cli|--all)...
Ejemplo: ./install.sh --dry-run --all
EOF
}

while (($#)); do
  case "$1" in
    --dry-run) DRY_RUN=1 ;;
    --desktop|--shell|--development|--devops|--cli) MODULES+=("${1#--}") ;;
    --all) MODULES+=(desktop shell development devops cli) ;;
    -h|--help) usage; exit 0 ;;
    *) echo "Opción desconocida: $1" >&2; usage; exit 2 ;;
  esac
  shift
done

((${#MODULES[@]})) || { usage; exit 2; }
mapfile -t MODULES < <(printf '%s\n' "${MODULES[@]}" | sort -u)

run() {
  printf '+'
  printf ' %q' "$@"
  printf '\n'
  (( DRY_RUN )) || "$@"
}

if [[ ! -r /etc/os-release ]]; then
  echo "No se puede identificar la distribución." >&2; exit 1
fi
. /etc/os-release
if ! command -v apt-get >/dev/null || [[ ! "${ID:-}" =~ ^(linuxmint|ubuntu|debian|pop)$ && ! " ${ID_LIKE:-} " =~ (debian|ubuntu) ]]; then
  echo "Este instalador requiere una distribución basada en APT." >&2; exit 1
fi

if [[ "$DRY_RUN" -eq 0 ]]; then
  mkdir -p "$BACKUP"
  echo "Respaldos: $BACKUP"
fi

declare -A PKG=(
  [desktop]="bspwm sxhkd polybar rofi picom dunst kitty thunar feh flameshot xsettingsd lxappearance papirus-icon-theme fonts-font-awesome fonts-jetbrains-mono"
  [shell]="zsh tmux curl git"
  [development]="git neovim unzip zip curl ca-certificates"
  [devops]="curl ca-certificates gnupg"
  [cli]="fzf zoxide ripgrep fd-find bat btop"
)

# Actualiza índices una sola vez y consolida paquetes de todos los módulos.
declare -A SEEN_PACKAGES=()
declare -a REQUESTED_PACKAGES=() AVAILABLE_PACKAGES=()
for module in "${MODULES[@]}"; do
  echo "==> Módulo: $module"
  for package in ${PKG[$module]}; do
    if [[ -z "${SEEN_PACKAGES[$package]:-}" ]]; then
      SEEN_PACKAGES[$package]=1
      REQUESTED_PACKAGES+=("$package")
    fi
  done
done

run sudo apt-get update
for package in "${REQUESTED_PACKAGES[@]}"; do
  if apt-cache show "$package" >/dev/null 2>&1; then
    AVAILABLE_PACKAGES+=("$package")
  else
    echo "Aviso: paquete no disponible en APT: $package" >&2
  fi
done
if ((${#AVAILABLE_PACKAGES[@]})); then
  run sudo apt-get install -y "${AVAILABLE_PACKAGES[@]}"
fi

backup_and_link() {
  local source="$1" target="$2"
  [[ -e "$source" ]] || return 0
  if [[ -L "$target" && "$(readlink "$target")" == "$source" ]]; then
    echo "Ya enlazado: $target"; return 0
  fi
  if [[ -e "$target" || -L "$target" ]]; then
    if (( DRY_RUN )); then
      echo "Respaldaría $target en $BACKUP"
    else
      mkdir -p "$BACKUP$(dirname "$target")"
      mv "$target" "$BACKUP$target"
    fi
  fi
  run mkdir -p "$(dirname "$target")"
  run ln -s "$source" "$target"
}

if [[ " ${MODULES[*]} " == *" desktop "* ]]; then
  backup_and_link "$ROOT/desktop/bspwm" "$HOME/.config/bspwm"
  backup_and_link "$ROOT/desktop/sxhkd" "$HOME/.config/sxhkd"
  backup_and_link "$ROOT/desktop/polybar" "$HOME/.config/polybar"
  backup_and_link "$ROOT/desktop/rofi" "$HOME/.config/rofi"
  backup_and_link "$ROOT/desktop/picom" "$HOME/.config/picom"
  backup_and_link "$ROOT/desktop/dunst" "$HOME/.config/dunst"
  backup_and_link "$ROOT/terminal/kitty" "$HOME/.config/kitty"
fi

if [[ " ${MODULES[*]} " == *" shell "* ]]; then
  backup_and_link "$ROOT/shell/zsh/.zshrc" "$HOME/.zshrc"
  if (( DRY_RUN )); then
    echo "+ Instalar Oh My Zsh si no existe (script oficial de GitHub)"
    echo "+ Clonar zsh-autosuggestions y zsh-syntax-highlighting si no existen"
    echo "+ Clonar Powerlevel10k si no existe"
  else
    if [[ ! -d "$HOME/.oh-my-zsh" ]]; then
      echo "Instalando Oh My Zsh (instalador oficial)..."
      RUNZSH=no CHSH=no KEEP_ZSHRC=yes \
        sh -c "$(curl -fsSL https://raw.githubusercontent.com/ohmyzsh/ohmyzsh/master/tools/install.sh)"
    fi
    ZSH_CUSTOM="${ZSH_CUSTOM:-$HOME/.oh-my-zsh/custom}"
    mkdir -p "$ZSH_CUSTOM/plugins"
    for plugin in zsh-autosuggestions zsh-syntax-highlighting; do
      if [[ ! -d "$ZSH_CUSTOM/plugins/$plugin" ]]; then
        git clone "https://github.com/zsh-users/$plugin.git" "$ZSH_CUSTOM/plugins/$plugin"
      fi
    done
    if [[ ! -d "$ZSH_CUSTOM/themes/powerlevel10k" ]]; then
      git clone --depth=1 https://github.com/romkatv/powerlevel10k.git "$ZSH_CUSTOM/themes/powerlevel10k"
    fi
  fi
fi

if [[ " ${MODULES[*]} " == *" development "* ]]; then
  if (( DRY_RUN )); then
    echo "+ Instalar SDKMAN si no existe (get.sdkman.io)"
    echo "+ Instalar NVM v0.40.3 si no existe (GitHub)"
  else
    if [[ ! -d "$HOME/.sdkman" ]]; then
      curl -fsSL https://get.sdkman.io | bash
    fi
    if [[ ! -d "$HOME/.nvm" ]]; then
      curl -fsSL https://raw.githubusercontent.com/nvm-sh/nvm/v0.40.3/install.sh | bash
    fi
  fi
fi

if [[ " ${MODULES[*]} " == *" devops "* ]]; then
  echo "Docker/Kubernetes/Helm: instalación del motor y repositorios externos queda manual"
  echo "para respetar la política del equipo. Consulta README.md."
fi

if (( DRY_RUN )); then
  echo "Simulación completada: no se instalaron paquetes ni se modificaron archivos."
else
  echo "Instalación de módulos completada. Revisa los avisos anteriores."
fi
echo "No se ha cambiado el display manager ni el shell predeterminado."
