#!/usr/bin/env bash
set -Eeuo pipefail
echo "===== DISTRIBUTION ====="
cat /etc/linuxmint/info 2>/dev/null || cat /etc/os-release
echo "===== SESSION ====="
printf 'XDG_SESSION_TYPE=%s\n' "${XDG_SESSION_TYPE:-unknown}"
echo "===== GRAPHICS ====="
command -v inxi >/dev/null && inxi -G || true
echo "===== DEFAULT NETWORK INTERFACE ====="
ip -o route get 1.1.1.1 2>/dev/null | awk '''{for (i=1;i<=NF;i++) if ($i=="dev") {print $(i+1); exit}}''' || true
echo "===== APT PACKAGE CANDIDATES ====="
apt-cache policy bspwm sxhkd polybar rofi picom dunst kitty zsh 2>/dev/null || true
