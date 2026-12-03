#!/usr/bin/env bash
# =============================================================================
# Rofi Bluetooth Menu - bluetoothctl integration
# =============================================================================

# Check if bluetooth is powered
powered=$(bluetoothctl show 2>/dev/null | grep 'Powered: yes' || echo "")

# Build menu
{
    if [[ -n "$powered" ]]; then
        echo "🔵 Disable Bluetooth"
    else
        echo "🔵 Enable Bluetooth"
    fi
    echo "🔍 Scan Devices"
    echo "📋 Paired Devices"
    echo "⚙️  Bluetooth Settings"
    echo "---"

    if [[ -n "$powered" ]]; then
        # List paired devices
        bluetoothctl paired-devices 2>/dev/null | while read -r mac name; do
            connected=$(bluetoothctl info "$mac" 2>/dev/null | grep 'Connected: yes' || echo "")
            icon="🔗"
            [[ -n "$connected" ]] && icon="✅"
            echo "$icon $name ($mac)"
        done
    fi
} | rofi -dmenu -p "Bluetooth" -theme ~/.config/rofi/catppuccin-mocha.rasi -i | \
while read -r line; do
    case "$line" in
        "🔵 Enable Bluetooth")
            bluetoothctl power on
            exec "$0"
            ;;
        "🔵 Disable Bluetooth")
            bluetoothctl power off
            exec "$0"
            ;;
        "🔍 Scan Devices")
            bluetoothctl scan on &
            sleep 3
            bluetoothctl scan off
            exec "$0"
            ;;
        "📋 Paired Devices")
            # Just refresh
            exec "$0"
            ;;
        "⚙️  Bluetooth Settings")
            blueman-manager &
            ;;
        "✅"*|"🔗"*)
            mac=$(echo "$line" | grep -oE '([0-9A-F]{2}:){5}[0-9A-F]{2}')
            name=$(echo "$line" | sed 's/^[✅🔗] *//' | sed "s/ ($mac)$//")
            connected=$(bluetoothctl info "$mac" 2>/dev/null | grep 'Connected: yes' || echo "")
            if [[ -n "$connected" ]]; then
                bluetoothctl disconnect "$mac" && notify-send "Bluetooth" "Disconnected $name"
            else
                bluetoothctl connect "$mac" && notify-send "Bluetooth" "Connected to $name" || notify-send "Bluetooth" "Failed to connect $name" -u critical
            fi
            exec "$0"
            ;;
    esac
done