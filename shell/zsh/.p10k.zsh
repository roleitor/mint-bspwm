# Powerlevel10k configuration — Mint BSPWM / Catppuccin
# Regenera o ajusta con: p10k configure

typeset -g POWERLEVEL9K_MODE=nerdfont-complete
typeset -g POWERLEVEL9K_SHORTEN_STRATEGY=truncate_to_unique
typeset -g POWERLEVEL9K_SHORTEN_DIR_LENGTH=3
typeset -g POWERLEVEL9K_SHORTEN_DELIMITER=…

typeset -g POWERLEVEL9K_LEFT_PROMPT_ELEMENTS=(
  os_icon
  context
  dir
  vcs
)

typeset -g POWERLEVEL9K_RIGHT_PROMPT_ELEMENTS=(
  status
  command_execution_time
  background_jobs
  time
  date
)

# Tiempo de ejecución solo si supera 2 segundos
typeset -g POWERLEVEL9K_COMMAND_EXECUTION_TIME_THRESHOLD=2000

# Formato de hora compacto
typeset -g POWERLEVEL9K_TIME_FORMAT='%D{%H:%M}'
typeset -g POWERLEVEL9K_TIME_FOREGROUND=242

# Git: muestra rama + cambios de forma compacta
typeset -g POWERLEVEL9K_VCS_CLEAN_FOREGROUND=114
typeset -g POWERLEVEL9K_VCS_UNTRACKED_FOREGROUND=178
typeset -g POWERLEVEL9K_VCS_MODIFIED_FOREGROUND=215

# No mostrar segmentos vacíos
typeset -g POWERLEVEL9K_EMPTY_SEGMENT_SEPARATOR=''
