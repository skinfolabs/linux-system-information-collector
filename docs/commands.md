# Command Reference

The repository script automates the complete collection. These commands document the individual Linux data sources demonstrated in the lab.

## Prepare the workspace

```bash
rm -rf _support
mkdir _support
mkdir _support/Log
mkdir _support/hardware
mkdir _support/OS
mkdir _support/Network
```

## Hardware information

```bash
lscpu
free -m
lsblk -d
lsusb
```

- `lscpu` reports processor architecture and virtualization capabilities.
- `free -m` reports physical and swap memory in MiB.
- `lsblk -d` lists block devices without expanding partitions.
- `lsusb` enumerates connected USB devices.

The laboratory screenshots also demonstrate `df -h` and `lspci` as useful manual checks. They are not included in the original final script.

## Operating-system information

```bash
uname -a
lsb_release -a
cut -d: -f1-3 /etc/passwd | grep -Ev '^root'
ps aux -e
```

The account command removes the `root` line but can still include system and service accounts. Its output should be interpreted as non-root account entries, not only human login users.

## Network information

```bash
ip addr show
ip route show
cat /etc/resolv.conf
ping -c 4 8.8.8.8
```

`ping` checks ICMP reachability and round-trip time. The laboratory screenshots also demonstrate `traceroute 8.8.4.4` manually, but the original script does not automate it. ICMP can be filtered by a firewall, so a timeout is not by itself proof that all network connectivity has failed.

## Run the collector

```bash
chmod u+x scripts/script.sh
./scripts/script.sh
```

The script uses `set -e`, so a missing required command or another command failure stops execution before archive creation. After a successful run, review the terminal output, generated files, and archive contents before sharing the bundle.
