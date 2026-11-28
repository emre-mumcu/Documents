echo "# Documents" >> README.md

git init
git add -A
git commit -m "First Commit"
git branch -M main
git remote add origin https://github.com/***.git
git push -u origin main


# Best practice (recommended)

Instead of manual echo command, use:

git config --global credential.helper manager

Then Git will:

Prompt you once
Store securely via OS vault
Avoid exposing token in command history


# Even better: use GitHub CLI

[Using GitHub CLI](https://cli.github.com/):

gh auth login

👉 This is the safest and most modern method:

OAuth-based login
No manual token handling
Safer token lifecycle

NOTE: If you select token, token must have `repo (Full control of private repositories)` and `read:org`




# Git global configuration

```yml
git config --global user.name "user"
git config --global user.email "user@mail.com"
git config --global init.defaultBranch main
git config --global --add safe.directory '*'

# Powershell
echo "protocol=https`nhost=github.com`nusername=USER`npassword=TOKEN" | git credential-manager store

# Terminal (GCM)
printf 'protocol=https\nhost=github.com\nusername=USER\npassword=TOKEN\n' | git-credential-manager store

# Terminal (libsecret)
export GCM_CREDENTIAL_STORE=secretservice
printf "protocol=https\nhost=github.com\nusername=USER\npassword=TOKEN\n" | git-credential-manager-core store
```

```bash
# If you are working locally and having untrusted SSL Certificates in certificate chain and you want to disable the SSL verfication:
PS> git config --global http.sslVerify false

# Setting the post buffer for a large repository (To resolve: RPC failed; HTTP 400 curl 22 The requested URL returned error: 400 send-pack: unexpected disconnect while reading sideband packet fatal: the remote end hung up unexpectedly)
PS> git config --global http.postBuffer 1g
```


```bash
# The detected Git repository is potentially unsafe as the folder is owned by someone other than yhe current user.

# The above warning in Git usually shows up when Git detects that the repository’s folder is owned by a different Windows user account than the one you’re currently running Git as. This is a security feature (introduced in Git 2.35) to prevent attacks where a malicious repo could trick Git into executing hooks or configs from directories owned by someone else.

# Solutions

# 1. Fix file/folder ownership: Make sure the folder belongs to your current Windows user:

# * Right-click the repo folder → Properties → Security → Advanced.
# * Change Owner to your current username.
# * Apply recursively to all subfolders.

# After that, the warning should go away.

# 2. Mark the folder as “safe” for Git
git config --global --add safe.directory "C:/path/to/your/repo"

# 3. Mark all repos as “safe” for Git
git config --global --add safe.directory '*'
```