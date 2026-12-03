#!/usr/bin/env bash
# =============================================================================
# Rofi WiFi Menu - NetworkManager integration
# =============================================================================

# Get current connection
current_ssid=$(nmcli -t -f active,ssid dev wifi | grep '^yes' | cut -d: -f2)

# Build menu
{
    echo "🔍 Scan Networks"
    echo "📶 Toggle WiFi"
    echo "⚙️  Network Settings"
    echo "---"
    nmcli -f SSID,SECURITY,SIGNAL,ACTIVE dev wifi list --rescan no 2>/dev/null | \
    awk -F: 'NR>1 && $1!="" {
        icon="📶"
        if ($4=="yes") icon="✅"
        printf "%s %-30s 🔒%-10s 📶%s%%\n", icon, $1, $2, $3
    }'
} | rofi -dmenu -p "WiFi" -theme ~/.config/rofi/catppuccin-mocha.rasi -i | \
while read -r line; do
    case "$line" in
        "🔍 Scan Networks")
            nmcli dev wifi rescan
            exec "$0"
            ;;
        "📶 Toggle WiFi")
            nmcli radio wifi off && sleep 1 && nmcli radio wifi on
            exec "$0"
            ;;
        "⚙️  Network Settings")
            nm-connection-editor &
            ;;
        "✅"*|"📶"*)
            ssid=$(echo "$line" | awk '{print $2}')
            if nmcli -t -f active,ssid dev wifi | grep -q "^yes:$ssid$"; then
                notify-send "WiFi" "Already connected to $ssid"
            else
                password=$(rofi -dmenu -p "Password for $ssid" -password -theme ~/.config/rofi/catppuccin-mocha.rasi)
                [[ -n "$password" ]] && nmcli dev wifi connect "$ssid" password "$password" && \
                    notify-send "WiFi" "Connected to $ssid" || \
                    notify-send "WiFi" "Failed to connect to $ssid" -u critical
            fi
            ;;
    esac
done