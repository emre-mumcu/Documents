# Install and Configure Samba

A Samba file server enables file sharing across different operating systems (Linux, Windows, macOS) over a network using the SMB protocol.

## Install

```bash
sudo apt update
sudo apt install samba
```

Check the installation:

```bash
whereis samba
# samba: /usr/sbin/samba /usr/lib/samba /etc/samba /usr/share/samba /usr/share/man/man7/samba.7.gz /usr/share/man/man8/samba.8.gz
```

## Create a Shared Directory

```bash
mkdir -p /home/<username>/sambashare/
```

## Configure the Share

The Samba configuration file is `/etc/samba/smb.conf`:

```bash
sudo nano /etc/samba/smb.conf
```

Add the following lines at the bottom of the file (save with `Ctrl+O`, exit with `Ctrl+X`):

```ini
[sambashare]
    comment = Samba on Ubuntu
    path = /home/<username>/sambashare
    read only = no
    browsable = yes
```

Test the configuration and restart Samba:

```bash
testparm
sudo systemctl restart smbd
```

Allow Samba traffic in the firewall:

```bash
sudo ufw allow samba
```

## Set Up User Accounts

Samba doesn't use the system account password, so set a Samba password for the user. The user must be an existing system account:

```bash
sudo smbpasswd -a <username>
```

## Connect to the Share

| OS | How |
|---|---|
| Ubuntu | Files → **Other Locations** → **Connect to Server**: `smb://<ip-address>/sambashare` |
| macOS | Finder → **Go > Connect to Server**: `smb://<ip-address>/sambashare` |
| Windows | File Explorer address bar: `\\<ip-address>\sambashare` |

## Sample: Guest Share Without Password

Everyone on the network can read and write this folder. Use only in trusted networks.

```bash
mkdir -p /home/<username>/Desktop/paylasim
chmod 777 /home/<username>/Desktop/paylasim
```

```ini
[Paylasim]
   path = /home/<username>/Desktop/paylasim
   browseable = yes
   writable = yes
   guest ok = yes
   create mask = 0777
   directory mask = 0777
   force user = <username>
```

> Windows 10/11 blocks insecure guest logons to SMB shares by default. Prefer a share with a Samba user account (`guest ok = no`).
