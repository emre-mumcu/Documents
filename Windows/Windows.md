# Windows

Related: [Windows 11 Tweaks](Windows-11-Tweaks.md), [Powercfg](Powercfg.md), [WinGet](WinGet.md), [WSL](WSL.md), [PowerShell Scripts](PowerShell-Scripts.md).

## Create a Restricted Local User

Creates a local account `Visitor` that belongs only to the **Guests** group (no administrator or standard user rights). Run as administrator:

```cmd
net user Visitor /add /active:yes
net user Visitor *                         & rem prompts for the password
net localgroup users Visitor /delete
net localgroup guests Visitor /add
```

> The built-in `Guest` account can't be enabled on Windows 10/11; a regular account in the Guests group is the replacement.

## XCOPY Command Reference

Run the command prompt as administrator. `robocopy` is the modern, more robust alternative (see below).

### 1. Copy Folders, Subfolders and Contents

```cmd
xcopy D:\Source\* E:\Target\ /E /H /C /I
```

* `/E`: copy subdirectories, including empty ones.
* `/H`: copy files with hidden and system attributes.
* `/C`: continue copying even if an error occurs.
* `/I`: if the destination does not exist and more than one file is copied, assume that the destination is a folder.

### 2. Copy the Folder Structure Without Files

```cmd
xcopy Source Destination /T /E
```

* `/T`: copy the subdirectory structure, but not the files.
* `/E`: include empty subdirectories.

### 3. Copy with NTFS Permissions

```cmd
xcopy Source Destination /O /X /E /H /K
```

* `/E`: copy folders and subfolders, including empty ones.
* `/H`: copy hidden and system files.
* `/K`: copy attributes (xcopy normally resets read-only attributes).
* `/O`: copy file ownership and ACL information.
* `/X`: copy file audit settings (implies `/O`).

### robocopy

```cmd
rem Copy everything including empty folders, with retries
robocopy D:\Source E:\Target /E /R:2 /W:5

rem Mirror (also DELETES files in the target that don't exist in the source)
robocopy D:\Source E:\Target /MIR

rem Copy with security (NTFS permissions), owner and auditing info
robocopy D:\Source E:\Target /E /COPYALL /DCOPY:DAT
```

## Windows Sandbox

Windows Sandbox (Windows 10/11 Pro, Enterprise, Education) is a disposable, isolated desktop. Enable it with:

```powershell
Enable-WindowsOptionalFeature -FeatureName "Containers-DisposableClientVM" -All -Online
```

A `.wsb` configuration file starts the sandbox with custom settings (memory, mapped folders, a logon command). Sample files in this repository:

* [software-setup.wsb](../Files/sandbox/software-setup.wsb): 16 GB RAM, clipboard disabled, maps the host folder `D:\Sandbox` read-only to `C:\Sandbox` and runs `kurulum.cmd` at logon.
* [kurulum.cmd](../Files/sandbox/kurulum.cmd): silently installs the installers placed in `C:\Sandbox` (e.g., Google Chrome MSI) inside the sandbox.

Double-click the `.wsb` file to start the sandbox.

## References

* <https://ss64.com/nt/xcopy.html>
* <https://learn.microsoft.com/en-us/windows-server/administration/windows-commands/robocopy>
* <https://learn.microsoft.com/en-us/windows/security/application-security/application-isolation/windows-sandbox/windows-sandbox-configure-using-wsb-file>
