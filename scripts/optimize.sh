#!/usr/bin/env bash
# optimize — gestor de recursos (RAM/CPU) para el entorno bspwm
# Uso: optimize <comando> [args]
#
# Comandos:
#   status              Resumen de RAM, swap y top procesos
#   pause <patron>      Congela (SIGSTOP) procesos que coincidan con el patrón
#   resume <patron>     Reanuda (SIGCONT) procesos congelados
#   pause-bg            Congela las apps pesadas configuradas en PAUSE_APPS
#   resume-bg           Reanuda las apps de PAUSE_APPS
#   lowprio <patron>    Baja la prioridad de CPU (renice +10) sin congelar
#   docker [--prune]    Muestra uso de Docker; --prune limpia build cache
#   firefox             Muestra consumo de memoria de Firefox
#
# NOTA: pausar congela la app por completo (la UI no responde).
# Sirve para liberar CPU al instante; la RAM se libera al cerrar la app.

set -uo pipefail

# Apps pesadas que se pueden "dormir" cuando no se usan.
# Edita esta lista según tu flujo de trabajo.
PAUSE_APPS=(
  "apidog"
  "element-desktop"
  "MongoDB Compass"
  "insomnia"
  "AFFiNE"
)

die() { echo "optimize: $*" >&2; exit 1; }

cmd_status() {
  echo "===== MEMORIA ====="
  free -h | awk 'NR==1 || NR==2 || NR==3'
  echo
  echo "===== TOP 10 POR RAM ====="
  ps -eo rss,pid,comm --sort=-rss | head -11 | awk '{printf "%8.0f MB  %-7s %s\n", $1/1024, $2, $3}'
  echo
  echo "===== TOP 10 POR CPU ====="
  ps -eo pcpu,pid,comm --sort=-pcpu | head -11 | awk '{printf "%6s%%  %-7s %s\n", $1, $2, $3}'
}

# Envía señal a procesos que coinciden con el patrón, excluyendo el propio
# script y su padre (el patrón aparece en sus argumentos y se autobloquearía).
_sigall() {
  local sig="$1" pat="$2" p c
  local -a pids=()
  while read -r p; do
    [[ $p == "$$" || $p == "$PPID" ]] && continue
    c=$(cat "/proc/$p/comm" 2>/dev/null) || continue
    # Excluir shells/wrappers: el patrón aparece en sus argumentos y
    # congelarlos colgaría la terminal o el script mismo.
    case $c in bash|zsh|sh|dash|fish|timeout|pgrep|xargs|env|optimize.sh) continue;; esac
    pids+=("$p")
  done < <(pgrep -f "$pat")
  ((${#pids[@]})) || return 1
  kill -"$sig" "${pids[@]}" 2>/dev/null
}

cmd_pause() {
  [[ $# -ge 1 ]] || die "uso: optimize pause <patron>"
  if _sigall STOP "$*"; then echo "Pausados: $*"; else echo "Sin coincidencias: $*"; fi
}

cmd_resume() {
  [[ $# -ge 1 ]] || die "uso: optimize resume <patron>"
  if _sigall CONT "$*"; then echo "Reanudados: $*"; else echo "Sin coincidencias: $*"; fi
}

_pause_or_resume() {
  local sig="$1"; shift
  local pat
  for pat in "${PAUSE_APPS[@]}"; do
    _sigall "$sig" "$pat" && echo "  ${sig} → $pat"
  done
}

cmd_pause_bg() {
  echo "Pausando apps pesadas (Ctrl+C no revierte, usa 'optimize resume-bg'):"
  _pause_or_resume STOP
  echo "Listo. RAM sigue reservada; CPU liberada. 'optimize resume-bg' las despierta."
}

cmd_resume_bg() { _pause_or_resume CONT; }

# ¿Alguna app de PAUSE_APPS está detenida (estado T)?
_any_paused() {
  local pat p s
  for pat in "${PAUSE_APPS[@]}"; do
    while read -r p; do
      s=$(<"/proc/$p/stat" 2>/dev/null) || continue
      s=${s##*) }
      [[ ${s%% *} == T* ]] && return 0
    done < <(pgrep -f "$pat")
  done
  return 1
}

cmd_toggle_bg() {
  if _any_paused; then
    cmd_resume_bg
    command -v dunstify >/dev/null && dunstify -u low "optimize: apps reanudadas" 2>/dev/null &
  else
    cmd_pause_bg
    command -v dunstify >/dev/null && dunstify -u low "optimize: apps pausadas" 2>/dev/null &
  fi
}

cmd_lowprio() {
  [[ $# -ge 1 ]] || die "uso: optimize lowprio <patron>"
  pgrep -f "$*" | xargs -r renice -n 10 -p >/dev/null 2>&1 \
    && echo "Prioridad baja aplicada a: $*" || echo "Sin coincidencias: $*"
}

cmd_docker() {
  command -v docker >/dev/null || die "docker no instalado"
  docker info >/dev/null 2>&1 || die "daemon de Docker no está corriendo (sudo systemctl start docker)"
  docker system df
  if [[ "${1:-}" == "--prune" ]]; then
    echo "Limpiando build cache (no borra imágenes ni contenedores)..."
    docker builder prune -f
  else
    echo "Para limpiar build cache: optimize docker --prune"
  fi
}

cmd_firefox() {
  local total count
  # Los procesos hijos de Firefox (Web Content, Isolated Web Co, etc.)
  # llevan 'firefox' en sus argumentos pero no en comm.
  total=$(ps -eo rss,args | awk '$0 ~ /firefox/ && $0 !~ /awk/ {s+=$1} END {printf "%.0f", s/1024}')
  count=$(pgrep -cf firefox 2>/dev/null || echo 0)
  echo "Firefox usa ~${total} MB en ${count} procesos"
  echo "Consejo: about:performance para ver pestañas pesadas"
}

case "${1:-status}" in
  status)      cmd_status ;;
  pause)       shift; cmd_pause "$@" ;;
  resume)      shift; cmd_resume "$@" ;;
  pause-bg)    cmd_pause_bg ;;
  resume-bg)   cmd_resume_bg ;;
  toggle-bg)   cmd_toggle_bg ;;
  lowprio)     shift; cmd_lowprio "$@" ;;
  docker)      shift; cmd_docker "$@" ;;
  firefox)     cmd_firefox ;;
  -h|--help|help) sed -n '2,20p' "$0" ;;
  *) die "comando desconocido: $1 (usa --help)" ;;
esac
