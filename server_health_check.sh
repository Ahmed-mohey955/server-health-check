#!/usr/bin/env bash
set -euo pipefail

readonly LOG_FILE=$(mktemp /tmp/server_health.XXXXXX)

SERVER_FILE=""
REMOTE_USER=""

cleanup() {
    rm -f "$LOG_FILE"
}

trap cleanup EXIT INT TERM

log_info() {
    echo "[INFO] $1"
    echo "[INFO] $1" >> "$LOG_FILE"
}

log_error() {
    echo "[ERROR] $1"
    echo "[ERROR] $1" >> "$LOG_FILE"
}

usage() {
    echo "
Usage:
./server_health_check.sh -f <file> -u <user>
"
    exit 1
}

while getopts "f:u:h" opt; do
    case $opt in
        f) SERVER_FILE=$OPTARG ;;
        u) REMOTE_USER=$OPTARG ;;
        h) usage ;;
        *) usage ;;
    esac
done

if [[ -z "$SERVER_FILE" || -z "$REMOTE_USER" ]]; then
    log_error "Missing required argument"
    usage
fi

if [[ ! -f "$SERVER_FILE" ]]; then
    log_error "Server file not found"
    exit 1
fi

check_server() {
    local server=$1
    local user=$2

    log_info "----- Checking Server: $server -----"

    ssh "$user@$server" bash <<EOF >>"$LOG_FILE" 2>&1

echo "===== Uptime ====="
uptime

echo "===== Disk Usage ====="
df -h /

echo "===== Memory Usage ====="
free -m

echo "===== Failed SSH Attempts ====="

if [[ -f /var/log/secure ]]; then
    grep "Failed password" /var/log/secure | wc -l
elif [[ -f /var/log/auth.log ]]; then
    grep "Failed password" /var/log/auth.log | wc -l
else
    echo "Authentication log not found"
fi

EOF

    log_info "----- Finished Check: $server -----"
}

servers=()

while IFS= read -r line; do
    [[ -z "$line" ]] && continue
    [[ "$line" == \#* ]] && continue
    servers+=("$line")
done < "$SERVER_FILE"

if [[ ${#servers[@]} -eq 0 ]]; then
    log_error "No valid servers found"
    exit 1
fi

log_info "Found ${#servers[@]} servers. Starting..."

for server in "${servers[@]}"; do
    check_server "$server" "$REMOTE_USER"
done

log_info "All checks completed."

echo "Log file: $LOG_FILE"