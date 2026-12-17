# MacOS Tips & Tricks

Terminal commands are in [Commands](Commands.md), shell configuration and `PATH` in [Zshell](Zsh.md), package installation in [Homebrew](Homebrew.md).

> `~` (tilde) is the user's home directory: `~` = `$HOME` = `/Users/<username>`.

## MacOS Recovery (Intel Macs)

* **Command-R**: Recovery offers the current version of the most recently installed macOS.
* **Option-Command-R**: Recovery might offer the latest macOS that is compatible with your Mac.
* **Shift-Option-Command-R**: Recovery might offer the macOS that came with your Mac, or the closest version still available.

On **Apple silicon** Macs, press and hold the power button until **Loading startup options** appears, then select **Options**.

See also [Startup and Boot Menu Keys](../Hardware/Boot-Menu-Keys.md).

## Auto Power On (MacBook)

```zsh
# Disable auto power on when the lid is opened or the power cable is connected
sudo nvram AutoBoot=%00

# Enable auto power on (default)
sudo nvram AutoBoot=%03
```

On Apple silicon Macs with macOS Sequoia or later, use `sudo nvram BootPreference=%00` (lid and power), `%01` (lid only) or `%02` (power only); `sudo nvram -d BootPreference` restores the default.

## Bootable USB for MacOS

Download the installer from the App Store, then (replace the installer name and the volume name of the USB drive):

```zsh
# Replace "Tahoe" with the name of the downloaded installer
sudo /Applications/Install\ macOS\ Tahoe.app/Contents/Resources/createinstallmedia --volume /Volumes/MyVolume
```

## Keyboard Shortcuts

| Action | Shortcut |
|---|---|
| Screen capture | `Cmd + Shift + 3` (screen) / `4` (area) / `4` then `Space` (window) / `5` (toolbar) |
| Spotlight | `Cmd + Space` |
| Emoji keyboard | `Ctrl + Cmd + Space` (or `fn` / 🌐) |
| Close application | `Cmd + Q` |
| Force quit menu | `Cmd + Option + Esc` |
| Reopen closed browser tab | `Cmd + Shift + T` |
| Quick Look preview of a file | `Space` |
| Show a file in Finder | `Cmd + click` (e.g., on a file in an app's title bar or in Spotlight results) |

## Use Function Keys (F1-F12)

**System Settings > Keyboard > Keyboard Shortcuts > Function Keys**: enable **Use F1, F2, etc. keys as standard function keys** (the special functions like sound and brightness then require the `fn` key).

## Disable AutoCorrect

**System Settings > Keyboard > Text Input**, click **Edit** next to the input source and disable:

* Correct spelling automatically
* Capitalize words automatically
* Show inline predictive text
* Use smart quotes and dashes

### Disable Spelling in the Notes App

Open Notes and select **Edit > Spelling and Grammar**, then uncheck:

* Check Spelling While Typing
* Check Grammar With Spelling

## Tips

* **Preview** can redact sensitive data from PDFs (**Tools > Redact**).
* **Preview** and **Photos** can copy text from images (Live Text) and translate it.
* In **Photos**, you can lift and copy the subject of an image (right-click > **Copy Subject**).

## Clear Caches

To manually clear application caches:

1. Open Finder, select **Go > Go to Folder** (`Cmd + Shift + G`).
2. Type `~/Library/Caches` and click **Go**.
3. Open each app's folder, select the files inside, and move them to the Trash. Empty the Trash.

Sandboxed App Store apps keep their data and caches in `~/Library/Containers/<bundle-id>` (e.g., `~/Library/Containers/com.unsplash.Wallpapers`).

## HTTPie Backup

To back up and restore HTTPie (desktop) collections, copy this folder:

```zsh
~/Library/Application\ Support/HTTPie
```

## Add Visual Studio Code to PATH

In VS Code, open the Command Palette (`Cmd + Shift + P`) and run **Shell Command: Install 'code' command in PATH**. Or add it manually to `~/.zprofile`:

```zsh
export PATH="/Applications/Visual Studio Code.app/Contents/Resources/app/bin:$PATH"
```

```zsh
source ~/.zprofile
```

Adding folders to `PATH` and checking the active shell: see [Zshell](Zsh.md).

## Avoid Dot-Slash (./) When Running Scripts

Scripts in the current directory must be started with `./script.sh` because the current directory is not in `PATH`. Adding `.` to `PATH` (`export PATH=.:$PATH`) removes the need for `./`, but it is a security risk (a malicious file named like a common command could be executed). Prefer putting your scripts into a folder that is in `PATH` (e.g., `~/.local/bin` or `~/Scripts`).

* <https://www.linfo.org/dot_slash.html>

## Customize the Shell Prompt

See [Zshell](Zsh.md#customize-the-shell-prompt).
