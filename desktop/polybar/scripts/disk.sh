#!/bin/bash
# ============================================================================
# Polybar Disk I/O Module - Shows read/write speed + usage
# ============================================================================

# Colors
READ_COLOR="#89b4fa"
WRITE_COLOR="#f38ba8"
USAGE_COLOR="#f9e2af"

# Find main disk (root partition)
get_main_disk() {
    local root_dev=$(df / | tail -1 | awk '{print $1}')
    # Remove partition number (e.g., /dev/nvme0n1p2 -> nvme0n1)
    echo "$root_dev" | sed -E 's|.*/([^/]+)p?[0-9]*$|\1|'
}

DISK=$(get_main_disk)
STAT_FILE="/proc/diskstats"

if [[ ! -f "$STAT_FILE" ]]; then
    echo "󰋊 N/A"
    exit 0
fi

# Find disk line (handle nvme, sd, vd)
DISK_LINE=$(grep -E " ${DISK} " "$STAT_FILE" | head -1)
if [[ -z "$DISK_LINE" ]]; then
    # Try without partition suffix
    DISK_LINE=$(grep -E " ${DISK}p?[0-9]* " "$STAT_FILE" | head -1)
fi
if [[ -z "$DISK_LINE" ]]; then
    # Fallback: first non-loop disk
    DISK_LINE=$(awk '$3 ~ /^(sd[a-z]|nvme[0-9]n[0-9]|vd[a-z])$/ {print; exit}' "$STAT_FILE")
fi

if [[ -z "$DISK_LINE" ]]; then
    echo "󰋊 N/A"
    exit 0
fi

# Fields: major minor name reads rd_merged rd_sectors rd_ms writes wr_merged wr_sectors wr_ms ...
read_sectors=$(echo "$DISK_LINE" | awk '{print $6}')
write_sectors=$(echo "$DISK_LINE" | awk '{print $10}')

PREV_FILE="/tmp/polybar_disk_prev"
prev_read=0
prev_write=0
if [[ -f "$PREV_FILE" ]]; then
    read -r prev_read prev_write < "$PREV_FILE"
fi

diff_read=$((read_sectors - prev_read))
diff_write=$((write_sectors - prev_write))

# Convert to MB/s (sectors * 512 bytes / 1024 / 1024)
read_mb=$(echo "scale=2; $diff_read * 512 / 1024 / 1024" | bc 2>/dev/null || echo 0)
write_mb=$(echo "scale=2; $diff_write * 512 / 1024 / 1024" | bc 2>/dev/null || echo 0)

echo "$read_sectors $write_sectors" > "$PREV_FILE"

# Disk usage
usage=$(df / | tail -1 | awk '{print $5}' | sed 's/%//')

# Format output (suppress bc stderr)
read_mb_check=$(echo "$read_mb > 10" | bc -l 2>/dev/null || echo 0)
if [[ "$read_mb_check" == "1" ]]; then
    read_fmt="%{F${READ_COLOR}}${read_mb} MB/s%{F-}"
else
    read_fmt="%{F${READ_COLOR}}${read_mb} MB/s%{F-}"
fi

write_mb_check=$(echo "$write_mb > 10" | bc -l 2>/dev/null || echo 0)
if [[ "$write_mb_check" == "1" ]]; then
    write_fmt="%{F${WRITE_COLOR}}${write_mb} MB/s%{F-}"
else
    write_fmt="%{F${WRITE_COLOR}}${write_mb} MB/s%{F-}"
fi

echo "󰇚 $read_fmt  󰇜 $write_fmt  󰋊 %{F${USAGE_COLOR}}${usage}%%{F-}"