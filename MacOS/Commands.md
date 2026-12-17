# macOS Commands

## System & Hardware Information

```zsh
# CPU name
sysctl -n machdep.cpu.brand_string

# All CPU details
sysctl -a | grep machdep.cpu

# System info
system_profiler SPHardwareDataType
system_profiler SPHardwareDataType | grep "Chip\|Processor Name"
system_profiler SPSoftwareDataType
sw_vers

# Network quality test
networkquality
```

## Files

```zsh
# Create an empty file
touch filename.txt

# Write content to the file
echo "Your text here" > filename.txt

# Open the current folder in Finder
open .

# Copy a folder and its contents
cp -R /path1/demo /path2/demo
```

With `cp -R`, the source folder name must not end with a slash: `cp -R /path1/demo /path2/demo` copies the folder `demo`, while `cp -R /path1/demo/ /path2/demo` copies only the **contents** of `demo`.

```zsh
# Rename / move
mv /path1/folder1 /path1/folder2

# SHA-256 checksum
shasum -a 256 /path/to/file

# Folder structure of macOS
man hier
```

## curl

```zsh
# Show only the response headers, follow redirects
curl -LI https://example.com
```

## diskutil

```zsh
diskutil list
diskutil listFilesystems
diskutil list disk1
diskutil info disk1s1

# Erase a disk
diskutil eraseDisk <filesystem> <name> /dev/<disk-identifier>
diskutil eraseDisk ExFAT "Untitled" /dev/diskX
diskutil eraseDisk free "Untitled" /dev/diskX       # no file system

# Disk identifier: only the disk part (disk1, disk2, ...) is needed, without the partition number (s1).

# Overwrite the disk with zeros (like "diskpart clean all" on Windows)
diskutil zeroDisk short diskX

# Unmount / eject
diskutil unmountDisk /dev/diskX
diskutil eject /dev/diskX
```

## Create a Bootable USB Drive from an ISO

Writes an ISO (e.g., a Linux distribution) to a USB drive with `dd`. **All data on the target disk is erased; double-check the disk number.**

1. Identify your USB drive (it will be something like `/dev/diskX`):

    ```zsh
    diskutil list
    ```

2. Unmount the USB drive (but don't eject it):

    ```zsh
    diskutil unmountDisk /dev/diskX
    ```

3. Copy the ISO to the drive:

    ```zsh
    sudo dd if=/path/to/your.iso of=/dev/rdiskX bs=1m status=progress
    ```

    * `if=`: input file (the ISO file).
    * `of=`: output file; `/dev/rdiskX` is the raw device of the USB drive, which is much faster than `/dev/diskX`.
    * `bs=1m`: 1 MB block size.
    * `status=progress`: shows the progress (macOS 13+; on older versions press `Ctrl+T`).

4. Flush all writes and eject the drive:

    ```zsh
    sync
    diskutil eject /dev/diskX
    ```

To create a macOS installer USB, see [MacOS](MacOS.md#bootable-usb-for-macos).
