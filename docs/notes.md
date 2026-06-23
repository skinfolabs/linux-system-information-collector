# Implementation Notes

## Laboratory data

The screenshots contain intentionally retained laboratory information, including the Kali Linux username `oxy`, filenames, process context, and local system details. These values belong to an isolated training environment and are included as implementation evidence.

The generated support bundle can contain logs, account names, process arguments, interface addresses, routes, and DNS settings. A real bundle should be reviewed before it is shared outside the administration team.

## Output protection

The collector sets `umask 077`, which makes newly created data accessible only to the account running the script. The final archive is explicitly set to mode `600`. The repository `.gitignore` prevents timestamped support directories and archives from being committed accidentally.

## Permissions and partial collection

Many files under `/var/log` are readable only by privileged accounts. The script copies readable top-level `.log` files, skips inaccessible files, and records a warning instead of claiming an entirely successful collection. Running as root may collect more data, but it also increases the sensitivity of the resulting archive.

## Command availability

The collector checks commands before running them. Common package sources include:

- `util-linux`: `lscpu` and `lsblk`;
- `procps`: `free` and `ps`;
- `usbutils`: `lsusb`;
- `pciutils`: `lspci`;
- `iproute2`: `ip`;
- `iputils-ping`: `ping`;
- `traceroute`: `traceroute`.

Unavailable commands are recorded in their expected output files and counted as warnings, allowing the remaining collectors to finish.

## DNS and connectivity evidence

`/etc/resolv.conf` may point to a local stub resolver rather than list every upstream DNS server. On systems using `systemd-resolved`, `resolvectl status` can provide additional resolver detail.

Ping and traceroute results demonstrate only the probe traffic allowed by the tested path. Network devices may filter ICMP echo requests or traceroute probes while other application traffic remains available.

## Validation scope

The supplied lab evidence demonstrates directory creation, command execution, file generation, script editing, archive creation, and the resulting support tree. The repository script has also passed Bash syntax validation. A fresh run on a Linux host is required to regenerate a complete bundle with the additional filesystem, PCI, and traceroute collectors.
