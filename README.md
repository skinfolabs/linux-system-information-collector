# Linux System Information and Support Bundle Collector

![Category](https://img.shields.io/badge/Category-System%20Administration-blue)
![Platform](https://img.shields.io/badge/Platform-Kali%20Linux-lightgrey)
![Focus](https://img.shields.io/badge/Focus-Bash%20Automation%20%7C%20Diagnostics%20%7C%20Support-blueviolet)
![Status](https://img.shields.io/badge/Status-Lab%20Validated-brightgreen)

> Project by Samuel Kim. All rights reserved. See [LICENSE](LICENSE).

## Overview

This project builds a basic Bash support collector for Linux systems. The script copies top-level log files and gathers hardware details, operating-system information, account and process data, network configuration, and a connectivity test into a structured support directory.

The individual commands are first demonstrated manually so their purpose and output can be understood before automation. The final script runs the original laboratory command sequence, refreshes the fixed `_support` directory, and packages that directory in a timestamped `tar.gz` archive.

From an operational and cybersecurity perspective, the project demonstrates why diagnostic data should be organized and reviewed before sharing. Support bundles can expose account names, process arguments, routes, DNS settings, and security-relevant logs. The repository therefore excludes generated bundles from version control, although the basic script itself does not apply custom file permissions or sanitize collected data.

## Objectives

- Create a predictable directory structure for Linux diagnostic data.
- Collect hardware, operating-system, process, account, and network information.
- Copy top-level `.log` files available to the account running the script.
- Record a four-packet ping test to Google Public DNS.
- Package the collection in an archive whose filename contains a timestamp.
- Clear the previous working directory before collecting new results.
- Stop when a required command fails or is unavailable.
- Explain the sensitivity and evidence limits of the generated bundle.

## Project Roadmap

| Section | What I configured |
|---------|-------------------|
| Workspace and logs | Created the support structure and copied top-level logs |
| Hardware inventory | Captured CPU, memory, block-device, and USB data |
| OS inventory | Recorded kernel, distribution, user, and process information |
| Network diagnostics | Collected interfaces, routes, DNS, and ping results |
| Bash automation | Combined the collectors into a reusable script |
| Archive validation | Verified the support tree and timestamped archive filename |

## Lab Environment

The workflow was demonstrated on a Kali Linux virtual machine. The repository preserves the original introductory script and its direct, sequential command structure.

| Component | Description |
|-----------|-------------|
| Linux host | Kali Linux training virtual machine |
| Shell | Bash with a `#!/bin/bash` shebang |
| Log source | Top-level `*.log` files under `/var/log` |
| Hardware sources | `lscpu`, `free`, `lsblk`, and `lsusb` |
| OS sources | `uname`, `lsb_release`, `/etc/passwd`, and `ps` |
| Network sources | `ip`, `/etc/resolv.conf`, and `ping` |
| Connectivity target | Google Public DNS address `8.8.8.8` |
| Output | Fixed `_support` directory and timestamped `tar.gz` archive |

> The usernames, filenames, and system details visible in this repository belong to an isolated laboratory environment and are intentionally retained as project evidence. Real support archives should always be reviewed before they are shared.

## Tools and Technologies

- Kali Linux
- Bash
- GNU core utilities
- procps and util-linux
- iproute2
- usbutils
- ping
- tar and gzip

## Implementation Walkthrough

The walkthrough follows the dependency order of the collector. A workspace is prepared first, each information category is tested independently, the commands are assembled into a Bash script, and the resulting directory and archive are validated at the end.

---------

## Workspace and Log Collection

The collector needs a predictable location before any diagnostic command writes output. Separating logs, hardware, operating-system, and network data makes the bundle easier to inspect and lets a support engineer locate the relevant evidence without reading one large mixed file.

The manual exercise and the script both use a fixed `_support` directory. Before collecting new data, the script removes the previous working directory and recreates the category folders. The archive receives a timestamped name such as `support-2026-06-23_191500.tar.gz`.

> The script keeps the beginner-friendly `>>` redirection used in the original project. Removing `_support` at the beginning ensures that these operators write into new files instead of appending duplicate results from an earlier run.

**Implemented controls:**

- Created dedicated `Log`, `hardware`, `OS`, and `Network` directories.
- Refreshed the fixed workspace before every collection.
- Copied top-level `.log` files that the current account can access.
- Created a separate text file for every hardware, OS, and network command.
- Stopped execution when a required command failed.

### Create the support workspace

The first manual command creates `_support` in the current directory and verifies it with `ls`. During automated execution, the previous `_support` directory is removed before the `Log`, `hardware`, `OS`, and `Network` subdirectories are recreated beneath the same root.

> `rm -rf _support` is limited to the script's generated working directory. Timestamped archives are not removed, so earlier packaged results remain available until an administrator deletes them intentionally.

```bash
rm -rf _support
mkdir _support
mkdir _support/Log
mkdir _support/hardware
mkdir _support/OS
mkdir _support/Network
```

![Support workspace created](images/01-workspace-and-log-collection/01-support-workspace-created.png)

<p><sub><strong>Screenshot 001 - Support Workspace Created:</strong> The `_support` directory is created and confirmed in the Kali Linux home directory.</sub></p>

### Collect readable Linux logs

Linux places many system and application records under `/var/log`. These files help support teams investigate startup failures, package activity, application errors, authentication events, and hardware or service problems.

Some logs are intentionally restricted to privileged accounts. The script uses `cp /var/log/*.log _support/Log` directly, so protected files may not be copied when it runs as a standard user. With `set -e` enabled, a failed copy stops the collection instead of producing an archive that silently lacks expected logs.

> Running the collector as root may increase log coverage, but it also increases the sensitivity of the resulting archive. Least privilege is preferable when the available user-readable logs are sufficient for the support task.

![Readable Linux log files](images/01-workspace-and-log-collection/02-readable-log-files.png)

<p><sub><strong>Screenshot 002 - Readable Log Files Collected:</strong> Log files available to the laboratory account are stored in the support workspace for later archiving.</sub></p>

---------

## Hardware Information Collection

Hardware inventory gives a support engineer a concise view of the system running the workload. CPU architecture, available memory, block devices, and connected USB peripherals can help explain performance limitations, storage layout, missing devices, and driver requirements.

The manual exercise explores several hardware commands, while the original final script automates four of them: `lscpu`, `free -m`, `lsblk -d`, and `lsusb`. This keeps the implementation appropriate for an introductory Bash project.

> `lsblk -d` lists block devices without expanding their partitions. It does not report mounted filesystem usage; `df -h` remains a useful manual follow-up when free space must be investigated.

**Implemented controls:**

- Captured CPU architecture with `lscpu`.
- Recorded memory usage with `free -m`.
- Collected block-device information with `lsblk -d`.
- Enumerated connected USB devices with `lsusb`.

### Run the hardware collectors

The commands redirect each automated hardware category into its own text file. The screenshot also records exploratory `df` and `lspci` commands, but those two commands are not part of the original final script.

> The script uses `>>`, which appends to an existing file. The startup cleanup makes this safe for repeated runs because every output file is newly created.

```bash
lscpu >> _support/hardware/CPU_info.txt
free -m | grep 'Mem' >> _support/hardware/Memory_info.txt
lsblk -d >> _support/hardware/Storage_info.txt
lsusb >> _support/hardware/USB_info.txt
```

![Hardware collection commands](images/02-hardware-information/01-hardware-collection-commands.png)

<p><sub><strong>Screenshot 003 - Hardware Collection Commands:</strong> CPU, memory, filesystem, USB, PCI, and block-device commands are explored manually before the selected collectors are added to the script.</sub></p>

### Review the hardware output files

The generated files are listed from the workspace after the commands complete. Their presence confirms that the individual collectors produced artifacts that can be organized and included in the support archive.

> File creation confirms that output was written, but an administrator should still inspect the content. Standard error is shown in the terminal, and `set -e` stops the script when a required command such as `lsusb` is unavailable.

![Hardware output files](images/02-hardware-information/02-hardware-output-files.png)

<p><sub><strong>Screenshot 004 - Hardware Output Files:</strong> The laboratory workspace shows the separate files produced while testing the hardware collection commands.</sub></p>

---------

## Operating System and Account Inventory

Operating-system data identifies the kernel and distribution responsible for device support, package availability, service behavior, and security updates. Process and account information adds the runtime context needed to investigate resource consumption or unexpected activity.

The original script combines `uname -a` and `lsb_release -a` in `os_info.txt`. It also reads the username, UID, and GID fields from `/etc/passwd` and removes only the line beginning with `root`.

> `/etc/passwd` is an account database, not a list of currently logged-in people. It includes service and system identities, so the intended account type must be defined before the output is interpreted.

**Implemented controls:**

- Recorded kernel and distribution information.
- Recorded non-root account entries from `/etc/passwd`.
- Captured the active process list with `ps aux`.

### Collect kernel, distribution, user, and process data

The workflow writes kernel and distribution details to `os_info.txt`, account fields to `users_info.txt`, and the process list to `Processes_info.txt`. The account filter excludes `root`, but it may still include system and service identities; it should not be interpreted as a list of human users only.

> Process arguments and account data may reveal operational details even when no passwords are present. They should be treated as support evidence and reviewed before the archive is shared.

![Operating system collection commands](images/03-operating-system-information/01-os-collection-commands.jpg)

<p><sub><strong>Screenshot 005 - Operating System Collection:</strong> Kernel, distribution, account, and process commands are executed and redirected into individual support files.</sub></p>

---------

## Network Configuration and Diagnostics

Network troubleshooting depends on more than a single connectivity test. Interface addresses establish local configuration, the routing table identifies the selected next hop, and resolver settings show where name-resolution requests are sent.

Ping measures ICMP echo reachability and round-trip time to `8.8.8.8`. Traceroute is demonstrated manually in the lab as an additional path-inspection command, but the original final script automates only ping.

> A failed ping or incomplete traceroute does not prove that every network service is unavailable. Firewalls can block ICMP or traceroute probes while DNS, HTTPS, or other application traffic remains functional.

**Implemented controls:**

- Captured interface addresses with `ip addr show`.
- Recorded the routing table with `ip route show`.
- Saved resolver configuration from `/etc/resolv.conf`.
- Tested reachability to `8.8.8.8`.

### Record interfaces, routes, and DNS settings

The three configuration commands establish the local network state before active probes are interpreted. Without this baseline, a failed test cannot be reliably separated from a missing address, incorrect route, or resolver configuration problem.

> `/etc/resolv.conf` may contain a local stub resolver such as `127.0.0.53`. On systems using `systemd-resolved`, `resolvectl status` can provide additional upstream DNS details.

![Network collection commands](images/04-network-diagnostics/01-network-collection-commands.jpg)

<p><sub><strong>Screenshot 006 - Network Configuration Collection:</strong> Interface, route, and DNS commands create separate network diagnostic files in the support workspace.</sub></p>

### Run ping and review the route manually

The final script sends four ICMP echo requests to `8.8.8.8` and saves the result as `Ping_info.txt`. The screenshot also shows a manual traceroute to `8.8.4.4`, which provides learning context but is not written into the archive by the original script.

> Ping answers whether the destination returned ICMP echo replies during the test. Traceroute answers which hops replied to its probes. Neither command alone validates DNS, web access, or every protocol across the path.

```bash
ping -c 4 8.8.8.8 >> _support/Network/Ping_info.txt
traceroute 8.8.4.4
```

![Ping and traceroute results](images/04-network-diagnostics/02-ping-and-traceroute-results.png)

<p><sub><strong>Screenshot 007 - Ping and Traceroute Results:</strong> The lab validates reachability with ping and demonstrates traceroute as a separate manual path-diagnostic command.</sub></p>

---------

## Bash Script Development

Running each diagnostic manually is useful for learning, but it becomes repetitive. Bash automation places the demonstrated commands in one sequential workflow with predictable folders and filenames.

The repository preserves the original introductory structure and uses Unix LF line endings. Two small safeguards were added: `set -e` stops execution after a failed required command, and `_support` is refreshed before collection. The remaining commands stay in their original sequence.

> The `.sh` extension is conventional rather than mandatory. Direct execution depends on a valid shebang, Unix-compatible line endings, and execute permission; a CRLF shebang can fail with a `bad interpreter` error on Linux.

**Implemented controls:**

- Created an executable Bash script.
- Used a fixed `_support` output directory.
- Used straightforward sequential commands and append redirection.
- Stopped after failed required commands with `set -e`.
- Removed the previous working directory before a new run.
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

The repository keeps the original structure and adds only the two safeguards described above. The complete implementation is available in [`scripts/script.sh`](scripts/script.sh).

> The script intentionally uses direct commands instead of an abstraction layer. This makes every collected value, destination file, and execution step visible to readers who are still learning Bash.

![Script editing in Nano](images/05-script-development/02-script-editing-in-nano.jpg)

<p><sub><strong>Screenshot 009 - Script Assembly in Nano:</strong> The OS, network, timestamp, archive, and completion sections are combined into the Bash workflow.</sub></p>

### Complete Bash collector source

The current script is included below as searchable Bash code rather than an image. The maintained file is [`scripts/script.sh`](scripts/script.sh); the embedded copy makes the collection commands and archive logic visible directly in the walkthrough.

> The code block and the standalone script contain the same implementation. The file in `scripts/` remains the executable source, while this section provides a readable reference alongside the project explanation.

<details>
<summary><strong>View the complete script.sh implementation</strong></summary>

```bash
#!/bin/bash

set -e

# Remove data from the previous run
rm -rf _support

mkdir _support
mkdir _support/Log
mkdir _support/hardware
mkdir _support/OS
mkdir _support/Network


# Copy log files
cp /var/log/*.log _support/Log



# Get hardware information
# CPU
lscpu >> _support/hardware/CPU_info.txt
# Memory
free -m | grep 'Mem' >> _support/hardware/Memory_info.txt
# Storage (list disks)
lsblk -d >> _support/hardware/Storage_info.txt
# Peripheral devices (USB)
lsusb >> _support/hardware/USB_info.txt


# Get OS information
# Kernel version
uname -a >> _support/OS/os_info.txt
# Distribution info
lsb_release -a >> _support/OS/os_info.txt
# Users list (non-root)
cut -d: -f1-3 /etc/passwd | grep -Ev '^root' >> _support/OS/users_info.txt
# Processes
ps aux -e  >> _support/OS/Processes_info.txt


# Get network information
# Network interfaces (active)
ip addr show  >> _support/Network/Interface_info.txt
# Routing table
ip route show >> _support/Network/route_info.txt
# DNS information
cat /etc/resolv.conf >> _support/Network/DNS_info.txt
# Network check (ping example)
ping -c 4 8.8.8.8 >> _support/Network/Ping_info.txt


# Create timestamp for archive filename
timestamp=$(date +%Y-%m-%d_%H%M%S)
# Create archive file
tar -czvf support-${timestamp}.tar.gz _support


# Inform user about completion
echo "Support archive created: support-${timestamp}.tar.gz"
```

</details>

## Execution and Archive Validation

The final stage runs the script and validates both forms of output: the uncompressed support directory and the compressed archive. The directory allows immediate inspection, while the archive provides one portable file for controlled transfer to a support engineer.

The script prints the timestamped archive name after running `tar`. Generated directories and archives are excluded through `.gitignore`, preventing operational support data from being committed accidentally.

> With `set -e`, a failed required command prevents the later archive step from running. The generated files should still be reviewed to confirm that their contents are useful and complete.

**Implemented controls:**

- Executed the collector as a Bash script.
- Stopped the workflow when a required command failed.
- Recreated the working directory for each run.
- Created a timestamped support archive.
- Validated the category structure and generated files.

### Generate the timestamped support archive

The execution result shows `script.sh`, the refreshed `_support` directory, and a `support-*.tar.gz` archive. The script clears the source directory automatically before each collection, while timestamped archive names preserve separately packaged runs.

> The archive is intentionally treated as sensitive diagnostic material. It should be transferred only through an approved channel and removed according to the organization's support-data retention policy.

```bash
./scripts/script.sh
```

![Support archive created](images/06-execution-and-validation/01-support-archive-created.jpg)

<p><sub><strong>Screenshot 010 - Timestamped Support Archive:</strong> Script execution produces both the support directory and a compressed archive carrying the collection timestamp.</sub></p>

### Validate the collected directory tree

The tree view confirms that the original support bundle separates hardware, logs, network, and OS data. It contains the same output categories and filenames created by the repository script.

> A clear directory structure reduces troubleshooting time because the recipient can locate the relevant evidence without unpacking unrelated information into one working file.

![Support directory tree](images/06-execution-and-validation/02-support-directory-tree.png)

<p><sub><strong>Screenshot 011 - Support Directory Validation:</strong> The generated tree contains categorized hardware, log, network, and operating-system evidence.</sub></p>

## Testing and Verification

- Verified the supplied workflow against all retained laboratory screenshots.
- Confirmed the repository script passes `bash -n` syntax validation.
- Confirmed the script uses Unix LF line endings.
- Confirmed that the embedded source matches `scripts/script.sh`.
- Verified that the documented output tree matches the original commands.
- Confirmed that generated support data is excluded from Git.
- Verified all 11 published images, captions, relative links, and manifest entries.

The screenshots demonstrate the original collection and archive workflow on Kali Linux. A fresh Linux execution is required to regenerate the bundle on another host.

## Results

The project converts a manual Linux troubleshooting checklist into a reusable support-bundle collector. The resulting archive combines hardware, OS, account, process, network, connectivity, and available top-level log evidence while keeping each category easy to inspect.

The implementation demonstrates basic command sequencing, output redirection, directory organization, failure handling, and archive creation. Its permission and collection limitations are documented openly in [`docs/notes.md`](docs/notes.md).

## Skills Demonstrated

- Bash scripting and control flow
- Linux filesystem and permission management
- Hardware and operating-system inventory
- Process and account inspection
- Interface, routing, DNS, and ping diagnostics
- Log collection and support-data handling
- Archive creation with tar and gzip
- Basic failure handling with `set -e`
- Sequential Bash commands and output redirection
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
- Generated `_support/` directories and `support-*.tar.gz` archives are excluded from Git.
- Optional tools may need to be installed before a complete collection can run.
- Review every real support archive before sharing it because it may contain sensitive operational data.
