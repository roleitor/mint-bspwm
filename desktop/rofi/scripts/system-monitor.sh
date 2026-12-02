#!/bin/bash
# ============================================================================
# Rofi System Monitor - Detailed view for CPU, RAM, GPU, Disk, Network
# Click on any graph in polybar to open this
# ============================================================================

# Colors (Catppuccin Mocha)
BG="#1e1e2e"
FG="#cdd6f4"
ACCENT="#cba6f7"
SUCCESS="#a6e3a1"
WARNING="#f9e2af"
ERROR="#f38ba8"
INFO="#89b4fa"
MUTED="#6c7086"

# Generate CPU info
cpu_info() {
    echo "## CPU"
    echo ""
    lscpu | grep -E 'Model name|CPU\(s\)|Thread|Core|Socket|MHz|Cache' | \
        sed 's/^/  /' | sed 's/:/: /'
    echo ""
    echo "### Per-Core Usage"
    mpstat -P ALL 1 1 | tail -n +4 | head -n -1 | \
        awk '{printf "  CPU%-2s: %5.1f%%\n", $2, 100-$NF}'
    echo ""
}

# Generate Memory info
mem_info() {
    echo "## Memory"
    echo ""
    free -h | awk 'NR==1{printf "  %-10s %8s %8s %8s %8s\n", $1,$2,$3,$4,$6} NR==2{printf "  %-10s %8s %8s %8s %8s\n", $1,$2,$3,$4,$6}' 
    echo ""
    echo "### Details"
    grep -E 'MemTotal|MemFree|MemAvailable|Buffers|Cached|SwapTotal|SwapFree' /proc/meminfo | \
        awk '{printf "  %-20s %10s %s\n", $1, $2, $3}'
    echo ""
}

# Generate GPU info
gpu_info() {
    echo "## GPU"
    echo ""
    if command -v nvidia-smi &>/dev/null; then
        nvidia-smi --query-gpu=name,temperature.gpu,utilization.gpu,memory.used,memory.total,power.draw,power.limit --format=csv,noheader 2>/dev/null | \
        while IFS=',' read -r name temp usage vram_used vram_total power power_limit; do
            name=$(echo "$name" | xargs)
            temp=$(echo "$temp" | xargs)
            usage=$(echo "$usage" | xargs)
            vram_used=$(echo "$vram_used" | xargs)
            vram_total=$(echo "$vram_total" | xargs)
            power=$(echo "$power" | xargs)
            power_limit=$(echo "$power_limit" | xargs)
            vram_pct=$(echo "scale=1; $vram_used * 100 / $vram_total" | bc 2>/dev/null || echo 0)
            echo "  Name: $name"
            echo "  Temp: ${temp}°C | Usage: ${usage}% | VRAM: ${vram_pct}% (${vram_used}/${vram_total} MiB)"
            echo "  Power: ${power} / ${power_limit} W"
        done
    elif command -v rocm-smi &>/dev/null; then
        rocm-smi 2>/dev/null | head -20 | sed 's/^/  /'
    else
        for card in /sys/class/drm/card*/device; do
            if [[ -f "$card/hwmon/hwmon*/temp1_input" ]]; then
                temp_raw=$(cat "$card/hwmon/hwmon*/temp1_input" 2>/dev/null)
                if [[ -n "$temp_raw" ]]; then
                    temp=$((temp_raw / 1000))
                    name=$(cat "$card/uevent" 2>/dev/null | grep DRIVER | cut -d= -f2)
                    echo "  Driver: $name | Temp: ${temp}°C"
                fi
            fi
        done
    fi
    echo ""
}

# Generate Disk info
disk_info() {
    echo "## Disk"
    echo ""
    df -h | grep -E '^/dev/' | \
        awk '{printf "  %-20s %8s %8s %8s %5s  %s\n", $1, $2, $3, $4, $5, $6}'
    echo ""
    echo "### I/O Stats (from /proc/diskstats)"
    awk '$3 ~ /^(sd[a-z]|nvme[0-9]n[0-9]|vd[a-z])$/ {
        printf "  %-10s  reads: %12d  writes: %12d  rd_ms: %8d  wr_ms: %8d\n",
        $3, $4, $8, $7, $11
    }' /proc/diskstats
    echo ""
}

# Generate Network info
net_info() {
    echo "## Network"
    echo ""
    ip -br addr | grep -v lo | \
        awk '{printf "  %-10s %s\n", $1, $3}'
    echo ""
    echo "### Traffic (since boot)"
    awk 'NR>2 {printf "  %-10s  RX: %10s  TX: %10s\n", $1, $2, $10}' /proc/net/dev | numfmt --field=3,4 --to=iec --suffix=B
    echo ""
    echo "### Connections"
    ss -tunap | grep ESTAB | head -10 | \
        awk '{printf "  %-20s -> %-20s (%s)\n", $5, $6, $1}'
    echo ""
}

# Generate Temperature info
temp_info() {
    echo "## Temperatures"
    echo ""
    sensors 2>/dev/null | grep -E 'Core|temp|Package|GPU|edge|junction' | \
        sed 's/^/  /' | head -20
    echo ""
}

# Build full output
{
    echo "##### System Monitor"
    echo ""
    cpu_info
    mem_info
    gpu_info
    disk_info
    net_info
    temp_info
} | rofi -dmenu -i -p "System Monitor" \
    -theme-str "
        window { width: 80%; height: 80%; }
        listview { lines: 30; }
        element { padding: 8px; }
        textbox { font: \"JetBrainsMono Nerd Font 11\"; }
    " \
    -markup-rows