# Applications

Useful desktop applications for Ubuntu and how they are installed.

| Application | Install |
|---|---|
| [Audacity](https://github.com/audacity/audacity/releases) | AppImage / Flatpak |
| Beekeeper Studio | `.deb` / Snap |
| Blender | Snap / Flatpak |
| Bruno | `.deb` / Snap |
| ColorWall | Flatpak |
| DBeaver | `.deb` / Snap |
| draw.io | `.deb` / Snap |
| FFmpeg | `sudo apt install ffmpeg` |
| [FreeCAD](https://github.com/FreeCAD/FreeCAD) | `sudo apt install freecad` / AppImage |
| GNU Image Manipulation Program (GIMP) | AppImage / Flatpak |
| Google Chrome | `.deb` (see below) |
| htop | `sudo apt install htop` |
| Krita | AppImage / Flatpak |
| LibreOffice | preinstalled / `sudo apt install libreoffice` |
| Okular | `sudo apt install okular` |
| Opera | `.deb` |
| Postman | Snap |
| Shotcut | AppImage / Snap |
| Shotwell | `sudo apt install shotwell` |
| Steam | `sudo apt install steam-installer` |
| VLC | `sudo apt install vlc` |
| Visual Studio Code | see [VSCode](VSCode.md) |

## APT Packages

```bash
sudo apt install gparted curl git ffmpeg
sudo apt install gnome-tweaks            # GNOME Tweaks (fonts, themes, extensions)
sudo apt install breeze-cursor-theme     # see Cursor-Themes.md
```

## Google Chrome

```bash
wget https://dl.google.com/linux/direct/google-chrome-stable_current_amd64.deb
sudo apt install ./google-chrome-stable_current_amd64.deb
```

`apt install ./file.deb` resolves dependencies, unlike `dpkg -i`. The package adds Google's repository, so Chrome is updated with `apt upgrade`.

## AppImage Files

AppImage files don't need installation like `.deb` or Snap packages. They are portable executables that run once you give them execute permission:

```bash
chmod +x example.AppImage
./example.AppImage
```

> On Ubuntu 22.04+ AppImages need FUSE 2: `sudo apt install libfuse2t64` (24.04 and later) or `libfuse2` (22.04).

To show an AppImage in the application launcher, create a `.desktop` file (see [Create Desktop Shortcut](Desktop-Shortcuts.md)).

## Where to Put Your Own Programs and Scripts

| Folder | Use |
|---|---|
| `/usr/local/bin` | Programs you install yourself, for all users (recommended) |
| `~/.local/bin` | Programs only for your user |
| `/usr/bin` | Managed by the package manager; don't put files here manually |
| `/bin` | Basic system commands |

A program in a folder that is not in `PATH` can't be run from everywhere without the full path. If `~/.local/bin` doesn't exist, create it; Ubuntu's `~/.profile` adds it to `PATH` at the next login. Or add it manually to `~/.bashrc`:

```bash
mkdir -p ~/.local/bin
echo 'export PATH="$HOME/.local/bin:$PATH"' >> ~/.bashrc
source ~/.bashrc
```
