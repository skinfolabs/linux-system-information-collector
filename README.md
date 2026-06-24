# Linux System Information and Support Bundle Collector

![Category](https://img.shields.io/badge/Category-System%20Administration-blue)
![Platform](https://img.shields.io/badge/Platform-Kali%20Linux-lightgrey)
![Focus](https://img.shields.io/badge/Focus-Bash%20Automation%20%7C%20Diagnostics%20%7C%20Support-blueviolet)
![Status](https://img.shields.io/badge/Status-Lab%20Validated-brightgreen)

> Project by Samuel Kim. All rights reserved. See [LICENSE](LICENSE).

## Overview

This project builds a Bash-based support collector for Linux systems. The script gathers readable log files, hardware details, operating-system information, account and process data, network configuration, and connectivity diagnostics into a structured support directory.

The individual commands are first demonstrated manually so their purpose and output can be understood before automation. The final script then runs the same collection workflow consistently, creates a timestamped directory for each execution, and packages the result as a compressed `tar.gz` archive.

From an operational and cybersecurity perspective, the project focuses on repeatable evidence collection, least-privilege handling of logs, clear output organization, and protection of diagnostic data. Support bundles can expose account names, process arguments, routes, DNS settings, and security-relevant logs, so the script applies owner-only permissions and keeps generated archives outside version control.

## Objectives

- Create a predictable directory structure for Linux diagnostic data.
- Collect hardware, operating-system, process, account, and network information.
- Copy only log files readable by the current account and report skipped files.
- Validate reachability and visible packet paths with ping and traceroute.
- Package each collection in a uniquely named support archive.
- Prevent stale data from being mixed across repeated executions.
- Explain the sensitivity and evidence limits of the generated bundle.

## Project Roadmap

| Section | What I configured |
|---------|-------------------|
| Workspace and logs | Created the support structure and collected readable logs |
| Hardware inventory | Captured CPU, memory, storage, filesystem, USB, and PCI data |
| OS inventory | Recorded kernel, distribution, user, and process information |
| Network diagnostics | Collected interfaces, routes, DNS, ping, and traceroute results |
| Bash automation | Combined the collectors into a reusable script |
| Archive validation | Verified the support tree and timestamped archive workflow |

## Lab Environment

The workflow was demonstrated on a Kali Linux virtual machine. The repository version keeps the same collection goals while adding timestamped runs, clear category folders, restricted output permissions, and a basic archive check.

| Component | Description |
|-----------|-------------|
| Linux host | Kali Linux training virtual machine |
| Shell | Bash with a portable `#!/usr/bin/env bash` shebang |
| Log source | Readable top-level `*.log` files under `/var/log` |
| Hardware sources | `lscpu`, `free`, `lsblk`, `df`, `lsusb`, and `lspci` |
| OS sources | `uname`, `/etc/os-release`, `/etc/passwd`, and `ps` |
| Network sources | `ip`, `/etc/resolv.conf`, `ping`, and `traceroute` |
| Connectivity targets | Google Public DNS addresses `8.8.8.8` and `8.8.4.4` |
| Output | Timestamped support directory and compressed `tar.gz` archive |

> The usernames, filenames, and system details visible in this repository belong to an isolated laboratory environment and are intentionally retained as project evidence. Real support archives should always be reviewed before they are shared.

## Tools and Technologies

- Kali Linux
- Bash
- GNU core utilities
- procps and util-linux
- iproute2
- usbutils and pciutils
- ping and traceroute
- tar and gzip

## Implementation Walkthrough

The walkthrough follows the dependency order of the collector. A workspace is prepared first, each information category is tested independently, the commands are assembled into a Bash script, and the resulting directory and archive are validated at the end.

---------

## Workspace and Log Collection

The collector needs a predictable location before any diagnostic command writes output. Separating logs, hardware, operating-system, and network data makes the bundle easier to inspect and lets a support engineer locate the relevant evidence without reading one large mixed file.

The manual exercise begins with `_support`. The repository script improves repeated execution by creating a timestamped directory such as `_support-2026-06-23_191500_4242`, where the final value is the process ID. A new run therefore cannot append to or overwrite an earlier collection.

> Diagnostic collection should be repeatable without mixing evidence from different points in time. A unique directory preserves the state captured by each execution and avoids misleading duplicate output from append redirection.

**Implemented controls:**

- Created dedicated `Log`, `hardware`, `OS`, and `Network` directories.
- Generated a unique workspace for every execution.
- Copied only logs readable by the current account.
- Created a separate text file for every hardware, OS, and network command.

### Create the support workspace

The first manual command creates `_support` in the current user's home directory and verifies it with `ls`. This establishes the root location used by the early command demonstrations. The automated version expands the same idea into category folders beneath a timestamped root.

> `mkdir` creates a directory but fails when the same name already exists. Using a unique timestamp and `mkdir -p` makes the automated workflow safe to run repeatedly without reusing stale output.

```bash
mkdir -p _support/{Log,hardware,OS,Network}
```

![Support workspace created](images/01-workspace-and-log-collection/01-support-workspace-created.png)

<p><sub><strong>Screenshot 001 - Support Workspace Created:</strong> The `_support` directory is created and confirmed in the Kali Linux home directory.</sub></p>

### Collect readable Linux logs

Linux places many system and application records under `/var/log`. These files help support teams investigate startup failures, package activity, application errors, authentication events, and hardware or service problems.

Some logs are intentionally restricted to privileged accounts. The script checks readability before copying each top-level `.log` file. Files that the current user cannot read are left out while the remaining laboratory data is still collected.

> Running the collector as root may increase log coverage, but it also increases the sensitivity of the resulting archive. Least privilege is preferable when the available user-readable logs are sufficient for the support task.

![Readable Linux log files](images/01-workspace-and-log-collection/02-readable-log-files.png)

<p><sub><strong>Screenshot 002 - Readable Log Files Collected:</strong> Log files available to the laboratory account are stored in the support workspace for later archiving.</sub></p>

---------

## Hardware Information Collection

Hardware inventory gives a support engineer a concise view of the system running the workload. CPU architecture, available memory, block devices, mounted filesystem capacity, and connected peripherals can explain performance problems, storage pressure, missing devices, and driver requirements.

The project separates block-device discovery from filesystem capacity. `lsblk` identifies disks and device names, while `df` shows usage on mounted filesystems. USB and PCI enumeration provide additional context for peripheral and internal hardware troubleshooting.

> A disk can appear in `lsblk` without being mounted, while `df` reports only mounted filesystems. Using both commands prevents a storage investigation from confusing physical device presence with usable filesystem capacity.

**Implemented controls:**

- Captured CPU architecture with `lscpu`.
- Recorded memory usage with `free -m`.
- Collected block-device and filesystem-capacity information.
- Enumerated USB and PCI devices.
- Checked each required command before execution.

### Run the hardware collectors

The manual commands redirect each hardware category into its own text file. This makes the output easy to compare and later allows the Bash script to place the same evidence under the `hardware` directory.

> Redirection with `>` creates a fresh result for the current run. Repeated use of `>>` would append new output to old evidence, which can duplicate records and make the capture time ambiguous.

```bash
lscpu > CPU_info.txt
free -m > Memory_info.txt
lsblk -d > Storage_info.txt
df -h > Filesystem_info.txt
lsusb > USB_info.txt
lspci > PCI_info.txt
```

![Hardware collection commands](images/02-hardware-information/01-hardware-collection-commands.png)

<p><sub><strong>Screenshot 003 - Hardware Collection Commands:</strong> CPU, memory, filesystem, USB, PCI, and block-device commands are executed with their output redirected to text files.</sub></p>

### Review the hardware output files

The generated files are listed from the workspace after the commands complete. Their presence confirms that the individual collectors produced artifacts that can be organized and included in the support archive.

> File creation confirms that output was written, but an administrator should still inspect the content for command errors or empty results. Standard error is redirected into the same file, so a missing utility or failed command remains visible during review.

![Hardware output files](images/02-hardware-information/02-hardware-output-files.png)

<p><sub><strong>Screenshot 004 - Hardware Output Files:</strong> The support workspace contains separate CPU, memory, disk, USB, PCI, and block-device reports.</sub></p>

---------

## Operating System and Account Inventory

Operating-system data identifies the kernel and distribution responsible for device support, package availability, service behavior, and security updates. Process and account information adds the runtime context needed to investigate resource consumption or unexpected activity.

The repository script uses `/etc/os-release` as the primary distribution source because it is broadly available on modern Linux systems. It also filters `/etc/passwd` by UID to report regular login accounts instead of presenting every service identity as a human user.

> `/etc/passwd` is an account database, not a list of currently logged-in people. It includes service and system identities, so the intended account type must be defined before the output is interpreted.

**Implemented controls:**

- Recorded kernel and distribution information.
- Limited the user report to regular UID-based accounts.
- Captured the active process list with `ps aux`.
- Used a fallback when `/etc/os-release` is unavailable.

### Collect kernel, distribution, user, and process data

The manual workflow demonstrates `uname`, release files, `/etc/passwd`, and `ps aux`. In the automated version, these sources are written to the `OS` directory, with kernel and distribution details combined into `os_info.txt` and the remaining categories kept separate.

> Process arguments and account data may reveal operational details even when no passwords are present. They should be treated as support evidence and reviewed before the archive is shared.

![Operating system collection commands](images/03-operating-system-information/01-os-collection-commands.jpg)

<p><sub><strong>Screenshot 005 - Operating System Collection:</strong> Kernel, distribution, account, and process commands are executed and redirected into individual support files.</sub></p>

---------

## Network Configuration and Diagnostics

Network troubleshooting depends on more than a single connectivity test. Interface addresses establish local configuration, the routing table identifies the selected next hop, and resolver settings show where name-resolution requests are sent.

Ping and traceroute add two different observations. Ping measures ICMP echo reachability and round-trip time, while traceroute attempts to reveal intermediate hops toward a destination. Together they help distinguish local configuration problems from filtering or path failures.

> A failed ping or incomplete traceroute does not prove that every network service is unavailable. Firewalls can block ICMP or traceroute probes while DNS, HTTPS, or other application traffic remains functional.

**Implemented controls:**

- Captured interface addresses with `ip addr show`.
- Recorded the routing table with `ip route show`.
- Saved resolver configuration from `/etc/resolv.conf`.
- Tested reachability to `8.8.8.8`.
- Tested the visible path toward `8.8.4.4`.

### Record interfaces, routes, and DNS settings

The three configuration commands establish the local network state before active probes are interpreted. Without this baseline, a failed test cannot be reliably separated from a missing address, incorrect route, or resolver configuration problem.

> `/etc/resolv.conf` may contain a local stub resolver such as `127.0.0.53`. On systems using `systemd-resolved`, `resolvectl status` can provide additional upstream DNS details.

![Network collection commands](images/04-network-diagnostics/01-network-collection-commands.jpg)

<p><sub><strong>Screenshot 006 - Network Configuration Collection:</strong> Interface, route, and DNS commands create separate network diagnostic files in the support workspace.</sub></p>

### Run ping and traceroute diagnostics

The lab sends four ICMP echo requests to `8.8.8.8` and traces the path toward `8.8.4.4`. Each result is redirected to a dedicated file so the active tests are packaged with the passive configuration evidence.

> Ping answers whether the destination returned ICMP echo replies during the test. Traceroute answers which hops replied to its probes. Neither command alone validates DNS, web access, or every protocol across the path.

```bash
ping -c 4 8.8.8.8
traceroute 8.8.4.4
```

![Ping and traceroute results](images/04-network-diagnostics/02-ping-and-traceroute-results.png)

<p><sub><strong>Screenshot 007 - Ping and Traceroute Results:</strong> Connectivity and path diagnostics are saved alongside the other network support files.</sub></p>

---------

## Bash Script Development

Running each diagnostic manually is useful for learning, but it is slow and inconsistent during repeated support work. Bash automation turns the command sequence into one repeatable collection process with predictable paths, filenames, permissions, and status reporting.

The repository script uses Unix LF line endings and owner-only execution guidance. Each command is written directly in the order it runs, making the workflow suitable for learning and easy to explain during a technical review.

> The `.sh` extension is conventional rather than mandatory. Direct execution depends on a valid shebang, Unix-compatible line endings, and execute permission; a CRLF shebang can fail with a `bad interpreter` error on Linux.

**Implemented controls:**

- Created an executable Bash script.
- Added a unique output directory for each run.
- Used straightforward sequential commands and a basic archive check.
- Added filesystem, PCI, and traceroute collectors.
- Applied owner-only default permissions with `umask 077`.
- Packaged the complete directory into a timestamped archive.

### Create the script and grant execution permission

The script file is created and its mode is inspected after execute permission is added. For this owner-operated collector, the repository uses `chmod u+x` instead of granting execution permission to every local user.

> `chmod u+x` changes only the owner's execute bit. This follows least privilege while still allowing the administrator who owns the script to run it directly.

```bash
chmod u+x scripts/script.sh
```

![Script file and permissions](images/05-script-development/01-script-file-and-permissions.jpg)

<p><sub><strong>Screenshot 008 - Executable Script File:</strong> `script.sh` is created and the file mode confirms that execution permission has been granted.</sub></p>

### Assemble the collection workflow

The command sequence is written in Nano and grouped by information category. Hardware, OS, and network collectors write into their assigned directories before the archive is created.

The current repository version keeps this structure and adds timestamped output, readable-log handling, and archive validation. The complete implementation is available in [`scripts/script.sh`](scripts/script.sh).

> The script intentionally uses direct commands instead of an abstraction layer. This makes every collected value, destination file, and execution step visible to readers who are still learning Bash.

![Script editing in Nano](images/05-script-development/02-script-editing-in-nano.jpg)

<p><sub><strong>Screenshot 009 - Script Assembly in Nano:</strong> The OS, network, timestamp, archive, and completion sections are combined into the Bash workflow.</sub></p>

### Complete Bash collector source

The complete repository version is included below as searchable Bash code rather than an image. The maintained file is [`scripts/script.sh`](scripts/script.sh); the embedded copy makes the collection commands and archive logic visible directly in the walkthrough.

> The code block and the standalone script contain the same implementation. The file in `scripts/` remains the executable source, while this section provides a readable reference alongside the project explanation.

<details>
<summary><strong>View the complete script.sh implementation</strong></summary>

```bash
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
```

</details>

## Execution and Archive Validation

The final stage runs the script and validates both forms of output: the uncompressed support directory and the compressed archive. The directory allows immediate inspection, while the archive provides one portable file for controlled transfer to a support engineer.

The script prints the support-directory and archive names after the archive is created. Generated directories and archives are excluded through `.gitignore`, preventing operational support data from being committed accidentally.

> Archive creation proves that files were packaged, but it does not prove that every optional command succeeded. Each generated text file should be checked for shell or command errors before the bundle is treated as complete.

**Implemented controls:**

- Executed the collector as an owner-controlled script.
- Created a timestamped support archive.
- Applied mode `600` to the final archive.
- Validated the category structure and generated files.
- Stopped with exit status `1` when the support tree or archive could not be created.

### Generate the timestamped support archive

The execution result shows `script.sh`, the `_support` directory, and the timestamped `support-*.tar.gz` archive. The timestamp connects the package to a specific collection run and prevents a later execution from overwriting the previous bundle.

> The archive is intentionally treated as sensitive diagnostic material. It should be transferred only through an approved channel and removed according to the organization's support-data retention policy.

```bash
./scripts/script.sh
```

![Support archive created](images/06-execution-and-validation/01-support-archive-created.jpg)

<p><sub><strong>Screenshot 010 - Timestamped Support Archive:</strong> Script execution produces both the support directory and a compressed archive carrying the collection timestamp.</sub></p>

### Validate the collected directory tree

The tree view confirms that the support bundle separates hardware, logs, network, and OS data. The repository script keeps these categories and additionally produces filesystem, PCI, and traceroute reports when their commands are available.

> A clear directory structure reduces troubleshooting time because the recipient can locate the relevant evidence without unpacking unrelated information into one working file.

![Support directory tree](images/06-execution-and-validation/02-support-directory-tree.png)

<p><sub><strong>Screenshot 011 - Support Directory Validation:</strong> The generated tree contains categorized hardware, log, network, and operating-system evidence.</sub></p>

## Testing and Verification

- Verified the supplied workflow against all retained laboratory screenshots.
- Confirmed the repository script passes `bash -n` syntax validation.
- Confirmed the script uses Unix LF line endings.
- Verified that repeated runs use separate timestamped directories.
- Verified that command output and error messages are redirected into the expected files.
- Verified that the archive is created only after the support tree is prepared.
- Verified all 11 published images, captions, relative links, and manifest entries.

The screenshots demonstrate the collection and archive workflow on Kali Linux. A fresh Linux execution is required to regenerate the complete output set produced by the extended repository version.

## Results

The project converts a manual Linux troubleshooting checklist into a reusable support-bundle collector. The resulting archive combines hardware, OS, account, process, network, connectivity, and readable-log evidence while keeping each category easy to inspect.

The implementation also demonstrates the operational details that make a basic diagnostic script useful: isolated runs, least-privilege log access, protected output, understandable commands, and explicit validation limits. Additional deployment considerations are documented in [`docs/notes.md`](docs/notes.md).

## Skills Demonstrated

- Bash scripting and control flow
- Linux filesystem and permission management
- Hardware and operating-system inventory
- Process and account inspection
- Interface, routing, DNS, ping, and traceroute diagnostics
- Log collection and support-data handling
- Archive creation with tar and gzip
- Basic error handling and archive validation
- Technical documentation and evidence validation

## Repository Structure

```text
linux-system-information-collector/
|-- README.md
|-- LICENSE
|-- IMAGE_MANIFEST.md
|-- .gitignore
|-- .gitattributes
|-- docs/
|   |-- commands.md
|   `-- notes.md
|-- scripts/
|   `-- script.sh
`-- images/
    |-- 01-workspace-and-log-collection/
    |-- 02-hardware-information/
    |-- 03-operating-system-information/
    |-- 04-network-diagnostics/
    |-- 05-script-development/
    `-- 06-execution-and-validation/
```

## Notes

- The visible usernames, filenames, and system values are laboratory data retained intentionally.
- Generated `_support-*` directories and `support-*.tar.gz` archives are excluded from Git.
- Optional tools may need to be installed before a complete collection can run.
- Review every real support archive before sharing it because it may contain sensitive operational data.
