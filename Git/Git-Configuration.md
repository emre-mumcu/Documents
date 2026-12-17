# Git Configuration

Configuration levels (`--local`, `--global`, `--system`) are explained in [Git](Git.md#configuration-git-config). Credential settings are in [Git Credential Manager](Git-Credential-Manager.md).

## Global Configuration

Before using Git, set your user name and email address:

```bash
git config --global user.name "Your Name"
git config --global user.email "you@example.com"
git config --global init.defaultBranch main

# Repository-specific values (run inside the repository)
git config user.name "Your Name"
git config user.email "you@example.com"

# Show configuration and where each value comes from
git config --list --show-origin
cat .git/config
```

Other useful settings:

```bash
git config --global push.autoSetupRemote true   # first 'git push' sets the upstream automatically
git config --global pull.rebase false           # merge on pull (true = rebase, only = fast-forward only)
git config --global fetch.prune true            # remove deleted remote branches on fetch
git config --global core.autocrlf true          # Windows: CRLF in working tree, LF in repository
git config --global core.autocrlf input         # macOS / Linux
git config --global core.editor "code --wait"   # VS Code as editor
```

## First Commit and Push

```bash
echo "# Documents" >> README.md

git init -b main
git add -A
git commit -m "First Commit"
git remote add origin https://github.com/<user>/<repo>.git
git remote -v
git push -u origin main

# Following commits
git add -A
git commit -m "Second Commit"
git push
```

If the repository was created without `-b main`, rename the branch before pushing: `git branch -M main`.

## SSL Verification

If you work in a local network with untrusted (e.g., self-signed or proxy) SSL certificates in the certificate chain:

```bash
# Preferred: trust the CA certificate
git config --global http.sslCAInfo "<path-to>/ca-bundle.crt"
# Windows: use the Windows certificate store
git config --global http.sslBackend schannel

# Last resort (insecure): disable SSL verification, preferably only for one host
git config --global http.https://git.example.local/.sslVerify false
git config --global http.sslVerify false
```

## Large Pushes

Pushing a large repository to GitHub over HTTPS can fail with:

```text
error: RPC failed; HTTP 400 curl 22 The requested URL returned error: 400
send-pack: unexpected disconnect while reading sideband packet
fatal: the remote end hung up unexpectedly
```

Increase the HTTP post buffer:

```bash
git config --global http.postBuffer 1g
```

## Unsafe Repository (safe.directory)

```text
fatal: detected dubious ownership in repository at '...'
```

This warning shows up when the repository folder is owned by a different user account than the one running Git. It is a security feature (Git 2.35.2+) that prevents a malicious repository from making Git execute hooks or configuration from directories owned by someone else.

Solutions:

1. Fix the folder ownership so it belongs to your current user. On Windows: right-click the repository folder → **Properties → Security → Advanced**, change **Owner** to your user and apply it to all subfolders. (See also [Object Owner (icacls)](../Windows/Take-Ownership.md).)
2. Mark the folder as safe:

    ```bash
    git config --global --add safe.directory "C:/path/to/your/repo"
    ```

3. Mark all repositories as safe (disables the check, use only on single-user machines):

    ```bash
    git config --global --add safe.directory '*'
    ```
