# SSH

SSH (Secure Shell) is an encrypted protocol used to administer and communicate with servers.

## Connect and Copy Files

```bash
ssh <user>@<server>
ssh <user>@<server> -p <port>
ssh -i ~/.ssh/server1_ed25519 <user>@<server>

# Copy files (note: scp uses upper case -P for the port)
scp -P <port> ./file.zip <user>@<server>:/tmp/
scp -r ./folder <user>@<server>:/tmp/
scp <user>@<server>:/var/log/syslog ./            # download
```

```powershell
# Windows (OpenSSH client is built in)
scp -P <port> "$env:USERPROFILE\Desktop\file.zip" <user>@<server>:/tmp/
```

## How to Configure SSH Key-Based Authentication on a Linux Server

### Install the SSH Server

On Ubuntu, the SSH client is installed by default, but the server is not:

```bash
sudo apt update
sudo apt install openssh-server -y

sudo systemctl enable --now ssh
sudo systemctl status ssh

ss -tlnp | grep :22

sudo ufw allow ssh
sudo ufw status
```

### How SSH Keys Work

While there are several ways of logging into an SSH server, SSH keys provide an extremely secure way of logging in.

An SSH key pair consists of a **public key** and a **private key**:

* The **private key** stays on the client and must be kept absolutely secret. Anyone who obtains it can log into servers configured with the associated public key. As an additional precaution, the key can be encrypted on disk with a passphrase.
* The **public key** can be shared freely. It is added to the `~/.ssh/authorized_keys` file of the user account on the server.

When a client authenticates with SSH keys, the server checks whether the client possesses the private key (the client signs a challenge with it). If it does, a shell session is spawned or the requested command is executed.

### Step 1. Create an SSH Key Pair

Generate the key pair on your **local** computer with `ssh-keygen` (part of OpenSSH; available on Linux, macOS and Windows 10+):

```bash
# Ed25519 (recommended)
ssh-keygen -t ed25519 -C "key-name-or-email"

# Separate keys per server
ssh-keygen -t ed25519 -f ~/.ssh/server1_ed25519 -C "server1"

# RSA, if an old system doesn't support Ed25519
ssh-keygen -t rsa -b 4096 -C "key-name-or-email"
```

If a key already exists, `ssh-keygen` asks whether to overwrite it. Overwriting is irreversible: you can no longer authenticate with the previous key.

You are then prompted for an optional **passphrase** that encrypts the private key file on disk. If you set one, you have to provide it whenever the key is used (or load the key into `ssh-agent`).

By default, the keys are stored in `~/.ssh` (`%USERPROFILE%\.ssh` on Windows):

| File | Content |
|---|---|
| `id_ed25519` / `id_rsa` | Private key (keep it secret) |
| `id_ed25519.pub` / `id_rsa.pub` | Public key (copy it to servers) |

### Step 2. Copy the Public Key to the Server

#### ssh-copy-id

The simplest way is `ssh-copy-id` (Linux/macOS). It requires password-based SSH access to the server:

```bash
ssh-copy-id <user>@<server>
ssh-copy-id -i ~/.ssh/server1_ed25519.pub -p <port> <user>@<server>
```

It asks for the remote user's password and appends the public key to `~/.ssh/authorized_keys` on the server:

```text
Number of key(s) added: 1
```

#### Copy the Public Key Manually

Display the public key on your local computer:

```bash
cat ~/.ssh/id_ed25519.pub
```

```powershell
type $env:USERPROFILE\.ssh\id_ed25519.pub
```

It looks like this:

```text
ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAI.... key-name
```

Windows has no `ssh-copy-id`; this one-liner appends the key on the server:

```powershell
type $env:USERPROFILE\.ssh\id_ed25519.pub | ssh <user>@<server> "mkdir -p ~/.ssh && chmod 700 ~/.ssh && cat >> ~/.ssh/authorized_keys && chmod 600 ~/.ssh/authorized_keys"
```

Or log into the server (SSH with password, or the provider's web console) and add it by hand:

```bash
mkdir -p ~/.ssh
chmod 700 ~/.ssh
nano ~/.ssh/authorized_keys      # paste the public key on a new line at the bottom
chmod 600 ~/.ssh/authorized_keys
chown -R $USER:$USER ~/.ssh
```

### Step 3. Authenticate Using SSH Keys

```bash
ssh <user>@<server> -p <port>
```

You should be logged in without the account password (you may be asked for the key's passphrase).

### Step 4. Harden the SSH Server

If you can log in with your key, disable password authentication, so the server is no longer exposed to password brute-force attacks.

Before doing this, make sure key-based authentication works for an account with `sudo` privileges (or root). Keep the current session open and test from a second terminal, so you don't lock yourself out.

```bash
sudo nano /etc/ssh/sshd_config
```

```text
PasswordAuthentication no
KbdInteractiveAuthentication no
PermitRootLogin prohibit-password     # or "no" if you log in with a sudo user
#Port 22
Port <custom-port>                    # optional: change the SSH port
```

> On Ubuntu, files in `/etc/ssh/sshd_config.d/*.conf` (e.g., `50-cloud-init.conf` on cloud servers) are included first and can override `PasswordAuthentication`. Check them too.

When changing the port, open the new port in the firewall **before** restarting SSH:

```bash
sudo ufw allow <custom-port>/tcp
sudo sshd -t                     # test the configuration
sudo systemctl restart ssh
# after verifying the new port works:
sudo ufw delete allow 22/tcp
sudo ufw delete allow OpenSSH
```

> Ubuntu 22.10+ uses systemd socket activation (`ssh.socket`). If the port change has no effect, run `sudo systemctl daemon-reload && sudo systemctl restart ssh.socket`.

### SSH Config File (~/.ssh/config)

Store connection settings per host, then connect with `ssh server1`:

```text
Host server1
    HostName 192.168.1.10
    User ubuntu
    Port 22
    IdentityFile ~/.ssh/server1_ed25519

Host production
    HostName prod.example.com
    User deploy
    Port <custom-port>
    IdentityFile ~/.ssh/production_ed25519
```

```bash
ssh server1
scp ./file.zip production:/tmp/
```

### ssh-agent

`ssh-agent` keeps decrypted private keys in memory, so the passphrase is entered only once per session:

```bash
eval "$(ssh-agent -s)"           # start the agent (prints: Agent pid 2430)
ssh-add ~/.ssh/id_ed25519
ssh-add -l                       # list loaded keys
```

```powershell
# Windows (run as administrator once)
Get-Service ssh-agent | Set-Service -StartupType Automatic
Start-Service ssh-agent
ssh-add $env:USERPROFILE\.ssh\id_ed25519
```

#### macOS: Store the Passphrase in the Keychain

```bash
ssh-add --apple-use-keychain ~/.ssh/id_ed25519
```

And add to `~/.ssh/config`:

```text
Host *
    UseKeychain yes
    AddKeysToAgent yes
```

### Permissions

SSH refuses private keys that can be read by other users. Recommended permissions:

```bash
chmod 700 ~/.ssh
chmod 600 ~/.ssh/id_ed25519          # private key
chmod 644 ~/.ssh/id_ed25519.pub      # public key
chmod 600 ~/.ssh/authorized_keys
chmod 600 ~/.ssh/config

ls -ld ~/.ssh
ls -l ~/.ssh
```

| Item | Permission |
|---|---|
| Private key | `0600` (`-rw-------`) |
| `~/.ssh` directory | `0700` (`drwx------`) |
| `authorized_keys` | `0600` |

### References

* <https://www.digitalocean.com/community/tutorials/how-to-configure-ssh-key-based-authentication-on-a-linux-server>
* <https://man.openbsd.org/ssh_config>
