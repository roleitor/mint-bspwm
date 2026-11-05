#!/usr/bin/env bash
set -euo pipefail
printf '\n%s\n' "  MINT BSPWM"
printf '  Host: %s\n' "$(hostname)"
printf '  Kernel: %s\n' "$(uname -r)"
printf '  Session: %s\n' "${XDG_SESSION_TYPE:-unknown}"
if command -v lsb_release >/dev/null; then
  printf '  OS: %s\n' "$(lsb_release -ds)"
fi
if command -v free >/dev/null; then
  free -h
fi
