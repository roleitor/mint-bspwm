#!/bin/sh
# =============================================================================
# Module 02-bar — Generate polybar colors.ini from rice variables
# =============================================================================

_write() {
    target=$1
    dir=$(dirname "$target")
    mkdir -p "$dir"
    tmp=$(mktemp "$dir/.tmp.XXXXXX") || return 1
    cat >"$tmp" || { rm -f "$tmp"; return 1; }
    mv -f "$tmp" "$target" || { rm -f "$tmp"; return 1; }
}

# Generate colors.ini for polybar (single config.ini uses these)
_write "${HOME}/.config/polybar/colors.ini" <<EOF
;; Colors generated for ${RICE} theme
[colors]
; Catppuccin Mocha
background = ${bg}
background-alt = ${bg_alt}
foreground = ${fg}
primary = ${accent}
secondary = ${blue}
accent = ${pink}

success = ${green}
warning = ${yellow}
error = ${red}
info = ${blue}

border = ${black}
text-muted = ${grey}
text-dim = ${black_bright}
EOF

# Also generate colors.scss for eww (if used)
_write "${HOME}/.config/bspwm/bars/${main_bar}/colors.scss" <<EOF
\$bg: ${bg};
\$bg-alt: ${bg_alt};
\$fg: ${fg};
\$primary: ${accent};
\$secondary: ${blue};
\$accent: ${pink};

\$success: ${green};
\$warning: ${yellow};
\$error: ${red};
\$info: ${blue};

\$border: ${black};
\$text-muted: ${grey};
\$text-dim: ${black_bright};
EOF

# =============================================================================