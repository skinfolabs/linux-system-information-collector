# Command Reference

The repository script automates the complete collection. These commands document the individual Linux data sources demonstrated in the lab.

## Prepare the workspace

```bash
mkdir -p _support/{Log,hardware,OS,Network}
```

## Hardware information

```bash
lscpu
free -m
lsblk -d
df -h
lsusb
lspci
```

- `lscpu` reports processor architecture and virtualization capabilities.
- `free -m` reports physical and swap memory in MiB.
- `lsblk -d` lists block devices without expanding partitions.
- `df -h` reports mounted filesystem usage and remaining capacity.
- `lsusb` and `lspci` enumerate USB and PCI devices.

## Operating-system information

```bash
uname -a
cat /etc/os-release
awk -F: '($3 >= 1000 && $1 != "nobody") {print $1, $3, $4, $6, $7}' /etc/passwd
ps aux
```

The UID filter focuses the report on regular login accounts instead of treating every service account as a human user.

## Network information

```bash
ip addr show
ip route show
cat /etc/resolv.conf
ping -c 4 8.8.8.8
traceroute 8.8.4.4
```

`ping` checks ICMP reachability and round-trip time. `traceroute` records the visible path toward a destination. Either test can be filtered by a firewall, so a timeout is not by itself proof that all network connectivity has failed.

## Run the collector

```bash
chmod u+x scripts/script.sh
./scripts/script.sh
```

Exit status `0` means the script created the support archive. Exit status `1` indicates that the support directory or archive could not be created. Command errors are redirected into the corresponding output files for review.

