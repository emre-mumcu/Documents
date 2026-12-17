# GIT

Git is a mature, actively maintained open source version control system originally developed in 2005 by Linus Torvalds, the creator of the Linux operating system kernel.

Having a distributed architecture, Git is an example of a DVCS (Distributed Version Control System). Rather than having only one single place for the full version history of the software, as is common in once-popular version control systems like CVS or Subversion (SVN), in Git every developer's working copy of the code is also a repository that can contain the full history of all changes.

Git identifies every object (commit, tree, file content) by a cryptographic hash: SHA-1 by default, SHA-256 optionally (`git init --object-format=sha256`).

Related documents:

* [Git Commands](Git-Commands.md): quick command reference
* [Git Configuration](Git-Configuration.md): `git config`, first push, common settings
* [Git Credential Manager](Git-Credential-Manager.md): credentials, personal access tokens, GitHub CLI
* [Diverged Git Branches](Diverged-Git-Branches.md)
* [ReLink Git Repo](ReLink-Git-Repo.md): reconnect a project after deleting `.git`

## What Is Version Control?

Version control (a.k.a. source control) is the practice of tracking and managing changes to software code. Version control software keeps track of every modification to the code in a special kind of database.

The primary benefits of version control are:

1. A complete long-term change history of every file.
2. Branching and merging.
3. Traceability.

## Setting Up a Git Repository

A Git repository is a virtual storage of your project. It allows you to save versions of your code, which you can access when needed. To create a new repository, use `git init`. It is a one-time command used during the initial setup of a new repository. It creates a `.git` subdirectory in the current working directory and an initial branch (`main` if `init.defaultBranch` is set to `main`, otherwise `master`). A `HEAD` file is also created which points to the currently checked out branch.

```bash
git init
git init project-directory
git init -b main            # set the initial branch name
```

At this point, nothing in your project is tracked yet. To start version-controlling existing files, add them and make an initial commit (see [Git Configuration](Git-Configuration.md#first-commit-and-push)).

### Bare Repositories

The `--bare` flag creates a repository that doesn't have a working directory, making it impossible to edit files and commit changes in that repository. You create a bare repository to `git push` to and `git pull` from, but never commit to it directly. Central repositories should always be bare, because pushing branches to a non-bare repository can overwrite changes. Think of `--bare` as a way to mark a repository as a storage facility, as opposed to a development environment.

```bash
git init --bare directory
```

### git init Templates

```bash
git init directory --template=template_directory
```

Initializes a new Git repository and copies files (hooks, info/exclude, ...) from `template_directory` into the `.git` directory.

## Cloning an Existing Repository: git clone

If a project has already been set up in a central repository, `git clone` is the most common way to obtain a local copy. Instead of getting just a working copy, Git receives a full copy of nearly all data that the server has: every version of every file for the history of the project is pulled down by default. Like `git init`, cloning is generally a one-time operation.

```bash
git clone <repo-url>
git clone <repo-url> target-directory

# Clone and check out a specific branch or tag instead of the default branch
git clone --branch <branch-or-tag> <repo-url>

# Shallow clone (only the latest commit)
git clone --depth 1 <repo-url>
```

`git clone https://github.com/<user>/myrepo.git` creates a directory named `myrepo`, initializes a `.git` directory inside it, pulls down all the data and checks out a working copy of the default branch.

Git supports several transfer protocols: `https://`, and SSH (`git@github.com:<user>/<repo>.git` or `ssh://user@server/path/to/repo.git`).

## Saving Changes: git add and git commit

Developing a project revolves around the basic **edit / stage / commit** pattern:

1. Edit files in the working directory.
2. Stage changes with `git add`. It moves pending changes from the working directory to the **staging area** (index). It doesn't change the repository; changes are not recorded until you commit.
3. Commit the staged snapshot to the project history with `git commit`.

```bash
git add file
git add directory
git add .           # new, modified and deleted files in the current directory (and below)
git add -A          # new, modified and deleted files in the entire working tree
git add -u          # modified and deleted (tracked) files only, no new files

git commit -m "commit message"
git commit -am "message"   # stage modified/deleted tracked files and commit
```

The differences between `git add .`, `-A` and `-u` are explained in [Git Commands](Git-Commands.md#staging-git-add).

## Repo-to-Repo Collaboration: git push

Git's idea of a "working copy" is very different from SVN. Git makes no distinction between working copies and the central repository: they are all full-fledged Git repositories. Instead of checking a working copy into a central repository, you push or pull commits from one repository to another.

```bash
git push -u origin main   # first push: also sets the upstream branch
git push                  # following pushes
git pull                  # fetch + merge (or rebase) from the upstream branch
```

## Configuration: git config

Git stores configuration options in three separate files, which lets you scope options to individual repositories (local), users (global), or the entire machine (system):

* `--local`: default when no option is passed. Stored in the repository's `.git/config`.
* `--global`: user-specific. Stored in `~/.gitconfig` (Unix) or `%USERPROFILE%\.gitconfig` (Windows).
* `--system`: applies to all users and repositories. Stored in `$(prefix)/etc/gitconfig` (Unix) or `<Git install folder>\etc\gitconfig` (Windows).

Git supports colored terminal output; `color.ui` is `auto` by default.

Common settings are listed in [Git Configuration](Git-Configuration.md).

## Undoing Changes: reset, checkout / restore, revert

| Command | Scope | Use |
|---|---|---|
| `git restore <file>` | File | Discard uncommitted changes in the working tree (replaces `git checkout -- <file>`). |
| `git restore --staged <file>` | File | Unstage a file (replaces `git reset HEAD <file>`). |
| `git switch <branch>` | Commit | Change branches (replaces `git checkout <branch>`). |
| `git checkout` | Commit / file | Moves `HEAD` to a commit or branch, or restores file contents. Doesn't change history. |
| `git reset` | Commit / file | Moves the current branch to another commit and optionally resets the index (`--mixed`, default) and the working tree (`--hard`). Rewrites history. |
| `git revert` | Commit | Creates a new commit that inverses a previous commit. Adds history, doesn't modify existing history. |

**Revert** is the safe operation for "public undos": it creates new history which can be shared remotely and doesn't overwrite history that team members may depend on. Like checkout, it may overwrite files in the working directory, so it asks you to commit or stash changes that would be lost.

**Checkout/restore and reset** are generally used for local or private undos. `reset` modifies the history of a repository, which can cause conflicts when pushing to shared remote repositories.

When to use which:

* A commit somewhere in the history is wrong and has been shared: `git revert <commit>` undoes it and records the undo in the history.
* A file is modified in the working tree but not committed: `git restore <file>` (or `git checkout -- <file>`) gets a fresh copy from the repository.
* A commit was made but not shared, and you don't want it: `git reset` rewrites the history as if the commit never happened (`git reset --soft HEAD~1` keeps the changes staged, `git reset --hard HEAD~1` discards them).

## git rm

`git rm` removes tracked files from the Git index and, by default, also from the working directory. There is no option to remove a file only from the working directory (just delete it). The files must be identical to the files in `HEAD`; otherwise Git blocks the removal to prevent losing in-progress changes.

```bash
git rm <options> <file-or-folder>
```

`<file-or-folder>` can be an individual file, a space separated list of files (`file1 file2 file3`), or a glob (`./directory/*`).

**Options:**

* `-f` / `--force`: override the safety check that the files in `HEAD` match the staging index and working directory.
* `-n` / `--dry-run`: show which files would be removed without removing them.
* `-r`: recursive; removes a directory and all its contents.
* `--`: separates file names from options.
* `--cached`: remove only from the staging index; working directory files are left alone.

### Undo git rm

`git rm` is not permanent until you commit:

```bash
git reset HEAD          # restore the index (unstage the removal)
git checkout .          # restore the files from HEAD (or: git restore .)
```

If the removal was already committed, use `git reflog` to find a commit before `git rm` and restore from it.

**Sample**

```bash
git rm -r --cached .DS_Store
git commit -m ".DS_Store removed"
git push origin main
```

### Stop Tracking a File and Ignore It

```bash
git rm --cached example.txt
git rm -r --cached example_folder
git commit -m "Stop tracking example.txt and example_folder"
```

Then add them to `.gitignore`:

```gitignore
example.txt
example_folder/
```

## git reflog

Git keeps track of updates to the tip of branches using a mechanism called reference logs, or "reflogs". It allows you to recover commits that are no longer reachable from any branch (e.g., after a `reset --hard`).

```bash
git reflog
git reset --hard HEAD@{2}
```

## History

```bash
git log --oneline --graph --all
git log --patch -- Snippets.md     # changes made to a file in each commit
git log --follow -- Snippets.md    # history of a file that has been renamed
git blame Snippets.md
```

## GitHub Pages

### Step 1: Create a Repository

On GitHub, create a new public repository named `username.github.io`, where `username` is your username (or organization name) on GitHub. If the first part of the repository name doesn't exactly match your username, it won't work.

### Step 2: Clone the Repository

```bash
git clone https://github.com/username/username.github.io
cd username.github.io
echo "Hello World" > index.html
```

Add, commit, and push your changes:

```bash
git add --all
git commit -m "Initial commit"
git push -u origin main
```

Open <https://username.github.io> in a browser. Pages can also be published from any repository (`https://username.github.io/<repo>`) via **Settings > Pages**.

## References

* <https://git-scm.com/book/en/v2>
* <https://www.atlassian.com/git/tutorials/setting-up-a-repository>
* <https://pages.github.com/>
