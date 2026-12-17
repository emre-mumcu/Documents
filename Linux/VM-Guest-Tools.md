# Virtual Machine Guest Tools

Guest tools improve the integration of a Linux virtual machine with the host: screen resizing, shared clipboard, drag & drop, shared folders and time synchronization.

## VMware (open-vm-tools)

For Linux guests on VMware Workstation, Fusion or ESXi, use the distribution's `open-vm-tools` package (recommended by VMware instead of the bundled VMware Tools):

```bash
sudo apt update
sudo apt install open-vm-tools open-vm-tools-desktop -y   # -desktop only for GUI systems
sudo reboot

systemctl status open-vm-tools
vmtoolsd --version
```

On RHEL / Rocky Linux: `sudo dnf install open-vm-tools`.

## VirtualBox

[Update](Ubuntu/Update.md) the system first. Install the packages required to build the kernel modules:

* `build-essential`: a meta-package with the basic tools to compile C/C++ code (gcc, make).
* `dkms` (Dynamic Kernel Module Support): automatically rebuilds kernel modules (like drivers) whenever a new kernel is installed.
* `linux-headers-$(uname -r)`: the C header files for the running kernel version, needed to compile kernel modules.

```bash
# $(uname -r) inserts the current kernel version
sudo apt install build-essential dkms linux-headers-$(uname -r)
```

### Insert the Guest Additions ISO

In the VirtualBox menu bar, go to **Devices > Insert Guest Additions CD image…**. Ubuntu usually auto-mounts the CD. If not, mount it manually:

```bash
sudo mount /dev/cdrom /mnt
```

Run the installer and reboot:

```bash
sudo /mnt/VBoxLinuxAdditions.run
sudo reboot
```

**On a headless Ubuntu server**, or as an alternative to the ISO, use the distribution packages:

```bash
sudo apt install virtualbox-guest-utils          # server
sudo apt install virtualbox-guest-x11            # desktop (older releases)
```

### Check That the Kernel Modules Are Loaded

```bash
lsmod | grep vbox
```

## Hyper-V / QEMU-KVM

```bash
# Hyper-V: integration services are part of the kernel; optional tools:
sudo apt install linux-tools-virtual linux-cloud-tools-virtual

# QEMU / KVM (Proxmox, virt-manager)
sudo apt install qemu-guest-agent spice-vdagent
sudo systemctl enable --now qemu-guest-agent
```

## Check the Network

```bash
ip a
ip addr show
hostname -I
```

Kernel modules used by guest drivers: see [Kernel Modules](Kernel-Modules.md).
