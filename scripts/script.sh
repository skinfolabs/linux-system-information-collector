#!/usr/bin/env bash

set -uo pipefail
umask 077

timestamp=$(date +%Y-%m-%d_%H%M%S)
run_id="${timestamp}_$$"
support_dir="${PWD}/_support-${run_id}"
archive_path="${PWD}/support-${run_id}.tar.gz"
declare -a warnings=()

warn() {
    warnings+=("$1")
    printf 'WARNING: %s\n' "$1" >&2
}

create_output_tree() {
    if ! mkdir -p \
        "${support_dir}/Log" \
        "${support_dir}/hardware" \
        "${support_dir}/OS" \
        "${support_dir}/Network"; then
        printf 'ERROR: Unable to create the collection directory: %s\n' "$support_dir" >&2
        exit 1
    fi
}

capture() {
    local label=$1
    local output=$2
    shift 2

    local command_name=$1
    local error_file="${output}.stderr"

    if ! command -v "$command_name" >/dev/null 2>&1; then
        printf 'Command unavailable: %s\n' "$command_name" > "$output"
        warn "${label} was skipped because '${command_name}' is not installed."
        return
    fi

    if "$@" > "$output" 2> "$error_file"; then
        if [[ -s "$error_file" ]]; then
            warn "${label} completed with messages recorded in $(basename "$error_file")."
        else
            rm -f -- "$error_file"
        fi
    else
        local status=$?
        warn "${label} failed with exit status ${status}; partial output was retained."
        [[ -s "$error_file" ]] || rm -f -- "$error_file"
    fi
}

collect_logs() {
    local copied=0
    local skipped=0
    local log_file
    local -a log_files=()

    shopt -s nullglob
    log_files=(/var/log/*.log)
    shopt -u nullglob

    if ((${#log_files[@]} == 0)); then
        warn "No top-level .log files were found in /var/log."
    fi

    for log_file in "${log_files[@]}"; do
        if [[ -r "$log_file" ]] && cp -- "$log_file" "${support_dir}/Log/"; then
            ((copied += 1))
        else
            ((skipped += 1))
            warn "Unreadable log was skipped: ${log_file}"
        fi
    done

    {
        printf 'Readable log files copied: %d\n' "$copied"
        printf 'Unreadable or failed log files: %d\n' "$skipped"
    } > "${support_dir}/Log/collection_summary.txt"
}

collect_os_information() {
    local output="${support_dir}/OS/os_info.txt"
    local error_file="${output}.stderr"
    local distribution_missing=0

    {
        printf '## Kernel information\n'
        uname -a
        printf '\n## Distribution information\n'
        if [[ -r /etc/os-release ]]; then
            cat /etc/os-release
        elif command -v lsb_release >/dev/null 2>&1; then
            lsb_release -a
        else
            printf 'Distribution information is unavailable.\n'
            distribution_missing=1
        fi
    } > "$output" 2> "$error_file"

    if ((distribution_missing)); then
        warn "Neither /etc/os-release nor lsb_release is available."
    fi

    if [[ -s "$error_file" ]]; then
        warn "OS information completed with messages recorded in $(basename "$error_file")."
    else
        rm -f -- "$error_file"
    fi
}

create_output_tree
collect_logs

# Hardware information
capture "CPU information" "${support_dir}/hardware/CPU_info.txt" lscpu
capture "Memory information" "${support_dir}/hardware/Memory_info.txt" free -m
capture "Block-device information" "${support_dir}/hardware/Storage_info.txt" lsblk -d
capture "Filesystem capacity" "${support_dir}/hardware/Filesystem_info.txt" df -h
capture "USB-device information" "${support_dir}/hardware/USB_info.txt" lsusb
capture "PCI-device information" "${support_dir}/hardware/PCI_info.txt" lspci

# Operating-system information
collect_os_information
capture "Regular user accounts" "${support_dir}/OS/users_info.txt" \
    awk -F: '($3 >= 1000 && $1 != "nobody") {printf "%s (UID %s, GID %s, home %s, shell %s)\n", $1, $3, $4, $6, $7}' \
    /etc/passwd
capture "Process list" "${support_dir}/OS/Processes_info.txt" ps aux

# Network information
capture "Network interfaces" "${support_dir}/Network/Interface_info.txt" ip addr show
capture "Routing table" "${support_dir}/Network/route_info.txt" ip route show
capture "DNS resolver configuration" "${support_dir}/Network/DNS_info.txt" cat /etc/resolv.conf
capture "Ping connectivity test" "${support_dir}/Network/Ping_info.txt" ping -c 4 8.8.8.8
capture "Traceroute path test" "${support_dir}/Network/Traceroute_info.txt" traceroute 8.8.4.4

if ! tar -czf "$archive_path" -C "$(dirname "$support_dir")" "$(basename "$support_dir")"; then
    printf 'ERROR: Unable to create support archive: %s\n' "$archive_path" >&2
    exit 1
fi

chmod 600 "$archive_path"

printf '\nSupport directory: %s\n' "$support_dir"
printf 'Support archive:   %s\n' "$archive_path"

if ((${#warnings[@]} > 0)); then
    printf 'Collection completed with %d warning(s). Review the console and .stderr files.\n' \
        "${#warnings[@]}"
    exit 2
fi

printf 'Collection completed successfully.\n'
