#!/bin/bash
# ------------------------------------------------------------
# CSC322 Operating Systems - Class Project 37
# Interactive System Management Menu
# Name: Hufsah        Reg No: FA24-BCS-038
# ------------------------------------------------------------

ACTIVITY_LOG="$HOME/sysmenu_activity.log"
LOG_FILES=("/var/log/syslog" "/var/log/auth.log" "/var/log/dpkg.log" "/var/log/kern.log")
SELECTED_LOG=""

# ======================= PHASE 1: Helper functions & menu =======================

log_action() {
    echo "$(date '+%Y-%m-%d %H:%M:%S') - $1" >> "$ACTIVITY_LOG"
}

pause() {
    echo
    read -p "Press Enter to return to the menu..." dummy
}

show_menu() {
    clear
    echo "=========================================="
    echo "       SYSTEM MANAGEMENT MENU"
    echo "=========================================="
    echo "  1. System information"
    echo "  2. CPU and memory usage"
    echo "  3. Disk usage"
    echo "  4. List running processes"
    echo "  5. Search a process by name"
    echo "  6. Kill a process"
    echo "  7. View system logs"
    echo "  8. Search a keyword in logs"
    echo "  9. View my activity log"
    echo "  0. Exit"
    echo "=========================================="
}

# ======================= PHASE 2: Live system statistics =======================

system_info() {
    echo "----- System Information -----"
    echo "Hostname    : $(hostname)"
    echo "User        : $(whoami)"
    echo "Date & Time : $(date)"
    echo "Uptime      : $(uptime -p)"
    echo "Kernel      : $(uname -r)"
    echo
    echo "Logged in users:"
    who
    log_action "Viewed system information"
}

cpu_memory() {
    echo "----- CPU -----"
    echo "CPU cores    : $(nproc)"
    echo "Load average : $(cut -d' ' -f1-3 /proc/loadavg)  (1, 5, 15 min)"
    echo
    echo "----- Memory -----"
    free -h
    echo
    echo "----- Top 5 processes by CPU -----"
    ps -eo pid,user,%cpu,%mem,comm --sort=-%cpu | head -n 6
    log_action "Viewed CPU and memory usage"
}

disk_usage() {
    echo "----- Disk Usage -----"
    df -h -x tmpfs -x squashfs -x devtmpfs
    log_action "Viewed disk usage"
}

# ======================= PHASE 3: Process management =======================

list_processes() {
    echo "----- Top 15 processes by memory -----"
    ps -eo pid,user,%cpu,%mem,comm --sort=-%mem | head -n 16
    log_action "Listed running processes"
}

search_process() {
    read -p "Enter process name to search: " pname
    if [ -z "$pname" ]; then
        echo "You did not enter anything."
        return
    fi
    result=$(ps aux | grep -i "$pname" | grep -v grep)
    if [ -z "$result" ]; then
        echo "No process found matching '$pname'."
    else
        echo "$result"
    fi
    log_action "Searched process: $pname"
}

kill_process() {
    read -p "Enter the PID to kill: " pid

    # 1) must be a number
    if [[ ! "$pid" =~ ^[0-9]+$ ]]; then
        echo "Invalid PID. Please enter numbers only."
        return
    fi

    # 2) protect important processes
    if [ "$pid" -le 1 ] || [ "$pid" -eq $$ ]; then
        echo "Not allowed: this process is protected."
        return
    fi

    # 3) must exist
    if ! ps -p "$pid" > /dev/null 2>&1; then
        echo "No process with PID $pid exists."
        return
    fi

    echo "Process details:"
    ps -p "$pid" -o pid,user,comm
    read -p "Are you sure you want to kill PID $pid? (y/n): " answer

    if [ "$answer" = "y" ]; then
        if kill "$pid" 2> /dev/null; then
            sleep 1
            if ps -p "$pid" > /dev/null 2>&1; then
                echo "Still running. Forcing with kill -9..."
                kill -9 "$pid" 2> /dev/null
            fi
            echo "Process $pid has been killed."
            log_action "Killed process PID $pid"
        else
            echo "Permission denied. Run this script with sudo to kill that process."
            log_action "Failed to kill PID $pid (permission denied)"
        fi
    else
        echo "Cancelled. Nothing was killed."
    fi
}

# ======================= PHASE 4: Log viewing =======================

choose_log() {
    echo "Available log files:"
    for i in "${!LOG_FILES[@]}"; do
        echo "  $((i + 1)). ${LOG_FILES[$i]}"
    done
    read -p "Choose a log file number: " num

    if [[ ! "$num" =~ ^[0-9]+$ ]] || [ "$num" -lt 1 ] || [ "$num" -gt "${#LOG_FILES[@]}" ]; then
        echo "Invalid choice."
        return 1
    fi

    SELECTED_LOG="${LOG_FILES[$((num - 1))]}"

    if [ ! -f "$SELECTED_LOG" ]; then
        echo "$SELECTED_LOG does not exist on this system."
        return 1
    fi
    if [ ! -r "$SELECTED_LOG" ]; then
        echo "Cannot read $SELECTED_LOG. Run this script with sudo."
        return 1
    fi
    return 0
}

view_logs() {
    choose_log || return
    read -p "How many lines to show? (default 20): " n
    if [ -z "$n" ]; then
        n=20
    fi
    if [[ ! "$n" =~ ^[0-9]+$ ]]; then
        echo "Invalid number."
        return
    fi
    echo "----- Last $n lines of $SELECTED_LOG -----"
    tail -n "$n" "$SELECTED_LOG"
    log_action "Viewed last $n lines of $SELECTED_LOG"
}

search_logs() {
    choose_log || return
    read -p "Enter keyword to search (e.g. error, failed): " keyword
    if [ -z "$keyword" ]; then
        echo "You did not enter a keyword."
        return
    fi
    count=$(grep -i -c "$keyword" "$SELECTED_LOG")
    echo "'$keyword' found in $count line(s). Showing the last 20:"
    echo "------------------------------------------"
    grep -i "$keyword" "$SELECTED_LOG" | tail -n 20
    log_action "Searched '$keyword' in $SELECTED_LOG"
}

view_activity_log() {
    echo "----- My Activity Log ($ACTIVITY_LOG) -----"
    if [ -f "$ACTIVITY_LOG" ]; then
        tail -n 20 "$ACTIVITY_LOG"
    else
        echo "No activity recorded yet."
    fi
}

# ======================= PHASE 1 (continued): Main loop =======================

log_action "Script started"

while true
do
    show_menu
    read -p "Enter your choice [0-9]: " choice || exit 0
    echo

    case $choice in
        1) system_info ;;
        2) cpu_memory ;;
        3) disk_usage ;;
        4) list_processes ;;
        5) search_process ;;
        6) kill_process ;;
        7) view_logs ;;
        8) search_logs ;;
        9) view_activity_log ;;
        0) log_action "Script exited"
           echo "Goodbye!"
           exit 0 ;;
        *) echo "Invalid choice. Please enter a number from 0 to 9." ;;
    esac

    pause
done
