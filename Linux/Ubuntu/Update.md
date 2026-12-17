# Ubuntu Update Commands

## update

Refreshes the local package index (metadata) with the latest information about packages and versions from the repositories.

It does not install or upgrade any software; it does NOT change the system.

```bash
sudo apt update
apt list --upgradable     # preview available updates
```

## upgrade

Upgrades all installed packages to the latest versions, but only if no packages need to be removed. (Since Ubuntu 16.04, `apt upgrade` may install new dependencies, but never removes packages.)

If a newer version requires removing packages, `apt upgrade` keeps it back to avoid breaking anything. It changes the system safely.

```bash
sudo apt upgrade
```

## full-upgrade

Like `upgrade`, but it can also remove packages to complete the upgrade (same as `apt-get dist-upgrade`). It changes the system more aggressively.

```bash
sudo apt full-upgrade
```

## update && upgrade

```bash
sudo apt update && sudo apt upgrade -y
```

## Clean Up

```bash
sudo apt autoremove      # remove unused dependencies
sudo apt clean           # clear the downloaded package cache
```

## Snap and Flatpak

```bash
sudo snap refresh
flatpak update
```

## do-release-upgrade

Upgrades to the next Ubuntu release (e.g., 24.04 → 26.04). Use it only if you intend to upgrade the distribution version; back up first.

Check your current version:

```bash
lsb_release -a
```

Upgrade:

```bash
sudo apt update && sudo apt full-upgrade
sudo do-release-upgrade
```
