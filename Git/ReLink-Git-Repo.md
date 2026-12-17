# Rebinding the Project to a Git Repository

If you accidentally deleted the `.git` folder of your project, you can re-bind your source code to the remote Git repository (e.g., on GitHub). Run the commands in the project's root folder.

## Method 1: Keep Local Files as Uncommitted Changes (Recommended)

Restores the repository history and keeps your local files untouched. Any difference between your files and the remote branch appears as uncommitted changes, so you can review them before committing.

```bash
git init
git remote add origin https://github.com/<user>/<repo>.git
git fetch origin

# Point the local main branch to origin/main without touching the working tree
# (--mixed is the default: resets the index, keeps your files)
git reset origin/main
git branch -M main
git branch --set-upstream-to=origin/main main

git status          # review the differences
git add -A
git commit -m "Local changes"
git push
```

## Method 2: Keep Local Changes in a Separate Commit and Merge

```bash
git init
git branch -M main
git remote add origin https://github.com/<user>/<repo>.git
git fetch origin

# Save your local files in a backup branch (safety step)
git switch -c local-backup
git add -A
git commit -m "Backup: local files before merge"

# Create main from the remote branch
git switch -c main origin/main

# Merge the backup. The histories are unrelated, so the flag is required.
git merge local-backup --allow-unrelated-histories

# Resolve conflicts if any, then push
git push origin main
```

You now have the GitHub history and your local changes.

## Method 3: Clone the Repository From Scratch

A standard clone of the repository:

```bash
git clone https://github.com/<user>/<repo>.git
```

This downloads the entire repository with all commit history, branches, and tags, creates a `.git` folder linked to GitHub, and puts the contents into a new folder named after the repository.

**WARNING:** Local files that were not pushed, or that changed after the last commit, are not part of the clone.

If you clone into a different folder, you can compare it with the existing project folder using a folder compare tool (e.g., Beyond Compare or WinMerge), pick the updates manually and commit them in the new clone.

## Method 4: Local Files Are Newer and Should Overwrite GitHub

```bash
git init
git remote add origin https://github.com/<user>/<repo>.git
git add -A
git commit -m "Reconnect project to existing GitHub repo"
git branch -M main
git push -f origin main
```

**WARNING:** This replaces the remote history with a single new commit. Prefer Method 1 or 2 to keep the history.

## Method 5: GitHub Files Are Newer and Should Overwrite Local Files

```bash
git init
git remote add origin https://github.com/<user>/<repo>.git
git fetch origin
# Reset the index AND the working tree to match the remote branch exactly
git reset --hard origin/main
git branch -M main
git branch --set-upstream-to=origin/main main
```

**WARNING:** Local changes to tracked files are lost. Untracked local files stay in place (remove them with `git clean -fd` if needed).
