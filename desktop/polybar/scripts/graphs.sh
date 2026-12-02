#!/bin/bash
# ============================================================================
# Polybar Graphs Script - Unicode block graphs for CPU, RAM, GPU, Disk, Network
# Usage: graphs.sh [cpu|mem|gpu|disk|net]
# ============================================================================

# Unicode block characters (8 levels)
BLOCKS=("▁" "▂" "▃" "▄" "▅" "▆" "▇" "█")
BLOCK_COUNT=${#BLOCKS[@]}

# Colors (Catppuccin Mocha)
CPU_COLORS=("#cba6f7" "#89b4fa" "#94e2d5" "#f5c2e7")
RAM_COLOR="#a6e3a1"
GPU_COLOR="#fab387"
DISK_COLOR="#f9e2af"
NET_DOWN_COLOR="#89b4fa"
NET_UP_COLOR="#f38ba8"

# History files
HIST_DIR="/tmp/polybar_graphs"
mkdir -p "$HIST_DIR"
CPU_HIST="$HIST_DIR/cpu_hist"
MEM_HIST="$HIST_DIR/mem_hist"
GPU_HIST="$HIST_DIR/gpu_hist"
DISK_HIST="$HIST_DIR/disk_hist"
NET_HIST="$HIST_DIR/net_hist"

# Max history points (graph width)
MAX_POINTS=20

# Helper: add value to history
add_to_hist() {
    local file=$1
    local value=$2
    echo "$value" >> "$file"
    tail -n "$MAX_POINTS" "$file" > "${file}.tmp" && mv "${file}.tmp" "$file"
}

# Helper: render graph from history
render_graph() {
    local file=$1
    local color=$2
    local width=$3

    if [[ ! -f "$file" ]] || [[ ! -s "$file" ]]; then
        printf "%${width}s" ""
        return
    fi

    local values=()
    while IFS= read -r line; do
        values+=("$line")
    done < "$file"

    local count=${#values[@]}
    if [[ $count -eq 0 ]]; then
        printf "%${width}s" ""
        return
    fi

    # Find max for scaling (use bc for float, suppress stderr)
    local max=1
    for v in "${values[@]}"; do
        if (( $(echo "$v > $max" | bc -l 2>/dev/null) )); then
            max=$v
        fi
    done

    # Render
    local output=""
    for v in "${values[@]}"; do
        local idx=0
        if (( $(echo "$max > 0" | bc -l 2>/dev/null) )); then
            idx=$(echo "($v * ($BLOCK_COUNT - 1)) / $max" | bc -l 2>/dev/null | cut -d. -f1)
            # Clamp idx
            if (( $(echo "$idx < 0" | bc -l 2>/dev/null) )); then idx=0; fi
            if (( $(echo "$idx >= $BLOCK_COUNT" | bc -l 2>/dev/null) )); then idx=$((BLOCK_COUNT - 1)); fi
        fi
        output+="%{F${color}}${BLOCKS[$idx]}%{F-}"
    done

    # Pad if needed
    local rendered_len=$count
    if [[ $rendered_len -lt $width ]]; then
        printf "%s%*s" "$output" $((width - rendered_len)) ""
    else
        echo "$output"
    fi
}

# --- CPU Graph ---
cpu_graph() {
    # Get per-core usage from /proc/stat
    local cpu_line=$(grep '^cpu ' /proc/stat)
    local cores=($(grep '^cpu[0-9]' /proc/stat))

    # Total CPU usage
    local total_idle=0 total_active=0
    read -r _ user nice system idle iowait irq softirq steal guest guest_nice <<< "$cpu_line"
    total_idle=$idle
    total_active=$((user + nice + system + irq + softirq + steal))
    local total=$((total_active + total_idle))

    # Use static file for previous values
    local prev_file="$HIST_DIR/cpu_prev"
    local prev_total=0 prev_active=0
    if [[ -f "$prev_file" ]]; then
        read -r prev_total prev_active < "$prev_file"
    fi

    local diff_total=$((total - prev_total))
    local diff_active=$((total_active - prev_active))
    local usage=0
    if [[ $diff_total -gt 0 ]]; then
        usage=$(echo "scale=2; $diff_active * 100 / $diff_total" | bc)
    fi
    echo "$total $total_active" > "$prev_file"

    add_to_hist "$CPU_HIST" "$usage"
    render_graph "$CPU_HIST" "${CPU_COLORS[0]}" 20
}

# --- Memory Graph ---
mem_graph() {
    local mem_info=$(grep -E 'MemTotal|MemAvailable' /proc/meminfo)
    local total=$(echo "$mem_info" | grep MemTotal | awk '{print $2}')
    local avail=$(echo "$mem_info" | grep MemAvailable | awk '{print $2}')
    local used=$((total - avail))
    local usage=$(echo "scale=2; $used * 100 / $total" | bc)

    add_to_hist "$MEM_HIST" "$usage"
    render_graph "$MEM_HIST" "$RAM_COLOR" 20
}

# --- GPU Graph ---
gpu_graph() {
    local usage=0

    if command -v nvidia-smi &>/dev/null; then
        usage=$(nvidia-smi --query-gpu=utilization.gpu --format=csv,noheader,nounits 2>/dev/null | head -1)
        [[ -z "$usage" ]] && usage=0
    elif command -v rocm-smi &>/dev/null; then
        usage=$(rocm-smi --showuse 2>/dev/null | grep -oP '\d+(?=%)' | head -1)
        [[ -z "$usage" ]] && usage=0
    elif [[ -d /sys/class/drm/card0/device ]]; then
        # AMD/Intel via sysfs
        local busy_file="/sys/class/drm/card0/device/gpu_busy_percent"
        [[ -f "$busy_file" ]] && usage=$(cat "$busy_file" 2>/dev/null)
    fi

    add_to_hist "$GPU_HIST" "$usage"
    render_graph "$GPU_HIST" "$GPU_COLOR" 15
}

# --- Disk I/O Graph ---
disk_graph() {
    local disk="sda"  # Change if needed
    local stat_file="/proc/diskstats"

    if [[ ! -f "$stat_file" ]]; then
        echo "N/A"
        return
    fi

    local line=$(grep -E " ${disk} " "$stat_file" | head -1)
    if [[ -z "$line" ]]; then
        # Try first disk
        line=$(awk '$3 ~ /^sd[a-z]$/ || $3 ~ /^nvme[0-9]n[0-9]/ {print; exit}' "$stat_file")
    fi

    if [[ -z "$line" ]]; then
        echo "N/A"
        return
    fi

    local read_sectors=$(echo "$line" | awk '{print $6}')
    local write_sectors=$(echo "$line" | awk '{print $10}')

    local prev_file="$HIST_DIR/disk_prev"
    local prev_read=0 prev_write=0
    if [[ -f "$prev_file" ]]; then
        read -r prev_read prev_write < "$prev_file"
    fi

    local diff_read=$((read_sectors - prev_read))
    local diff_write=$((write_sectors - prev_write))
    # Convert to MB/s (sectors * 512 bytes / 1024 / 1024 = MB)
    local read_mb=$(echo "scale=2; $diff_read * 512 / 1024 / 1024" | bc)
    local write_mb=$(echo "scale=2; $diff_write * 512 / 1024 / 1024" | bc)

    echo "$read_sectors $write_sectors" > "$prev_file"

    # Use combined I/O for graph
    local total_io=$(echo "scale=2; $read_mb + $write_mb" | bc)
    add_to_hist "$DISK_HIST" "$total_io"
    render_graph "$DISK_HIST" "$DISK_COLOR" 15
}

# --- Network Graph ---
net_graph() {
    local interface="${NET_INTERFACE:-$(ip route | grep '^default' | awk '{print $5}' | head -1)}"
    [[ -z "$interface" ]] && interface="lo"

    local rx_file="/sys/class/net/$interface/statistics/rx_bytes"
    local tx_file="/sys/class/net/$interface/statistics/tx_bytes"

    if [[ ! -f "$rx_file" ]] || [[ ! -f "$tx_file" ]]; then
        echo "N/A"
        return
    fi

    local rx_bytes=$(cat "$rx_file" 2>/dev/null || echo 0)
    local tx_bytes=$(cat "$tx_file" 2>/dev/null || echo 0)

    local prev_file="$HIST_DIR/net_prev"
    local prev_rx=0 prev_tx=0
    if [[ -f "$prev_file" ]]; then
        read -r prev_rx prev_tx < "$prev_file"
    fi

    local diff_rx=$((rx_bytes - prev_rx))
    local diff_tx=$((tx_bytes - prev_tx))
    # Convert to MB/s
    local rx_mb=$(echo "scale=2; $diff_rx / 1024 / 1024" | bc)
    local tx_mb=$(echo "scale=2; $diff_tx / 1024 / 1024" | bc)

    echo "$rx_bytes $tx_bytes" > "$prev_file"

    # Combined for graph
    local total_net=$(echo "scale=2; $rx_mb + $tx_mb" | bc)
    add_to_hist "$NET_HIST" "$total_net"
    render_graph "$NET_HIST" "$NET_DOWN_COLOR" 15
}

# --- Main ---
case "${1:-cpu}" in
    cpu) cpu_graph ;;
    mem) mem_graph ;;
    gpu) gpu_graph ;;
    disk) disk_graph ;;
    net) net_graph ;;
    *) cpu_graph ;;
esac