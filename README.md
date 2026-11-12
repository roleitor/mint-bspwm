# Mint BSPWM

Dotfiles modulares para Linux Mint / Ubuntu con BSPWM, Catppuccin Mocha,
Oh My Zsh, Polybar, Rofi, Picom, Dunst, Kitty, herramientas CLI y módulos
opcionales de desarrollo y DevOps.

> Diseñado para convivir con Cinnamon. No elimina el escritorio existente,
> no modifica el gestor de inicio de sesión y no instala paquetes de Arch/AUR.

## Compatibilidad objetivo: Linux Mint 21.1 Vera

- Base Ubuntu 22.04 LTS (Jammy), sesión X11.
- Intel UHD 630 + AMD Radeon 550: se conservan los controladores existentes.
- Polybar detecta la interfaz de red por la ruta predeterminada.
- El módulo de batería está desactivado por defecto para equipos de escritorio.

Linux Mint 21.1 es una versión antigua de la serie Mint 21. Confirma con TI
que el equipo recibe actualizaciones de seguridad antes de desplegar cambios.

## Requisitos

- Linux Mint o Ubuntu con `apt`.
- Sesión X11 para BSPWM (BSPWM no es un compositor Wayland).
- Cuenta con `sudo` para instalar paquetes del sistema.
- Conexión a Internet para instalar Oh My Zsh y plugins opcionales.

## Instalación

Clona el repositorio y entra al directorio:

```bash
git clone https://github.com/USUARIO/mint-bspwm.git
cd mint-bspwm
```

Revisa primero qué hará el instalador:

```bash
./install.sh --dry-run --all
```

Instala por módulos:

```bash
./install.sh --desktop
./install.sh --shell
./install.sh --development
./install.sh --devops
./install.sh --cli
```

O instala todo:

```bash
./install.sh --all
```

El instalador:
- Comprueba que el sistema use APT.
- Crea una copia de seguridad en `~/.local/state/mint-bspwm/backups/`.
- Instala paquetes APT declarados por módulo.
- Crea enlaces simbólicos sin sobrescribir archivos existentes.
- Conserva Cinnamon y el gestor de inicio de sesión.
- No cambia automáticamente la sesión ni el shell predeterminado.

## Iniciar BSPWM

Después de instalar `desktop`, cierra la sesión. En el selector de sesiones
del gestor de inicio, elige **bspwm**. Si no aparece, revisa que exista
`/usr/share/xsessions/bspwm.desktop` y consulta los registros de tu display
manager. Mantén Cinnamon disponible como alternativa.

## Teclas principales

Todos los atajos usan la tecla **Super** (Windows/Command).

### Aplicaciones

| Atajo | Acción |
|---|---|
| `Super + Enter` | Abrir Kitty (terminal) |
| `Super + d` | Abrir Rofi (lanzador de aplicaciones) |
| `Super + e` | Abrir Thunar (archivos) |
| `Super + Escape` | Menú de energía ( apagar / reiniciar / salir ) |

### Escritorios

| Atajo | Acción |
|---|---|
| `Super + 1..9` | Cambiar al escritorio |
| `Super + Shift + 1..9` | Mover la ventana enfocada a ese escritorio |

> Con dos monitores los escritorios están repartidos: **HDMI-1** tiene los
> escritorios 1-5 y **DP-3** los 6-9 (ver `desktop/bspwm/bspwmrc`). Al cambiar
> a un escritorio del otro monitor, el foco salta a esa pantalla.

### Ventanas

| Atajo | Acción |
|---|---|
| `Super + q` | Cerrar ventana enfocada |
| `Super + Flechas` | Enfocar ventana en esa dirección |
| `Super + Shift + Flechas` | Intercambiar ventana en esa dirección |
| `Super + f` | Alternar pantalla completa |
| `Super + Space` | Alternar ventana flotante |
| `Super + Shift + Space` | Forzar ventana a mosaico (tile) |
| `Super + ,` / `Super + .` | Ciclar entre ventanas (anterior / siguiente) |

### Sistema

| Atajo | Acción |
|---|---|
| `Super + Shift + r` | Reiniciar BSPWM (recarga `bspwmrc`) |
| `Super + Alt + r` | Recargar configuración de sxhkd |

Para añadir o cambiar atajos edita `desktop/sxhkd/sxhkdrc` y recarga con
`Super + Alt + r`.

## Shell

El módulo `shell` instala Zsh y Oh My Zsh para el usuario actual, además de
plugins de autosugerencias y resaltado. No ejecuta `chsh`: el cambio de shell
predeterminado es manual y opcional:

```bash
chsh -s "$(command -v zsh)"
```

Cierra sesión y vuelve a entrar para aplicar el cambio.

### Usuarios de dominio (LDAP/SSSD)

En equipos con usuario de dominio (p. ej. SSSD), la cuenta no existe en
`/etc/passwd` local y `chsh` falla con
`user '...' does not exist in /etc/passwd`. El shell está gestionado
centralmente y no debe modificarse.

Workaround aplicado en el equipo de referencia: cualquier bash interactivo
ejecuta `exec /usr/bin/zsh` al final de `~/.bashrc`, de modo que todas las
terminales abren zsh sin tocar el shell del sistema:

```bash
if [[ -z "${ZSH_VERSION:-}" && -z "${BASH_EXEC_ZSH:-}" ]]; then
  export BASH_EXEC_ZSH=1
  exec /usr/bin/zsh
fi
```

- `BASH_EXEC_ZSH` evita bucles de execución; las terminales nuevas reciben un
  entorno limpio y vuelven a entrar en zsh.
- Para abrir bash real cuando se necesite:
  `env -u BASH_EXEC_ZSH bash`.
- Kitty además declara `shell /usr/bin/zsh` en `kitty.conf`, por lo que abre
  zsh directamente sin pasar por bash.
- `~/.bashrc` es un archivo local y no está enlazado a este repositorio.

### Powerlevel10k y herramientas CLI

- `shell/zsh/.p10k.zsh` contiene la configuración del prompt (modo
  `nerdfont-complete`). Está enlazado como `~/.p10k.zsh`. Para rehacerlo:
  `p10k configure`.
- `.zshrc` activa el *instant prompt* de p10k (debe ir antes de
  `oh-my-zsh.sh`) e historial compartido de 50 000 entradas entre terminales.
- Las herramientas `eza`, `bat`/`batcat`, `fd`, `rg`, `zoxide` y `fzf` pueden
  instalarse sin sudo en `~/.local/bin` desde los releases oficiales de GitHub
  (versiones estables publicadas hace más de 7 días).

## Optimización de recursos

Aplicado en el equipo de referencia (i7-8700, 16 GB RAM, HDD SMR):

### Swap y protección contra bloqueos

- **earlyoom** (`sudo apt install earlyoom`): demonio que vigila RAM/swap y
  termina al proceso más pesado antes de que el sistema se congele. Activo por
  defecto con `EARLYOOM_ARGS="-r 3600"` en `/etc/default/earlyoom`.
- **zram-tools** (`sudo apt install zram-tools`): swap comprimido en RAM.
  Configuración recomendada en `/etc/default/zramswap`:

  ```bash
  ALGO=zstd
  PERCENT=50
  PRIORITY=100
  ```

  Luego `sudo systemctl restart zramswap`. La prioridad 100 hace que el kernel
  use zram antes que el swap en disco. No requiere reinicio.
- **swappiness** (opcional): con zram se puede ser más agresivo:

  ```bash
  echo "vm.swappiness=80" | sudo tee /etc/sysctl.d/99-swappiness.conf
  sudo sysctl --system
  ```

### Script `optimize`

`scripts/optimize.sh` está enlazado como `~/.local/bin/optimize`:

| Comando | Acción |
|---|---|
| `optimize status` | RAM, swap y top procesos |
| `optimize firefox` | Consumo real de memoria de Firefox |
| `optimize pause <patron>` / `resume` | Congela/reanuda procesos (SIGSTOP/SIGCONT) |
| `optimize pause-bg` / `resume-bg` | Ídem para las apps de `PAUSE_APPS` |
| `optimize toggle-bg` | Alterna pause/resume automáticamente |
| `optimize lowprio <patron>` | Baja prioridad de CPU (renice +10) |
| `optimize docker [--prune]` | Estado de Docker y limpieza de build cache |

- La lista `PAUSE_APPS` se edita al inicio del script.
- Atajo integrado: **`Super + Shift + P`** alterna pause/resume con
  notificación de dunst (ver `desktop/sxhkd/sxhkdrc`).
- Pausar libera CPU, no RAM; la RAM solo se recupera cerrando apps.
- El script excluye shells/wrappers para no autobloquearse.

### Firefox

`user.js` en el perfil activo (`~/.mozilla/firefox/*default-release/user.js`)
limita procesos de contenido, caché de sesión e historial por pestaña, y
deshabilita prelaunch de procesos. Se aplica al reiniciar Firefox. La extensión
**Auto Tab Discard** ya instalada apoya descargando pestañas inactivas.

### Pendientes conocidos

- `/etc/docker/daemon.json` apunta `data-root` al home de otro usuario
  (`/home/<otro>/docker`), lo que impide `docker system df`/`builder prune`.
  Requiere corrección con sudo o validación con TI.
- El swap de disco (~6.9 GB en uso) no se mueve solo; para recuperarlo cuando
  haya RAM libre: `sudo swapoff -a && sudo swapon -a` (tarda en HDD).

## Módulos

- `desktop`: BSPWM, sxhkd, Polybar, Rofi, Picom, Dunst, Kitty, Thunar.
- `shell`: Zsh, Oh My Zsh, plugins, Powerlevel10k, Tmux.
- `development`: Git, Neovim, SDKMAN (Java/Maven/Gradle), NVM (Node.js).
- `devops`: Docker Engine desde repositorios de la distribución cuando esté
  disponible, Compose plugin, kubectl y Helm opcionales.
- `cli`: fzf, zoxide, eza, bat, fd-find, ripgrep, btop, yazi cuando el paquete
  exista en los repositorios habilitados.

## Verificación previa

```bash
./install.sh --dry-run --desktop --shell --development --devops --cli
apt-cache policy bspwm sxhkd polybar rofi picom dunst kitty zsh
```

No se agregan PPAs ni repositorios externos automáticamente.

## Notas de seguridad y políticas corporativas

Este proyecto no desactiva controles corporativos, proxy, antivirus, firewall,
EDR, certificados ni políticas de administración. En equipos administrados,
confirma qué instalaciones están autorizadas. Los instaladores de SDKMAN,
NVM y Oh My Zsh descargan código de sus proyectos oficiales; inspecciona los
scripts antes de ejecutarlos si tu política lo exige.

## Personalización

Los archivos se mantienen en este repositorio y se enlazan a `~/.config`.
Modifica primero el repositorio y luego vuelve a ejecutar el módulo pertinente.
Los temas están centralizados en `themes/catppuccin.env`.

## Desinstalación

`./uninstall.sh` elimina únicamente enlaces simbólicos que apunten a este
repositorio. No elimina paquetes ni borra respaldos.
