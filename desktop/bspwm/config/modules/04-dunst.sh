#!/bin/sh
# =============================================================================
# Module 04-dunst — Generate dunstrc from rice variables
# =============================================================================

_write() {
    target=$1
    dir=$(dirname "$target")
    mkdir -p "$dir"
    tmp=$(mktemp "$dir/.tmp.XXXXXX") || return 1
    cat >"$tmp" || { rm -f "$tmp"; return 1; }
    mv -f "$tmp" "$target" || { rm -f "$tmp"; return 1; }
}

_write "${HOME}/.config/dunst/dunstrc" <<EOF
[global]
    monitor = 0
    follow = mouse
    geometry = "320x5-20+60"
    indicate_hidden = yes
    shrink = no
    transparency = ${dunst_transparency:-0}
    separator_height = 2
    padding = 12
    horizontal_padding = 12
    frame_width = ${dunst_border:-1}
    frame_color = "${dunst_frame_color:-${accent}}"
    corner_radius = ${dunst_corner_radius:-8}
    font = ${dunst_font:-"JetBrainsMono Nerd Font 10"}
    icon_theme = "${dunst_icon_theme:-Catppuccin-Mocha}"
    markup = full
    format = "<b>%s</b>\n%b"
    alignment = left
    show_age_threshold = 60
    word_wrap = yes
    ignore_newline = no
    stack_duplicates = true
    hide_duplicate_count = false
    show_indicators = yes
    idle_threshold = 120
    sticky_history = yes
    history_length = 20
    browser = /usr/bin/firefox
    icon_position = left
    min_icon_size = 32
    max_icon_size = 48
    icon_path = /usr/share/icons/Catppuccin-Mocha:/usr/share/icons/hicolor:/usr/share/icons/Adwaita

[urgency_low]
    background = "${bg}"
    foreground = "${fg}"
    frame_color = "${black}"
    timeout = 5
    icon = "󰋼"

[urgency_normal]
    background = "${bg}"
    foreground = "${fg}"
    frame_color = "${blue}"
    timeout = 8
    icon = "󰍦"

[urgency_critical]
    background = "${bg}"
    foreground = "${fg}"
    frame_color = "${red}"
    timeout = 0
    icon = "󰀦"

; ============================================================================
; RULES - Application specific notification styling
; ============================================================================

[rule_battery]
    appname = "battery"
    urgency = critical
    format = "<b>⚠ Battery</b>\n%b"

[rule_brightness]
    appname = "brightnessctl"
    format = "<b>󰃠 Brightness</b>\n%b"

[rule_volume]
    appname = "pamixer"
    format = "<b>󰕾 Volume</b>\n%b"

[rule_networkmanager]
    appname = "nm-applet"
    format = "<b>󰖩 Network</b>\n%b"

[rule_terminal]
    appname = "kitty"
    format = "<b>󰆍 Terminal</b>\n%b"

[rule_wezterm]
    appname = "wezterm"
    format = "<b>󰆍 WezTerm</b>\n%b"

[rule_code]
    appname = "code"
    format = "<b>󰨞 VS Code</b>\n%b"

[rule_github]
    appname = "github-desktop"
    format = "<b>󰊤 GitHub</b>\n%b"

[rule_discord]
    appname = "discord"
    format = "<b>󰙯 Discord</b>\n%b"
    urgency = normal

[rule_slack]
    appname = "slack"
    format = "<b>󰒱 Slack</b>\n%b"
    urgency = normal

[rule_telegram]
    appname = "telegram-desktop"
    format = "<b>󰍥 Telegram</b>\n%b"
    urgency = normal

[rule_firefox]
    appname = "firefox"
    format = "<b>󰈹 Firefox</b>\n%b"

[rule_chrome]
    appname = "google-chrome"
    format = "<b>󰊯 Chrome</b>\n%b"

[rule_thunar]
    appname = "thunar"
    format = "<b>󰉋 Thunar</b>\n%b"

[rule_pavucontrol]
    appname = "pavucontrol"
    format = "<b>󰕾 Audio</b>\n%b"

[rule_blueman]
    appname = "blueman-manager"
    format = "<b>󰂯 Bluetooth</b>\n%b"
EOF

# =============================================================================