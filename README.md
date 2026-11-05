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

| Atajo | Acción |
|---|---|
| `Super + Enter` | Abrir Kitty |
| `Super + d` | Abrir Rofi |
| `Super + q` | Cerrar ventana enfocada |
| `Super + Shift + r` | Reiniciar BSPWM |
| `Super + Alt + r` | Recargar sxhkd |
| `Super + 1..9` | Cambiar escritorio |
| `Super + Shift + 1..9` | Mover ventana a escritorio |
| `Super + f` | Alternar fullscreen |
| `Super + Space` | Alternar flotante |
| `Super + Escape` | Menú de energía |

## Shell

El módulo `shell` instala Zsh y Oh My Zsh para el usuario actual, además de
plugins de autosugerencias y resaltado. No ejecuta `chsh`: el cambio de shell
predeterminado es manual y opcional:

```bash
chsh -s "$(command -v zsh)"
```

Cierra sesión y vuelve a entrar para aplicar el cambio.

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
