# Windows 11 Tweaks

> Back up the registry key (right-click > **Export**) before changing it. All settings below apply to the current user, except where noted.

## Restore the Classic Right-Click Menu

The Windows 11 context menu hides many entries under **Show more options** (`Shift+F10`, or `Shift` + right-click). The following registry key brings back the full Windows 10 menu. The default value of `InprocServer32` must be an **empty string**, not "value not set".

```powershell
# Enable the classic menu
reg add "HKCU\Software\Classes\CLSID\{86ca1aa0-34aa-4e8b-a509-50c905bae2a2}\InprocServer32" /ve /d "" /f

# Go back to the Windows 11 menu
reg delete "HKCU\Software\Classes\CLSID\{86ca1aa0-34aa-4e8b-a509-50c905bae2a2}" /f

# Restart Explorer to apply the change
taskkill /f /im explorer.exe
start explorer.exe
```

> In Windows PowerShell 5.1 an empty `""` argument is not passed to native programs. Run the first command in Command Prompt (`cmd`) or PowerShell 7.3+, or use the `.reg` file.

The same as a `.reg` file (double-click it, then restart Explorer):

```reg
Windows Registry Editor Version 5.00

[HKEY_CURRENT_USER\Software\Classes\CLSID\{86ca1aa0-34aa-4e8b-a509-50c905bae2a2}\InprocServer32]
@=""
```

To undo it:

```reg
Windows Registry Editor Version 5.00

[-HKEY_CURRENT_USER\Software\Classes\CLSID\{86ca1aa0-34aa-4e8b-a509-50c905bae2a2}]
```

## Visual Studio Code Context Menu

The easiest way is to select the **Add "Open with Code" action** options in the VS Code installer. To add the entries manually, save the following content as a `.reg` file and double-click it (requires administrator rights, applies to all users):

```reg
Windows Registry Editor Version 5.00

; File right click
[HKEY_CLASSES_ROOT\*\shell\OpenWithVSCode]
@="Open with VSCode"
"Icon"="C:\\Program Files\\Microsoft VS Code\\Code.exe"

[HKEY_CLASSES_ROOT\*\shell\OpenWithVSCode\command]
@="\"C:\\Program Files\\Microsoft VS Code\\Code.exe\" \"%1\""

; Folder right click
[HKEY_CLASSES_ROOT\Directory\shell\OpenWithVSCode]
@="Open with VSCode"
"Icon"="C:\\Program Files\\Microsoft VS Code\\Code.exe"

[HKEY_CLASSES_ROOT\Directory\shell\OpenWithVSCode\command]
@="\"C:\\Program Files\\Microsoft VS Code\\Code.exe\" \"%1\""

; Right click on the background of an open folder
[HKEY_CLASSES_ROOT\Directory\Background\shell\OpenWithVSCode]
@="Open with VSCode"
"Icon"="C:\\Program Files\\Microsoft VS Code\\Code.exe"

[HKEY_CLASSES_ROOT\Directory\Background\shell\OpenWithVSCode\command]
@="\"C:\\Program Files\\Microsoft VS Code\\Code.exe\" \"%V\""
```

The path is for a system-wide installation. The user installer installs VS Code to `%LOCALAPPDATA%\Programs\Microsoft VS Code\Code.exe`. In `.reg` files comments start with `;`.

> Entries added through the registry are shown only under **Show more options**. The new Windows 11 menu lists only entries that an application registers with its own `IExplorerCommand` handler and package identity; a registry value alone can't add them. To see them directly, restore the classic menu as described above.

To remove the entries:

```reg
Windows Registry Editor Version 5.00

[-HKEY_CLASSES_ROOT\*\shell\OpenWithVSCode]
[-HKEY_CLASSES_ROOT\Directory\shell\OpenWithVSCode]
[-HKEY_CLASSES_ROOT\Directory\Background\shell\OpenWithVSCode]
```

## Disable Web (Bing) Results in Start Menu Search

Shows only local results (apps, files, settings) in the Start menu search. Save as `DisableWebSearch.reg`, double-click it and restart the computer:

```reg
Windows Registry Editor Version 5.00

[HKEY_CURRENT_USER\Software\Policies\Microsoft\Windows\Explorer]
"DisableSearchBoxSuggestions"=dword:00000001
```

To re-enable web results, delete only this value; other policies may be stored in the same key:

```reg
Windows Registry Editor Version 5.00

[HKEY_CURRENT_USER\Software\Policies\Microsoft\Windows\Explorer]
"DisableSearchBoxSuggestions"=-
```

## Useful Run (Win+R) Commands

| Command | Opens |
|---|---|
| `shell:startup` | Startup folder of the current user |
| `shell:common startup` | Startup folder of all users |
| `shell:appsfolder` | All installed apps |
| `shell:sendto` | "Send to" menu folder |
| `msinfo32` | System Information |
| `appwiz.cpl` | Programs and Features |
| `sysdm.cpl` | System Properties (environment variables) |
| `ncpa.cpl` | Network Connections |
| `services.msc` | Services |
| `devmgmt.msc` | Device Manager |
| `diskmgmt.msc` | Disk Management |
| `eventvwr.msc` | Event Viewer |
| `regedit` | Registry Editor |
| `%temp%` | Temporary files of the current user |

Power settings (`powercfg`): see [Powercfg](Powercfg.md).
