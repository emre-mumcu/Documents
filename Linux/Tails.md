# Install Tails on a USB Stick (Linux)

Download the Tails USB image (`tails-amd64-<version>.img`) from <https://tails.net/install/> and verify it as described there.

## Install Tails Using dd

1. Make sure that the USB stick on which you want to install Tails is **unplugged**, then list the storage devices:

    ```bash
    ls -1 /dev/sd?
    # or
    lsblk -d -o NAME,SIZE,MODEL
    ```

    For example:

    ```text
    /dev/sda
    ```

2. Plug in the USB stick and run the same command again. The USB stick appears as a new device:

    ```text
    /dev/sda
    /dev/sdb
    ```

    In this example, the device name of the USB stick is `/dev/sdb`. Yours might be different (NVMe disks are named `/dev/nvme0n1`).

3. Copy the downloaded image to the USB stick. **All data on the target device is erased; double-check the device name.**

    ```bash
    sudo dd if=/path/to/tails.img of=/dev/sdb bs=16M oflag=direct status=progress
    sync
    ```

    `dd` needs root permissions; without `sudo` you get a *Permission denied* error.

## Install Tails Using GNOME Disks

If you are using the GNOME desktop environment, GNOME Disks is installed by default. Otherwise, install the `gnome-disk-utility` package.

1. Start **GNOME Disks** (also called **Disks**).
2. Plug in the USB stick on which you want to install Tails. A new drive appears in the left pane; click on it.
3. Click the **Drive Options** (⋮) button in the title bar and choose **Restore Disk Image**.
4. In the **Restore Disk Image** dialog, click the file selector button and choose the USB image you downloaded.
5. Click **Start Restoring** and confirm with **Restore**.

On Windows and macOS use [balenaEtcher](https://etcher.balena.io/) (see also [MacOS Commands](../MacOS/Commands.md) for `dd` on macOS).
