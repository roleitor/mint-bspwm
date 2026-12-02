#!/bin/bash
# ============================================================================
# Polybar GPU Module - Shows GPU temp, usage, VRAM
# Supports: NVIDIA (nvidia-smi), AMD (rocm-smi/amdgpu), Intel
# ============================================================================

# Colors
TEMP_COLOR="#fab387"
USAGE_COLOR="#cba6f7"
VRAM_COLOR="#94e2d5"

# Try NVIDIA first
if command -v nvidia-smi &>/dev/null; then
    # Get GPU info
    gpu_info=$(nvidia-smi --query-gpu=temperature.gpu,utilization.gpu,memory.used,memory.total --format=csv,noheader,nounits 2>/dev/null | head -1)

    if [[ -n "$gpu_info" ]]; then
        IFS=',' read -r temp usage vram_used vram_total <<< "$gpu_info"
        temp=$(echo "$temp" | xargs)
        usage=$(echo "$usage" | xargs)
        vram_used=$(echo "$vram_used" | xargs)
        vram_total=$(echo "$vram_total" | xargs)

        # VRAM percentage
        vram_pct=0
        if [[ $vram_total -gt 0 ]]; then
            vram_pct=$(echo "scale=1; $vram_used * 100 / $vram_total" | bc)
        fi

        # Color based on temp
        if [[ $temp -ge 80 ]]; then
            temp_color="#f38ba8"
        elif [[ $temp -ge 70 ]]; then
            temp_color="#f9e2af"
        else
            temp_color="$TEMP_COLOR"
        fi

        echo "󰢮 %\{F${temp_color}\}${temp}°C%\{F-\}  󰻠 %\{F${USAGE_COLOR}\}${usage}%%\{F-\}  󰍛 %\{F${VRAM_COLOR}\}${vram_pct}%%\{F-\}"
        exit 0
    fi
fi

# Try AMD (rocm-smi)
if command -v rocm-smi &>/dev/null; then
    temp=$(rocm-smi --showtemp 2>/dev/null | grep -oP '\d+(?=\.?\d*\s*[CJ])' | head -1)
    usage=$(rocm-smi --showuse 2>/dev/null | grep -oP '\d+(?=%)' | head -1)
    vram_info=$(rocm-smi --showmemuse 2>/dev/null | head -2 | tail -1)
    vram_used=$(echo "$vram_info" | awk '{print $3}' | sed 's/M//')
    vram_total=$(echo "$vram_info" | awk '{print $5}' | sed 's/M//')

    if [[ -n "$temp" && -n "$usage" ]]; then
        vram_pct=0
        if [[ -n "$vram_total" && $vram_total -gt 0 ]]; then
            vram_pct=$(echo "scale=1; $vram_used * 100 / $vram_total" | bc)
        fi

        if [[ $temp -ge 80 ]]; then
            temp_color="#f38ba8"
        elif [[ $temp -ge 70 ]]; then
            temp_color="#f9e2af"
        else
            temp_color="$TEMP_COLOR"
        fi

        echo "󰢮 %\{F${temp_color}\}${temp}°C%\{F-\}  󰻠 %\{F${USAGE_COLOR}\}${usage}%%\{F-\}  󰍛 %\{F${VRAM_COLOR}\}${vram_pct}%%\{F-\}"
        exit 0
    fi
fi

# Try AMD via sysfs (amdgpu)
for card in /sys/class/drm/card*/device; do
    if [[ -f "$card/hwmon/hwmon*/temp1_input" ]]; then
        temp_raw=$(cat "$card/hwmon/hwmon*/temp1_input" 2>/dev/null)
        if [[ -n "$temp_raw" ]]; then
            temp=$((temp_raw / 1000))

            # Try to get usage from gpu_busy_percent
            usage=0
            if [[ -f "$card/gpu_busy_percent" ]]; then
                usage=$(cat "$card/gpu_busy_percent" 2>/dev/null)
            fi

            # VRAM info
            vram_used=0
            vram_total=0
            if [[ -f "$card/mem_info_vram_used" ]]; then
                vram_used=$(cat "$card/mem_info_vram_used" 2>/dev/null)
                vram_used=$((vram_used / 1024 / 1024))  # MB
            fi
            if [[ -f "$card/mem_info_vram_total" ]]; then
                vram_total=$(cat "$card/mem_info_vram_total" 2>/dev/null)
                vram_total=$((vram_total / 1024 / 1024))  # MB
            fi

            vram_pct=0
            if [[ $vram_total -gt 0 ]]; then
                vram_pct=$(echo "scale=1; $vram_used * 100 / $vram_total" | bc)
            fi

            if [[ $temp -ge 80 ]]; then
                temp_color="#f38ba8"
            elif [[ $temp -ge 70 ]]; then
                temp_color="#f9e2af"
            else
                temp_color="$TEMP_COLOR"
            fi

            echo "󰢮 %\{F${temp_color}\}${temp}°C%\{F-\}  󰻠 %\{F${USAGE_COLOR}\}${usage}%%\{F-\}  󰍛 %\{F${VRAM_COLOR}\}${vram_pct}%%\{F-\}"
            exit 0
        fi
    fi
done

# Try Intel (i915)
for card in /sys/class/drm/card*/device; do
    if [[ -f "$card/hwmon/hwmon*/temp1_input" ]] && grep -q "i915" "$card/uevent" 2>/dev/null; then
        temp_raw=$(cat "$card/hwmon/hwmon*/temp1_input" 2>/dev/null)
        if [[ -n "$temp_raw" ]]; then
            temp=$((temp_raw / 1000))
            # Intel GPU usage not easily available without intel_gpu_top
            usage=0
            vram_pct=0

            if [[ $temp -ge 80 ]]; then
                temp_color="#f38ba8"
            elif [[ $temp -ge 70 ]]; then
                temp_color="#f9e2af"
            else
                temp_color="$TEMP_COLOR"
            fi

            echo "󰢮 %\{F${temp_color}\}${temp}°C%\{F-\}  󰻠 %\{F${USAGE_COLOR}\}${usage}%%\{F-\}  󰍛 %\{F${VRAM_COLOR}\}${vram_pct}%%\{F-\}"
            exit 0
        fi
    fi
done

# Fallback
echo "󰢮 GPU N/A"