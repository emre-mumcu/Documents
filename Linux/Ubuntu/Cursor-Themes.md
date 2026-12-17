# Mouse Cursor Themes

Cursor themes from other desktops can be used on Ubuntu (GNOME):

* Linux Mint cursors: <https://github.com/linuxmint/mint-cursor-themes>
* KDE Breeze cursors: <https://github.com/KDE/breeze>

## Install

Breeze is available as a package:

```bash
sudo apt install breeze-cursor-theme
```

Manually downloaded themes (folders containing a `cursors` subfolder):

```bash
# System-wide
sudo cp -r <cursor-theme-folder> /usr/share/icons/

# Single user
mkdir -p ~/.icons
cp -r mint-x-cursors ~/.icons/
```

## Apply

Select the cursor in **GNOME Tweaks > Appearance > Cursor** (`sudo apt install gnome-tweaks`), or:

```bash
gsettings set org.gnome.desktop.interface cursor-theme 'Breeze_Light'
gsettings set org.gnome.desktop.interface cursor-size 24
```
