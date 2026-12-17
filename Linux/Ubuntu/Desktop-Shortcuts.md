# Create Desktop Shortcuts in Ubuntu

In Ubuntu 24.04 and later, GNOME handles desktop shortcuts differently than older versions: desktop icons are provided by the **Desktop Icons NG (DING)** extension, and launchers must be explicitly allowed.

The desktop icon feature must be enabled. You can manage it in **Settings > Ubuntu Desktop** or with GNOME Tweaks / Extensions:

```bash
sudo apt install gnome-tweaks gnome-shell-extension-manager
```

## Folder / File Shortcuts

Create a symbolic link with the terminal:

```bash
ln -s <target-path> ~/Desktop/
```

Or open the folder in the file manager (Nautilus), right-click and select **Open in Terminal**, then:

```bash
# Shortcut to the current directory
ln -s "$PWD" ~/Desktop/

# Shortcut to a file / folder inside the current directory
ln -s "$PWD/filename" ~/Desktop/
ln -s "$PWD/dirname" ~/Desktop/
```

## Application Shortcuts

Many applications already come with `.desktop` files. They are located in:

* System-wide: `/usr/share/applications/` (Snap: `/var/lib/snapd/desktop/applications/`, Flatpak: `/var/lib/flatpak/exports/share/applications/`)
* User-specific: `~/.local/share/applications/`

1. Copy the application's `.desktop` file to the desktop:

    ```bash
    cp /usr/share/applications/firefox.desktop ~/Desktop/
    chmod +x ~/Desktop/firefox.desktop
    ```

2. Right-click the shortcut on the desktop and select **Allow Launching**.

## Create a .desktop File Manually

The `.desktop` file format is the standard for launching GUI apps.

```bash
nano ~/Desktop/my-application.desktop
```

```ini
[Desktop Entry]
Version=1.0
Name=My Application
Comment=Description of the app
Exec=/path/to/your/application
Icon=/path/to/icon.png
Terminal=false
Type=Application
Categories=Utility;
```

Save and make the file executable:

```bash
chmod +x ~/Desktop/my-application.desktop
```

Double-click it and choose **Trust and Launch** / **Allow Launching** if prompted.

To show the application in the **launcher (app grid)** instead of on the desktop, save the file in `~/.local/share/applications/`. This is also how AppImages are integrated:

```bash
nano ~/.local/share/applications/example.desktop
```

```ini
[Desktop Entry]
Name=Example App
Exec=/home/<username>/Applications/example.AppImage
Icon=/home/<username>/Applications/example-icon.png
Type=Application
Categories=Utility;
```

```bash
update-desktop-database ~/.local/share/applications
```

## Find the Exec Command and Icon of an Installed App

Find the existing launcher (e.g., Chromium):

```bash
grep -il chromium /usr/share/applications/*.desktop
grep -E "^(Exec|Icon)=" /usr/share/applications/chromium-browser.desktop
# Exec=chromium-browser %U
# Icon=chromium-browser
```

Or find the executable:

```bash
which chromium-browser
# /usr/bin/chromium-browser
```

Use it in your `.desktop` file:

```ini
Exec=chromium-browser
# or the full path:
Exec=/usr/bin/chromium-browser

# Icon: a theme icon name, or the full path to an image
Icon=chromium-browser
Icon=/home/<username>/Pictures/chromium.png
```

## References

* <https://askubuntu.com/questions/1232612/how-to-make-a-desktop-shortcut-on-ubuntu-20-04>
* <https://specifications.freedesktop.org/desktop-entry/latest/>
