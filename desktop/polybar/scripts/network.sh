#!/bin/bash
# ============================================================================
# Polybar Network Module - Shows up/down speed + connection info
# ============================================================================

# Colors
DOWN_COLOR="#89b4fa"
UP_COLOR="#f38ba8"
SSID_COLOR="#a6e3a1"

# Get interface
INTERFACE="${NET_INTERFACE:-$(ip route | grep '^default' | awk '{print $5}' | head -1)}"
[[ -z "$INTERFACE" ]] && INTERFACE="lo"

RX_FILE="/sys/class/net/$INTERFACE/statistics/rx_bytes"
TX_FILE="/sys/class/net/$INTERFACE/statistics/tx_bytes"

if [[ ! -f "$RX_FILE" ]] || [[ ! -f "$TX_FILE" ]]; then
    echo "󰖪 $INTERFACE down"
    exit 0
fi

rx_bytes=$(cat "$RX_FILE" 2>/dev/null || echo 0)
tx_bytes=$(cat "$TX_FILE" 2>/dev/null || echo 0)

PREV_FILE="/tmp/polybar_net_prev"
prev_rx=0
prev_tx=0
if [[ -f "$PREV_FILE" ]]; then
    read -r prev_rx prev_tx < "$PREV_FILE"
fi

diff_rx=$((rx_bytes - prev_rx))
diff_tx=$((tx_bytes - prev_tx))

# Convert to MB/s
rx_mb=$(echo "scale=2; $diff_rx / 1024 / 1024" | bc 2>/dev/null || echo 0)
tx_mb=$(echo "scale=2; $diff_tx / 1024 / 1024" | bc 2>/dev/null || echo 0)

echo "$rx_bytes $tx_bytes" > "$PREV_FILE"

# Format speeds (suppress bc stderr)
rx_ge_1=$(echo "$rx_mb >= 1" | bc -l 2>/dev/null || echo 0)
if [[ "$rx_ge_1" == "1" ]]; then
    rx_fmt="%{F${DOWN_COLOR}}${rx_mb} MB/s%{F-}"
else
    rx_kb=$(echo "scale=1; $rx_mb * 1024" | bc 2>/dev/null || echo 0)
    rx_fmt="%{F${DOWN_COLOR}}${rx_kb} KB/s%{F-}"
fi

tx_ge_1=$(echo "$tx_mb >= 1" | bc -l 2>/dev/null || echo 0)
if [[ "$tx_ge_1" == "1" ]]; then
    tx_fmt="%{F${UP_COLOR}}${tx_mb} MB/s%{F-}"
else
    tx_kb=$(echo "scale=1; $tx_mb * 1024" | bc 2>/dev/null || echo 0)
    tx_fmt="%{F${UP_COLOR}}${tx_kb} KB/s%{F-}"
fi

# Get SSID for wireless
ssid=""
if [[ -d "/sys/class/net/$INTERFACE/wireless" ]] || iwconfig "$INTERFACE" &>/dev/null; then
    ssid=$(iwgetid -r 2>/dev/null)
    if [[ -n "$ssid" ]]; then
        ssid=" %{F${SSID_COLOR}}($ssid)%{F-}"
    fi
fi

# Interface icon
if [[ "$INTERFACE" == "lo" ]]; then
    icon="󰖪"
elif [[ -n "$ssid" ]]; then
    icon="󰖩"
else
    icon="󰈀"
fi

echo "$icon $rx_fmt ↓  $tx_fmt ↑$ssid"