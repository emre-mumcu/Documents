# Git Credential Manager

Git Credential Manager (GCM) is a tool that securely stores and manages credentials (usernames, passwords, or access tokens) used to authenticate with remote Git repositories, especially those hosted on GitHub, GitLab, Azure DevOps, and Bitbucket.

When you run `git clone`, `git pull` or `git push` against a remote repository over HTTPS, Git may require authentication. GCM helps by:

* Storing your credentials securely (Windows Credential Manager, macOS Keychain, or Linux Secret Service).
* Reusing credentials so you don't have to enter them every time.
* Supporting modern authentication methods like OAuth (browser login) and personal access tokens (PAT), which are required by most Git hosting services instead of username/password authentication.

GCM is bundled with **Git for Windows**. On macOS and Linux it must be installed separately.

## Credential Helpers

| `credential.helper` | Storage | Notes |
|---|---|---|
| `manager` | OS secure store via GCM | Recommended (`manager-core` is the old name, now an alias). |
| `wincred` | Windows Credential Manager | Legacy helper of Git for Windows. |
| `osxkeychain` | macOS Keychain | Default of Git on macOS. |
| `libsecret` | GNOME Keyring / KWallet (Linux) | Must be built from Git's `contrib` folder. |
| `cache` | Memory (temporary) | `cache --timeout=3600` (seconds). |
| `store` | Plain text file `~/.git-credentials` | **Not secure**, avoid. |

## Check Which Credential Helper Is Used

```bash
git config --show-origin --get-all credential.helper

# All levels (system + global + local)
git config --list --show-origin | grep credential.helper        # bash
git config --list --show-origin | findstr credential.helper     # Windows
```

## Set the Credential Helper

```bash
git config --global credential.helper manager

# Replace an existing value
git config --global --replace-all credential.helper manager
```

If you get `warning: credential.helper has multiple values`, remove all values and set one again:

```bash
git config --global --unset-all credential.helper
git config --local --unset-all credential.helper
sudo git config --system --unset-all credential.helper   # rarely needed
git config --global credential.helper manager
```

## Linux

### Option 1: Git Credential Manager

Download the latest `.deb` / `.tar.gz` package from [GCM releases](https://github.com/git-ecosystem/git-credential-manager/releases):

```bash
sudo dpkg -i gcm-linux_amd64.<version>.deb
git-credential-manager --version
git-credential-manager configure          # sets credential.helper=manager

# GCM needs a credential store on Linux; use the GNOME keyring (libsecret):
git config --global credential.credentialStore secretservice
# or per shell: export GCM_CREDENTIAL_STORE=secretservice
```

Other stores: `gpg` (with `pass`), `cache`, `plaintext` (not recommended). Without a store you get `fatal: No credential store has been selected.`

### Option 2: Git's Built-in Cache

To avoid retyping credentials temporarily:

```bash
git config --global credential.helper cache
git config --global credential.helper 'cache --timeout=3600'   # 1 hour
git credential-cache exit                                       # clear the cache
```

### Option 3: libsecret Helper (GNOME / Ubuntu)

Stores credentials in the GNOME Keyring. The helper must be built (the `make` tool and a compiler come with `build-essential`):

```bash
sudo apt update
sudo apt install libsecret-1-0 libsecret-1-dev build-essential git
cd /usr/share/doc/git/contrib/credential/libsecret
sudo make
git config --global credential.helper /usr/share/doc/git/contrib/credential/libsecret/git-credential-libsecret
git config --global credential.helper   # verify
```

> GCM and libsecret are different tools. With the libsecret helper, don't use `git credential-manager ...` commands; credentials are stored automatically on the first successful Git operation. Stored entries can be viewed with Seahorse ("Passwords and Keys") or `secret-tool` (see [Secret Tool](../Linux/Ubuntu/Secret-Tool.md)).

## Get, Store and Erase Credentials

`git credential fill|approve|reject` works with any configured helper. `git credential-manager get|store|erase` talks to GCM directly. The words `get`/`store`/`erase` are actions here, not the `store` helper.

```bash
# Get existing credentials
printf "protocol=https\nhost=github.com\n" | git credential fill
printf "protocol=https\nhost=github.com\n" | git credential-manager get

# Store credentials manually (use a token, not your password)
printf "protocol=https\nhost=github.com\nusername=<USER>\npassword=<TOKEN>\n" | git credential-manager store

# Erase saved credentials
printf "protocol=https\nhost=github.com\n" | git credential-manager erase
printf "protocol=https\nhost=github.com\n" | git credential reject
```

PowerShell:

```powershell
"protocol=https`nhost=github.com`n" | git credential fill
"protocol=https`nhost=github.com`nusername=<USER>`npassword=<TOKEN>`n" | git credential-manager store
"protocol=https`nhost=github.com`n" | git credential-manager erase
```

> Typing a token on the command line leaves it in the shell history. Prefer letting Git prompt you, or use `gh auth login`.

## Remove Credentials

### Windows Credential Manager

1. Open **Control Panel > User Accounts > Credential Manager** (or run `control /name Microsoft.CredentialManager`).
2. Under **Windows Credentials** (Generic Credentials), find the entries for `git:https://github.com`.
3. Click the entry and select **Remove**.

```powershell
cmdkey /list | findstr git
cmdkey /delete:git:https://github.com
```

### macOS Keychain

Via Keychain Access: open **Keychain Access**, search for `github.com`, find the "Internet password" entry and edit or delete it.

Via the command line:

```bash
git credential-osxkeychain erase
host=github.com
protocol=https
# [Press Return twice]
```

If successful, nothing is printed. Clone a private repository to test: if you are prompted for a password, the entry was deleted.

## Personal Access Tokens (GitHub)

Personal access tokens (PAT) are an alternative to passwords for authentication to GitHub when using the GitHub API or Git over HTTPS. GitHub supports two types: **fine-grained** personal access tokens and personal access tokens (**classic**). GitHub recommends fine-grained tokens whenever possible; some features still work only with classic tokens.

### Creating a Fine-Grained Personal Access Token

1. Click your profile photo > **Settings > Developer settings > Personal access tokens > Fine-grained tokens**.
2. Click **Generate new token**, enter a name, expiration and (optionally) a description.
3. Select the **Resource owner** (your account or an organization that allows fine-grained tokens).
4. Under **Repository access**, select only the repositories the token needs.
5. Under **Permissions**, grant the minimal permissions needed (e.g., *Contents: Read and write* for push).
6. Click **Generate token** and copy it (it is shown only once).

### Creating a Personal Access Token (Classic)

1. Click your profile photo > **Settings > Developer settings > Personal access tokens > Tokens (classic)**.
2. Select **Generate new token (classic)**, enter a note and an expiration.
3. Select the scopes: `repo` to access repositories from the command line (`read:org` is also needed for `gh auth login` with a token).
4. Click **Generate token** and copy it.

### Using a Token on the Command Line

Enter the token instead of your password when Git asks for it:

```bash
git clone https://github.com/<USER>/<REPO>.git
Username: <USER>
Password: <PERSONAL-ACCESS-TOKEN>
```

Tokens can only be used for HTTPS operations. If your remote uses SSH, either use SSH keys or switch the remote URL to HTTPS. If you are not prompted, old credentials are cached: remove them as described above.

## GitHub CLI

The [GitHub CLI](https://cli.github.com/) is the easiest and safest way to authenticate on GitHub: OAuth-based browser login, no manual token handling, and it configures Git to use it as credential helper.

```bash
gh auth login        # choose GitHub.com, HTTPS, "Login with a web browser"
gh auth status
gh auth setup-git    # use gh as Git credential helper
gh auth logout
```
