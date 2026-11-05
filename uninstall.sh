#!/usr/bin/env bash
set -Eeuo pipefail
ROOT="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
remove_link() {
  local target="$1"
  if [[ -L "$target" && "$(readlink "$target")" == "$ROOT/"* ]]; then
    rm "$target"
    echo "Eliminado enlace: $target"
  fi
}
for target in \
  "$HOME/.config/bspwm" "$HOME/.config/sxhkd" "$HOME/.config/polybar" \
  "$HOME/.config/rofi" "$HOME/.config/picom" "$HOME/.config/dunst" \
  "$HOME/.config/kitty" "$HOME/.zshrc"; do
  remove_link "$target"
done
echo "Enlaces retirados. No se han eliminado paquetes, respaldos ni datos de usuario."
