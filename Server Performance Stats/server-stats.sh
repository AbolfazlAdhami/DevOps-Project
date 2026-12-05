#!/bin/bash
# =============================================================================
# server-stats.sh - Server Performance Analysis Tool (with Export)
# Usage:
#   ./server-stats.sh              # Output to screen only
#   ./server-stats.sh -l           # Save to timestamped log file
#   ./server-stats.sh -o file.txt  # Save to specific file
#   ./server-stats.sh -b           # Both screen AND log file
#   ./server-stats.sh -h           # Help
# =============================================================================

# --------------------- Argument Parsing --------------------------------------
OUTPUT_MODE="screen"   # screen | file | both
OUTPUT_FILE=""
LOG_DIR="./server-logs"

usage() {
    cat <<EOF
Usage: $(basename "$0") [OPTIONS]

Options:
  -o FILE    Save output to specified FILE
  -l         Save to auto-named log file (server-logs/stats_YYYYMMDD_HHMMSS.log)
  -b         Output to BOTH screen and log file
  -d DIR     Set log directory (default: ./server-logs)
  -h         Show this help message

Examples:
  $(basename "$0")                   # Print to screen
  $(basename "$0") -l                # Save to timestamped log
  $(basename "$0") -o report.txt     # Save to report.txt
  $(basename "$0") -b -o report.txt  # Show on screen AND save
EOF
    exit 0
}

while getopts ":o:ld:bh" opt; do
    case $opt in
        o) OUTPUT_MODE="file"; OUTPUT_FILE="$OPTARG" ;;
        l) OUTPUT_MODE="file"
           mkdir -p "$LOG_DIR"
           OUTPUT_FILE="${LOG_DIR}/stats_$(date '+%Y%m%d_%H%M%S').log" ;;
        b) OUTPUT_MODE="both" ;;
        d) LOG_DIR="$OPTARG" ;;
        h) usage ;;
        \?) echo "Invalid option: -$OPTARG" >&2; usage ;;
    esac
done

# If -b used with -o, honor it; otherwise default log file for -b
if [ "$OUTPUT_MODE" = "both" ] && [ -z "$OUTPUT_FILE" ]; then
    mkdir -p "$LOG_DIR"
    OUTPUT_FILE="${LOG_DIR}/stats_$(date '+%Y%m%d_%H%M%S').log"
fi

# --------------------- Color & Formatting ------------------------------------
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
CYAN='\033[0;36m'
BOLD='\033[1m'
NC='\033[0m'

# --------------------- Output Function ---------------------------------------
# This function handles writing to screen and/or file, stripping ANSI codes
# from the file output so logs remain clean and readable.
out() {
    local text="$1"
    local no_color
    # Strip ANSI escape codes for log file
    no_color=$(echo -e "$text" | sed 's/\x1b\[[0-9;]*m//g')

    case "$OUTPUT_MODE" in
        screen)
            echo -e "$text"
            ;;
        file)
            echo "$no_color" >> "$OUTPUT_FILE"
            ;;
        both)
            echo -e "$text"
            echo "$no_color" >> "$OUTPUT_FILE"
            ;;
    esac
}

# --------------------- Helper Functions --------------------------------------
print_header() {
    out ""
    out "${BLUE}=============================================================${NC}"
    out "${BOLD}${CYAN}  $1${NC}"
    out "${BLUE}=============================================================${NC}"
}

print_subheader() {
    out "${BOLD}${YELLOW}▶ $1${NC}"
}

# Announce where output is going
if [ "$OUTPUT_MODE" = "file" ]; then
    echo "Saving report to: $OUTPUT_FILE"
elif [ "$OUTPUT_MODE" = "both" ]; then
    echo "Outputting to screen AND saving to: $OUTPUT_FILE"
fi

# =============================================================================
# 1. SYSTEM INFORMATION
# =============================================================================
print_header "SYSTEM INFORMATION"

if [ -f /etc/os-release ]; then
    . /etc/os-release
    out "${GREEN}OS:${NC}           $PRETTY_NAME"
elif command -v lsb_release &> /dev/null; then
    out "${GREEN}OS:${NC}           $(lsb_release -ds | tr -d '"')"
else
    out "${GREEN}OS:${NC}           $(uname -o)"
fi

out "${GREEN}Kernel:${NC}       $(uname -r) ($(uname -m))"
out "${GREEN}Hostname:${NC}     $(hostname)"

if command -v uptime &> /dev/null; then
    UPTIME_STR=$(uptime -p 2>/dev/null || uptime | sed 's/.*up /up /;s/,.*load.*//')
    out "${GREEN}Uptime:${NC}       $UPTIME_STR"
fi

out "${GREEN}Date:${NC}         $(date '+%A, %B %d, %Y %H:%M:%S %Z')"

if [ -f /proc/loadavg ]; then
    read -r LA1 LA2 LA3 _ < /proc/loadavg
    NCPU=$(nproc 2>/dev/null || grep -c ^processor /proc/cpuinfo)
    out "${GREEN}Load Average:${NC} $LA1, $LA2, $LA3  (over 1/5/15 min, across $NCPU CPU(s))"
fi

USERS_COUNT=$(who 2>/dev/null | wc -l)
out "${GREEN}Logged Users:${NC} $USERS_COUNT"
if [ "$USERS_COUNT" -gt 0 ]; then
    who | awk '{printf "               - %-15s (tty: %-8s, since: %s %s)\n", $1, $2, $3, $4}' | while read -r line; do out "$line"; done
fi

print_subheader "Recent Failed Login Attempts"
FOUND_LOG=0
for LOG in /var/log/auth.log /var/log/secure; do
    if [ -r "$LOG" ]; then
        FOUND_LOG=1
        FAILED=$(grep -ci "failed\|failure\|invalid" "$LOG" 2>/dev/null || echo 0)
        out "${GREEN}Total in $LOG:${NC} $FAILED"
        out "  Last 5 entries:"
        grep -i "failed\|failure\|invalid" "$LOG" 2>/dev/null | tail -n 5 | \
            sed 's/^/    /' | while read -r line; do out "$line"; done
        break
    fi
done
if [ "$FOUND_LOG" -eq 0 ]; then
    out "  ${YELLOW}(No readable auth log found - try running with sudo)${NC}"
fi

# =============================================================================
# 2. CPU USAGE
# =============================================================================
print_header "CPU USAGE"

read_cpu_stats() {
    awk '/^cpu / {print $2+$3+$4+$5+$6+$7+$8, $5+$6}' /proc/stat
}

STAT1=$(read_cpu_stats)
sleep 1
STAT2=$(read_cpu_stats)

TOTAL1=$(echo "$STAT1" | awk '{print $1}')
IDLE1=$(echo "$STAT1" | awk '{print $2}')
TOTAL2=$(echo "$STAT2" | awk '{print $1}')
IDLE2=$(echo "$STAT2" | awk '{print $2}')

TOTAL_DIFF=$((TOTAL2 - TOTAL1))
IDLE_DIFF=$((IDLE2 - IDLE1))

if [ "$TOTAL_DIFF" -gt 0 ]; then
    CPU_USED_PCT=$(awk "BEGIN {printf \"%.1f\", (1 - $IDLE_DIFF/$TOTAL_DIFF) * 100}")
    CPU_IDLE_PCT=$(awk "BEGIN {printf \"%.1f\", ($IDLE_DIFF/$TOTAL_DIFF) * 100}")
else
    CPU_USED_PCT="0.0"; CPU_IDLE_PCT="100.0"
fi

out "${GREEN}CPU Used:${NC}      ${CPU_USED_PCT}%"
out "${GREEN}CPU Idle:${NC}      ${CPU_IDLE_PCT}%"
out "${GREEN}CPU Cores:${NC}     $(nproc 2>/dev/null || grep -c ^processor /proc/cpuinfo)"

# =============================================================================
# 3. MEMORY USAGE
# =============================================================================
print_header "MEMORY USAGE"

read MEM_TOTAL MEM_USED MEM_FREE MEM_SHARED MEM_BUFF MEM_AVAIL <<< $(
    free -m | awk '/^Mem:/ {print $2, $3, $4, $5, $6, $7}'
)

if [ -n "$MEM_TOTAL" ] && [ "$MEM_TOTAL" -gt 0 ]; then
    MEM_USED_PCT=$(awk "BEGIN {printf \"%.1f\", ($MEM_USED/$MEM_TOTAL) * 100}")
    MEM_FREE_PCT=$(awk "BEGIN {printf \"%.1f\", ($MEM_FREE/$MEM_TOTAL) * 100}")
    MEM_AVAIL_PCT=$(awk "BEGIN {printf \"%.1f\", ($MEM_AVAIL/$MEM_TOTAL) * 100}")
else
    MEM_USED_PCT="0.0"; MEM_FREE_PCT="0.0"; MEM_AVAIL_PCT="0.0"
fi

out "${GREEN}Total:${NC}         ${MEM_TOTAL} MB"
out "${GREEN}Used:${NC}          ${MEM_USED} MB  (${MEM_USED_PCT}%)"
out "${GREEN}Free:${NC}          ${MEM_FREE} MB  (${MEM_FREE_PCT}%)"
out "${GREEN}Available:${NC}     ${MEM_AVAIL} MB  (${MEM_AVAIL_PCT}%)"
out "${GREEN}Buffers/Cache:${NC} ${MEM_BUFF} MB"

read SWAP_TOTAL SWAP_USED SWAP_FREE <<< $(
    free -m | awk '/^Swap:/ {print $2, $3, $4}'
)
if [ "$SWAP_TOTAL" -gt 0 ]; then
    SWAP_USED_PCT=$(awk "BEGIN {printf \"%.1f\", ($SWAP_USED/$SWAP_TOTAL) * 100}")
    out ""
    out "${BOLD}Swap:${NC}"
    out "${GREEN}  Total:${NC}     ${SWAP_TOTAL} MB"
    out "${GREEN}  Used:${NC}      ${SWAP_USED} MB  (${SWAP_USED_PCT}%)"
    out "${GREEN}  Free:${NC}      ${SWAP_FREE} MB"
fi

# =============================================================================
# 4. DISK USAGE
# =============================================================================
print_header "DISK USAGE"

out "${BOLD}$(printf '%-20s %8s %8s %8s %5s  %s' 'Filesystem' 'Size' 'Used' 'Avail' 'Use%' 'Mount')${NC}"
out "--------------------------------------------------------------------------------"
df -h --output=source,size,used,avail,pcent,target -x tmpfs -x devtmpfs -x squashfs 2>/dev/null \
    | tail -n +2 \
    | while read -r FS SIZE USED AVAIL USE MOUNT; do
        USE_NUM=${USE%\%}
        if [ "$USE_NUM" -ge 90 ]; then
            COLOR="$RED"
        elif [ "$USE_NUM" -ge 75 ]; then
            COLOR="$YELLOW"
        else
            COLOR="$GREEN"
        fi
        out "$(printf '%-20s %8s %8s %8s %b%5s%b  %s\n' \
            "$FS" "$SIZE" "$USED" "$AVAIL" "$COLOR" "$USE" "$NC" "$MOUNT")"
    done

out ""
print_subheader "Disk Summary"
TOTAL_SIZE=$(df -B1 --total -x tmpfs -x devtmpfs -x squashfs 2>/dev/null | awk '/^total/ {print $2}')
TOTAL_USED=$(df -B1 --total -x tmpfs -x devtmpfs -x squashfs 2>/dev/null | awk '/^total/ {print $3}')
TOTAL_AVAIL=$(df -B1 --total -x tmpfs -x devtmpfs -x squashfs 2>/dev/null | awk '/^total/ {print $4}')

if [ -n "$TOTAL_SIZE" ] && [ "$TOTAL_SIZE" -gt 0 ]; then
    TOTAL_USED_GB=$(awk "BEGIN {printf \"%.2f\", $TOTAL_USED/1024/1024/1024}")
    TOTAL_AVAIL_GB=$(awk "BEGIN {printf \"%.2f\", $TOTAL_AVAIL/1024/1024/1024}")
    TOTAL_SIZE_GB=$(awk "BEGIN {printf \"%.2f\", $TOTAL_SIZE/1024/1024/1024}")
    TOTAL_USED_PCT=$(awk "BEGIN {printf \"%.1f\", ($TOTAL_USED/$TOTAL_SIZE) * 100}")
    TOTAL_AVAIL_PCT=$(awk "BEGIN {printf \"%.1f\", ($TOTAL_AVAIL/$TOTAL_SIZE) * 100}")
    out "${GREEN}Total Disk:${NC}    ${TOTAL_SIZE_GB} GB"
    out "${GREEN}Used:${NC}          ${TOTAL_USED_GB} GB  (${TOTAL_USED_PCT}%)"
    out "${GREEN}Available:${NC}     ${TOTAL_AVAIL_GB} GB  (${TOTAL_AVAIL_PCT}%)"
fi

# =============================================================================
# 5. TOP 5 PROCESSES BY CPU USAGE
# =============================================================================
print_header "TOP 5 PROCESSES BY CPU USAGE"

out "${BOLD}$(printf '%-8s %-12s %6s %6s  %s' 'PID' 'USER' '%CPU' '%MEM' 'COMMAND')${NC}"
out "--------------------------------------------------------------------------------"
ps -eo pid,user,pcpu,pmem,comm --sort=-pcpu --no-headers 2>/dev/null \
    | head -n 5 \
    | while read -r PID USER CPU MEM CMD; do
        out "$(printf '%-8s %-12s %6s %6s  %s' "$PID" "$USER" "$CPU" "$MEM" "$CMD")"
    done

# =============================================================================
# 6. TOP 5 PROCESSES BY MEMORY USAGE
# =============================================================================
print_header "TOP 5 PROCESSES BY MEMORY USAGE"

out "${BOLD}$(printf '%-8s %-12s %6s %6s  %s' 'PID' 'USER' '%CPU' '%MEM' 'COMMAND')${NC}"
out "--------------------------------------------------------------------------------"
ps -eo pid,user,pcpu,pmem,comm --sort=-pmem --no-headers 2>/dev/null \
    | head -n 5 \
    | while read -r PID USER CPU MEM CMD; do
        out "$(printf '%-8s %-12s %6s %6s  %s' "$PID" "$USER" "$CPU" "$MEM" "$CMD")"
    done

# =============================================================================
# Footer
# =============================================================================
out ""
out "${BLUE}=============================================================${NC}"
out "${CYAN}  Report generated at: $(date '+%Y-%m-%d %H:%M:%S %Z')${NC}"
out "${BLUE}=============================================================${NC}"
out ""

# --------------------- Final Message -----------------------------------------
if [ "$OUTPUT_MODE" = "file" ]; then
    echo ""
    echo -e "${GREEN}✓ Report saved to:${NC} $OUTPUT_FILE"
    echo -e "${GREEN}  File size:${NC}       $(du -h "$OUTPUT_FILE" | cut -f1)"
elif [ "$OUTPUT_MODE" = "both" ]; then
    echo ""
    echo -e "${GREEN}✓ Report also saved to:${NC} $OUTPUT_FILE"
fi