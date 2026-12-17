# Git Commands

Quick reference. Concepts are explained in [Git](Git.md).

## Daily Workflow

```bash
git status                     # see what has changed
git status --short
git diff                       # unstaged changes
git diff --staged              # staged changes
git add -A                     # stage all changes
git commit -m "Your message"   # commit staged changes
git push origin main           # push to remote branch 'main'
git pull                       # fetch + integrate remote changes
```

## Staging: git add

| Command | New files | Modified files | Deleted files | Scope |
|---|:---:|:---:|:---:|---|
| `git add .` | ✅ | ✅ | ✅ | Current directory and subdirectories |
| `git add -u` | ❌ | ✅ | ✅ | Entire working tree (or the given path) |
| `git add -A` / `--all` | ✅ | ✅ | ✅ | Entire working tree (or the given path) |

* Since Git 2.0, `git add .` also stages deletions, but only inside the current directory. Running `git add .` in the repository root gives the same result as `git add -A`.
* `git add -u` stages changes to already tracked files (modifications and deletions); it never adds new files.
* `git add -A` is the safest way to make sure nothing is missed, regardless of the directory you run it in.
* Ignored files (`.gitignore`) are never added unless you use `git add -f`.

```bash
git add -p                     # stage changes interactively, hunk by hunk
git restore --staged <file>    # unstage
```

## Commit

```bash
git commit -m "message"
git commit --amend -m "new message"   # change the last (unpushed) commit
git commit --amend --no-edit          # add staged changes to the last commit
```

## Push and Upstream (`-u`)

The `-u` flag of `git push` stands for `--set-upstream`. `git push -u origin <branch>`:

1. Pushes your local branch to the remote repository (like `git push origin <branch>`).
2. Sets up a tracking relationship between the local branch and `origin/<branch>`.

Afterwards you can simply run `git push` or `git pull` without specifying the remote or branch name.

```bash
git switch -c feature/login        # create and switch to a new branch
git push -u origin feature/login   # push and set upstream
git push                           # later pushes

git branch -vv                     # show upstream of each branch
git push --force-with-lease        # safer force push
```

Without `-u`, Git pushes the branch but does not set up tracking, so you have to type `git push origin feature/login` every time (unless `push.autoSetupRemote` is `true`, see [Git Configuration](Git-Configuration.md)).

## Branches

```bash
git branch                    # list local branches
git branch -a                 # include remote branches
git switch <branch>           # switch (old: git checkout <branch>)
git switch -c <new-branch>    # create and switch (old: git checkout -b)
git branch -M main            # rename current branch
git branch -d <branch>        # delete merged branch (-D to force)
git push origin --delete <branch>
git merge <branch>
git rebase main
```

## Remotes

```bash
git remote -v
git remote show origin
git config --get remote.origin.url
git remote add origin <url>
git remote set-url origin <new-url>
git fetch --prune
```

## Stash

```bash
git stash                 # save uncommitted changes
git stash -u              # include untracked files
git stash list
git stash pop             # re-apply and drop
git stash apply stash@{1}
```

## Undo

```bash
git restore <file>                # discard working tree changes
git restore --staged <file>       # unstage
git reset --soft HEAD~1           # undo last commit, keep changes staged
git reset --hard HEAD~1           # undo last commit, discard changes
git revert <commit>               # new commit that undoes <commit>
git clean -fdn                    # preview removal of untracked files (-n = dry run)
git clean -fd                     # remove untracked files and directories
```

## History

```bash
git log --oneline --graph --all
git log -p -- <file>
git log --follow -- <file>
git show <commit>
git reflog
```

## Tags

```bash
git tag v1.0.0
git tag -a v1.0.0 -m "Release 1.0.0"
git push origin v1.0.0
git push --tags
```
