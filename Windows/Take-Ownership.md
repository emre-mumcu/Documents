# Take Ownership of Files and Folders (takeown / icacls)

Use when a file or folder can't be opened or deleted because it belongs to another user (e.g., a `.Trash-1000` folder created by Linux on a USB/NTFS drive, or folders copied from another Windows installation).

Run in an **elevated** Command Prompt:

```cmd
rem Take ownership recursively (/r), answer "yes" to prompts (/d y)
takeown /f E:\.Trash-1000 /r /d y

rem Grant full control (F) to the current user, recursively (/t)
icacls E:\.Trash-1000 /grant %username%:F /t

rem Delete the folder
rd /s /q E:\.Trash-1000
```

In PowerShell, use `$env:USERNAME` instead of `%username%`:

```powershell
icacls E:\.Trash-1000 /grant "${env:USERNAME}:F" /t
```

Other useful `icacls` commands:

```cmd
rem Show permissions
icacls C:\path\folder

rem Reset permissions to inherited defaults
icacls C:\path\folder /reset /t

rem Set the owner
icacls C:\path\folder /setowner %username% /t
```
