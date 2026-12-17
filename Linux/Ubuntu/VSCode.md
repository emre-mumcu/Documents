# VS Code on Ubuntu

General VS Code settings, shortcuts and extension export/import: see [VSCode](../../Tools/VSCode.md).

## Install

```bash
# .deb package (adds Microsoft's apt repository for updates)
wget -O code.deb "https://code.visualstudio.com/sha/download?build=stable&os=linux-deb-x64"
sudo apt install ./code.deb

# or Snap
sudo snap install code --classic
```

## OS Keyring Warning

```text
You're running in a GNOME environment but the OS keyring is not available for encryption.
Ensure you have gnome-keyring or another libsecret compatible implementation installed and running.
```

Install the required packages:

```bash
sudo apt install gnome-keyring libsecret-1-0
```

Start the `gnome-keyring` daemon in your session:

```bash
eval $(/usr/bin/gnome-keyring-daemon --start --components=secrets)
```

Enable automatic startup, so you don't have to run it every time. Check whether `gnome-keyring-daemon` is listed in the autostart folder, and copy it to your user's autostart folder if needed:

```bash
ls /etc/xdg/autostart/gnome-keyring*.desktop
mkdir -p ~/.config/autostart
cp /etc/xdg/autostart/gnome-keyring-secrets.desktop ~/.config/autostart/
```

Optional PAM integration: to unlock the keyring automatically with your login password, the following lines must be present in the PAM configuration of your login manager (e.g., `/etc/pam.d/gdm-password`; Ubuntu adds them by default):

```text
auth     optional pam_gnome_keyring.so
session  optional pam_gnome_keyring.so auto_start
```

Alternatively, start VS Code with a different password store: `code --password-store="gnome-libsecret"` (or `basic`, which is not encrypted).

## Reset VS Code

Make sure VS Code is fully closed, then remove:

```bash
# User settings and configuration
rm -rf ~/.config/Code
rm -rf ~/.config/Code\ -\ OSS     # only for the VS Code OSS version

# Extensions
rm -rf ~/.vscode
rm -rf ~/.vscode-oss              # only for the OSS version

# Cached data
rm -rf ~/.cache/Code
rm -rf ~/.cache/Code\ -\ OSS
```

If you logged in with Settings Sync (Microsoft or GitHub), also remove the stored credentials from the GNOME Keyring (see [Secret Tool](Secret-Tool.md)):

```bash
secret-tool clear service vscode
```
