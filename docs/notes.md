# Implementation Notes

## Laboratory data

The screenshots contain intentionally retained laboratory information, including the Kali Linux username `oxy`, filenames, process context, and local system details. These values belong to an isolated training environment and are included as implementation evidence.

The generated support bundle can contain logs, account names, process arguments, interface addresses, routes, and DNS settings. A real bundle should be reviewed before it is shared outside the administration team.

## Output handling

The original collector uses the current shell's default file permissions and does not set a restrictive `umask` or archive mode. Review and restrict access to the generated directory and archive before transferring real support data. The repository `.gitignore` prevents `_support/` and timestamped archives from being committed accidentally.

## Permissions and partial collection

Many files under `/var/log` are readable only by privileged accounts. The direct `cp /var/log/*.log` command may fail when the script runs as a standard user. Because `set -e` is enabled, that failure stops the collection. Running as root may collect more data, but it also increases the sensitivity of the resulting archive.

## Command availability

The script expects the required commands to be installed. Common package sources include:

- `util-linux`: `lscpu` and `lsblk`;
- `procps`: `free` and `ps`;
- `usbutils`: `lsusb`;
- `iproute2`: `ip`;
- `iputils-ping`: `ping`;
- `lsb-release`: `lsb_release`.

The script assumes these tools are present. If a required utility such as `lsusb` or `lsb_release` is missing, Bash displays the error and `set -e` stops execution. Standard error remains visible in the terminal rather than being written into the report files.

## DNS and connectivity evidence

`/etc/resolv.conf` may point to a local stub resolver rather than list every upstream DNS server. On systems using `systemd-resolved`, `resolvectl status` can provide additional resolver detail.

The ping result demonstrates only the ICMP echo traffic allowed by the tested path. Network devices may filter ICMP while other application traffic remains available. Traceroute appears in the manual laboratory evidence but is not part of the original automated script.

## Validation scope

The supplied lab evidence demonstrates directory creation, command execution, file generation, script editing, archive creation, and the resulting support tree. The repository script has also passed Bash syntax validation. A fresh run on a Linux host is required to regenerate the bundle.

## Repeated execution

The script always uses `_support` and retains the original `>>` operators. To prevent duplicate records, it automatically removes the previous `_support` directory before creating a new collection. Timestamped archives are not removed by this cleanup.
