# WinGet

WinGet is a command line tool that enables users to discover, install, upgrade, remove and configure applications on Windows 10, Windows 11, and Windows Server 2025. It is the client interface to the Windows Package Manager service.

WinGet is available on Windows 11, modern versions of Windows 10, and Windows Server 2025 as part of the **App Installer**. The App Installer is a system component delivered and updated by the Microsoft Store on Windows desktop versions, and via updates on Windows Server 2025.

When running WinGet in an administrator command prompt, you will not see elevation prompts if the application requires them. Always use caution when running your command prompt as an administrator, and only install applications you trust.

## Use WinGet

One of the most common scenarios is to search for and install a favorite tool. Search with `winget search <appname>`; once you have confirmed the tool is available, install it with `winget install <appname>`. WinGet launches the installer and installs the application.

```powershell
# Search
winget search Chrome
winget search --id Google.Chrome --exact

# Install
winget install --id Google.Chrome --exact --source winget
winget install -e --id Git.Git
winget install -e --id Microsoft.PowerToys

# Download the installer only
winget download --id Git.Git --exact --source winget

# Installed packages, upgrades
winget list
winget upgrade
winget upgrade --all
winget upgrade --id Git.Git

# Uninstall
winget uninstall --id Google.Chrome
```

* `-e`, `--exact`: uses the exact string in the query, including case sensitivity.
* `--id`: limits the query to the ID of the application.
* `-s`, `--source winget`: uses the community repository only (not the Microsoft Store source).

## Export / Import Installed Packages

```powershell
winget export -o packages.json
winget import -i packages.json --accept-package-agreements --accept-source-agreements
```

## Commands

| Command | Description |
| --- | --- |
| info | Displays metadata about the system (version numbers, architecture, log location, etc.). Helpful for troubleshooting. |
| install | Installs the specified application. |
| show | Displays details for the specified application. |
| source | Adds, removes, and updates the repositories accessed by WinGet. |
| search | Searches for an application. |
| list | Displays installed packages. |
| upgrade | Upgrades the given package. |
| uninstall | Uninstalls the given package. |
| hash | Generates the SHA256 hash for an installer. |
| validate | Validates a manifest file for submission to the Windows Package Manager repository. |
| settings | Opens the settings. |
| features | Shows the status of experimental features. |
| export | Exports a list of the installed packages. |
| import | Installs all the packages in a file. |
| pin | Manages package pins (prevents upgrades). |
| configure | Configures the system into a desired state. |
| download | Downloads the specified application's installer. |

```powershell
winget --info
winget --version
```

## References

* <https://learn.microsoft.com/en-us/windows/package-manager/winget/>
