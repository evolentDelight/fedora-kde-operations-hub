# Fedora KDE System Baseline

## Purpose

This document records the initial state of the Fedora KDE workstation before significant customization or project configuration.

It provides a public-safe reference for:

* Troubleshooting
* Change tracking
* Configuration documentation
* Portfolio presentation
* Future comparisons

Personally identifying values, local network details, unique hardware identifiers, usernames, and exact personal-storage paths are intentionally excluded.

## Operating system

* Distribution: Fedora Linux 44
* Desktop environment: KDE Plasma 6.7.3
* Kernel: `7.1.3-201.fc44.x86_64`
* Architecture: `x86_64`

## Hardware

### Processor

* Model: 12th Gen Intel Core i7-1260P
* Total cores: 12
* Logical processors: 16
* Threads per core: 2
* CPU sockets: 1
* Hardware virtualization: Intel VT-x

The processor uses Intel’s hybrid architecture with performance and efficiency cores.

### Memory

* Installed usable memory: approximately 15 GiB
* Configured compressed swap: 8 GiB
* Swap implementation: zram

At the time of inspection:

* Available memory: approximately 8.8 GiB
* Swap in use: 0 bytes

Memory-use values are point-in-time observations and will change during normal operation.

### Graphics

* Graphics adapter: Intel Alder Lake-P GT2
* Graphics family: Intel Iris Xe Graphics
* Graphics type: Integrated

## Storage architecture

The workstation uses separate physical drives for Windows and Fedora.

### External Fedora drive

* Storage type: USB solid-state drive
* Advertised capacity: 1 TB
* Reported Linux capacity: approximately 931.5 GiB

The external drive contains:

| Approximate size | Filesystem | Purpose                         |
| ---------------: | ---------- | ------------------------------- |
|        687.4 GiB | NTFS       | Protected personal storage      |
|          576 MiB | VFAT       | Fedora EFI System Partition     |
|            2 GiB | ext4       | Fedora `/boot`                  |
|        241.5 GiB | Btrfs      | Fedora root and home subvolumes |

Linux device names are omitted because they may change depending on device-detection order.

### Internal Windows drive

* Storage type: NVMe solid-state drive
* Advertised capacity: 1 TB
* Reported Linux capacity: approximately 953.9 GiB

The internal drive contains:

| Approximate size | Filesystem | Purpose                      |
| ---------------: | ---------- | ---------------------------- |
|          260 MiB | VFAT       | Windows system partition     |
|           16 MiB | Reserved   | Microsoft Reserved Partition |
|        951.6 GiB | NTFS       | Main Windows installation    |
|            2 GiB | NTFS       | Windows Recovery Environment |

## Fedora filesystems

### Btrfs filesystem

* Shared capacity: approximately 242 GiB
* Used at baseline: approximately 6.1 GiB
* Available at baseline: approximately 234 GiB
* Usage at baseline: approximately 3%

Subvolumes:

* `/` uses a dedicated Btrfs root subvolume.
* `/home` uses a dedicated Btrfs home subvolume.
* Both subvolumes share the same Btrfs filesystem capacity.

Relevant mount features:

* Zstandard compression level 1
* SSD-aware operation
* SELinux labeling
* Btrfs free-space tree version 2

### Boot filesystems

* `/boot`: approximately 2 GiB ext4
* `/boot/efi`: approximately 575 MiB VFAT
* `/boot` usage at baseline: approximately 25%
* `/boot/efi` usage at baseline: approximately 4%

### Personal storage

* Filesystem: NTFS
* Capacity: approximately 688 GiB
* Usage at baseline: approximately 1%
* Status: Mounted and accessible
* Safety classification: Protected

The filesystem label, exact device name, and exact mount path are excluded from this public document.

## Network baseline

* Primary connection type: Wi-Fi
* Interface state: Up
* IPv4 network type: Private home network
* IPv6: Configured
* Default route: Wi-Fi
* Loopback networking: IPv4 and IPv6 configured
* Wi-Fi Direct interface: Present but disconnected

The following values are intentionally excluded:

* Wi-Fi network name
* Exact network-interface name
* Exact IPv4 address
* Exact IPv6 address
* Router address
* MAC addresses

## Service health

* Failed systemd units: 0
* Optional virtual-machine guest services inspected: Inactive
* Optional iSCSI services inspected: Inactive
* Enterprise identity service inspected: Inactive
* `systemd-homed`: Active
* `systemd-homed` managed home areas: None

The primary Fedora account uses a traditional home directory rather than a `systemd-homed` managed home area.

## Security baseline

### SELinux

* Status: Enabled
* Current mode: Enforcing

SELinux must not be disabled as a routine troubleshooting method. Future issues will be investigated through logs, file labels, security contexts, and policy behavior.

### Firewall

* Firewall service: firewalld
* State: Running
* Active zone: `FedoraWorkstation`
* Assigned connection type: Wi-Fi

The exact network-interface name is excluded from this public document.

## Package repositories

Enabled repositories after cleanup:

* Fedora 44 base repository
* Fedora 44 updates repository
* Fedora Cisco OpenH264 repository

Unneeded third-party Firefox PWA repository definitions were:

1. Disabled
2. Identified
3. Checked for RPM ownership
4. Removed
5. Verified as absent

This cleanup demonstrated an evidence-first package-management workflow.

## Boot configuration

* Current UEFI boot selection: Fedora
* Fedora UEFI entry: Present and enabled
* Windows Boot Manager entry: Present and enabled
* Default Fedora kernel: `7.1.3-201.fc44.x86_64`
* Default Fedora boot title: Fedora Linux 44 KDE Plasma Desktop Edition

Firmware fallback options are available for:

* USB boot
* Optical-media boot
* Network boot

Exact UEFI entry numbers and firmware ordering are retained only in the private inventory.

## Safety boundaries

The following storage areas are protected:

* The entire internal Windows drive
* The Windows system and recovery partitions
* The main Windows installation partition
* The NTFS personal-storage partition on the external drive

Normal project exercises must not:

* Format these filesystems
* Resize these partitions
* Delete these partitions
* Overwrite their contents
* Modify their partition tables
* Replace their boot files

Potentially destructive storage commands require a separate review of:

1. The exact target device
2. The target filesystem
3. The expected effect
4. Available backups
5. The recovery procedure

## Baseline conclusion

At the time of inspection:

* Fedora and KDE were operating normally.
* No systemd units were failed.
* SELinux was enforcing.
* firewalld was running.
* Fedora and Windows boot entries were intact.
* Fedora storage capacity was healthy.
* The workstation had sufficient resources for monitoring, scripting, containers, phone integration, and future Arduino projects.
