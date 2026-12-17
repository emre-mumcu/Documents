# Create Bootable Windows PE Media

Windows PE (WinPE) is a small operating system used to install, deploy and repair Windows (e.g., [repairing the boot loader](Bootloader.md)).

## 1. Install the Windows ADK and the WinPE Add-on

1. Download the [Windows ADK](https://learn.microsoft.com/en-us/windows-hardware/get-started/adk-install) and the **Windows PE add-on** for your Windows version.
2. Run the ADK installer (`adksetup.exe`) and select **Deployment Tools**.
3. Run `adkwinpesetup.exe` to install the Windows PE add-on.
4. Start **Deployment and Imaging Tools Environment** as administrator. All following commands run in this environment.

## 2. Stage the WinPE Files

`copype` creates the working folder (`C:\WinPE`); it must not exist yet:

```cmd
copype amd64 C:\WinPE
```

## 3. (Optional) Customize the WinPE Image

Mount the image to add files (disk utilities, drivers, scripts):

```cmd
dism /Mount-Image /ImageFile:"C:\WinPE\media\sources\boot.wim" /Index:1 /MountDir:"C:\WinPE\mount"
```

Copy your files into `C:\WinPE\mount` (or add drivers with `dism /Image:"C:\WinPE\mount" /Add-Driver /Driver:"C:\Drivers" /Recurse`), then commit the changes and unmount:

```cmd
dism /Unmount-Image /MountDir:"C:\WinPE\mount" /Commit
```

## 4. Create the Media

**a. Bootable USB drive** (`P:` = USB drive letter; the drive is formatted and all data is erased):

```cmd
MakeWinPEMedia /UFD C:\WinPE P:
```

**b. ISO image** (for virtual machines or to burn to a DVD):

```cmd
MakeWinPEMedia /ISO C:\WinPE C:\WinPE_amd64.iso
```

After customizing the image again (step 3), re-run step 4.

## Prepare the USB Drive Manually (Optional)

`MakeWinPEMedia /UFD` formats the drive itself, so this is usually not necessary. To prepare it manually (FAT32 is required for UEFI boot; WinPE must be smaller than 4 GB per file):

```cmd
diskpart
list disk
select disk 1
clean
create partition primary
format fs=fat32 quick label="WinPE"
active
assign letter=P
exit
```

**Double-check the disk number:** `clean` erases the selected disk.

## References

* <https://learn.microsoft.com/en-us/windows-hardware/manufacture/desktop/winpe-create-usb-bootable-drive>
