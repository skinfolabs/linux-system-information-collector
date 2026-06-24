#!/bin/bash

umask 077

timestamp=$(date +%Y-%m-%d_%H%M%S)
run_id="${timestamp}_$$"
support_dir="_support-${run_id}"
archive_name="support-${run_id}.tar.gz"

if ! mkdir -p \
    "${support_dir}/Log" \
    "${support_dir}/hardware" \
    "${support_dir}/OS" \
    "${support_dir}/Network"; then
    echo "Could not create the support folders."
    exit 1
fi

# Copy log files that the current user can read.
for log_file in /var/log/*.log; do
    if [[ -r "$log_file" ]]; then
        cp "$log_file" "${support_dir}/Log/"
    fi
done

# Hardware information.
lscpu > "${support_dir}/hardware/CPU_info.txt" 2>&1
free -m > "${support_dir}/hardware/Memory_info.txt" 2>&1
lsblk -d > "${support_dir}/hardware/Storage_info.txt" 2>&1
df -h > "${support_dir}/hardware/Filesystem_info.txt" 2>&1
lsusb > "${support_dir}/hardware/USB_info.txt" 2>&1
lspci > "${support_dir}/hardware/PCI_info.txt" 2>&1

# Operating-system information.
uname -a > "${support_dir}/OS/Kernel_info.txt" 2>&1
if [[ -r /etc/os-release ]]; then
    cat /etc/os-release > "${support_dir}/OS/Distribution_info.txt"
else
    lsb_release -a > "${support_dir}/OS/Distribution_info.txt" 2>&1
fi
awk -F: '($3 >= 1000 && $1 != "nobody") {print $1, $3, $4, $6, $7}' \
    /etc/passwd > "${support_dir}/OS/Users_info.txt" 2>&1
ps aux > "${support_dir}/OS/Processes_info.txt" 2>&1

# Network information.
ip addr show > "${support_dir}/Network/Interface_info.txt" 2>&1
ip route show > "${support_dir}/Network/Route_info.txt" 2>&1
cat /etc/resolv.conf > "${support_dir}/Network/DNS_info.txt" 2>&1
ping -c 4 8.8.8.8 > "${support_dir}/Network/Ping_info.txt" 2>&1
traceroute 8.8.4.4 > "${support_dir}/Network/Traceroute_info.txt" 2>&1

if tar -czf "$archive_name" "$support_dir"; then
    chmod 600 "$archive_name"
    echo "Support directory created: $support_dir"
    echo "Support archive created: $archive_name"
else
    echo "Could not create the support archive."
    exit 1
fi
