# zsh (MacOS Shell)

The shell is the command-line interpreter that processes the commands you type or run in scripts. Historically, the default shell of macOS was bash; since macOS Catalina the default is zsh (Z shell). Both belong to the Bourne family of shells. Bash (Bourne Again Shell) is a hallmark of Linux systems. Zsh is an extended Bourne shell with new features and support for plugins and themes. Since it is based on the same shell as bash, zsh has many of the same features, and switching over is easy.

## Get the Active Shell

```zsh
echo $0          # prints the program name of the current shell (-zsh or zsh)
echo $SHELL      # the user's login shell (/bin/zsh or /bin/bash)
ps -p $$         # the current shell process
zsh --version
```

`echo $0` shows the shell actually running; `$SHELL` shows the default login shell, which can differ if you started another shell manually.

Change the default shell:

```zsh
chsh -s /bin/zsh
chsh -s /bin/bash
```

## Zsh Configuration Files

Zsh configuration files are kept in the user's home directory and start with a dot to keep them hidden. Zsh reads four user configuration files:

* `~/.zshenv`
* `~/.zprofile`
* `~/.zshrc`
* `~/.zlogin`

Which files are loaded depends on whether the shell is interactive or non-interactive, login or non-login:

1. On macOS, each new terminal window starts an **interactive login** shell. Connecting to a server via SSH also starts an interactive login session.
2. Running `zsh` in an open terminal window starts a subshell, which is **interactive and non-login**.
3. Automated shell scripts run **non-interactive and non-login**.
4. **Non-interactive login** shells are rare (e.g., a script started with a special flag or piping commands into an SSH connection).

How the files are used:

1. `~/.zshenv`: loaded for all types of shell sessions. It is the only file loaded for non-interactive, non-login scripts like cron jobs. However, macOS overrides `PATH` settings made here for interactive shells.
2. `~/.zprofile`: loaded for login shells. macOS uses it to set up the shell for every new terminal window. Subshells inherit the settings but don't load `~/.zprofile` again.
3. `~/.zshrc`: loaded for interactive shells: every new terminal window and every subshell.
4. `~/.zlogin`: loaded for login shells, after `.zprofile`.

## How to Use Each File

1. `~/.zshenv`: could configure the shell for automated processes like cron jobs, but it's better to set environment variables explicitly in scripts. Rarely needed.
2. `~/.zprofile`: Homebrew recommends setting `PATH` here. `PATH` should be set in `~/.zprofile` and not in `~/.zshenv`, because macOS runs the `path_helper` utility (from `/etc/zprofile`) that sets the `PATH` order before `~/.zprofile` is loaded.
3. `~/.zshrc`: the file most developers use, for aliases, functions and a custom prompt. You can also set `PATH` here (many people do), but `~/.zprofile` is preferred.
4. `~/.zlogin`: rarely used; only important for the order of initialization tasks of login shells. Can display messages or system data.

**Best practice:**

* Use `~/.zprofile` to set `PATH` and environment variables like `EDITOR`.
* Use `~/.zshrc` for aliases and a custom prompt (appearance and behavior of the terminal).
* In automated shell scripts, check and set the environment variables in the script itself.

## PATH Environment Variable

The `$PATH` environment variable lists the directories the shell searches for executable programs, so they can run without the full path. The directories are separated by colons (`:`), e.g. `/usr/local/bin:/usr/bin:/bin:/usr/sbin:/sbin`.

### The Default macOS PATH

On login, `/etc/zprofile` runs `/usr/libexec/path_helper`, which builds the default `PATH` from the contents of `/etc/paths` and all files in `/etc/paths.d`. It doesn't duplicate paths; it only appends unique values.

* `bin` directories contain executable command line programs ("binaries"); `sbin` directories contain system management programs.
* `/bin` and `/usr/bin` contain basic programs provided by Apple.
* `/usr/local/bin` is for user-installed executables (and Homebrew on Intel Macs).
* On Apple silicon Macs, Homebrew installs into `/opt/homebrew/`, which is not in the default `PATH`. After installing Homebrew you must add it to the `PATH` (see below).

### Add a Folder to PATH

Set custom `PATH` entries in `~/.zprofile`. It doesn't exist on a new Mac; create it:

```zsh
vi ~/.zprofile
```

Add the new directory:

```zsh
export PATH="/path/to/directory:$PATH"
```

The new directory comes first, so it takes precedence over the directories already in `PATH`. Quotes are only required if a directory name contains spaces or special characters.

Zsh also maps `PATH` to the array `path`:

```zsh
path+=('/path/to/directory')            # append
path=('/path/to/directory' $path)       # prepend
export PATH                             # make it inherited by child processes
```

Homebrew on Apple silicon (instead of adding `/opt/homebrew/bin` manually, use Homebrew's `shellenv`, which also sets `MANPATH` and other variables):

```zsh
eval "$(/opt/homebrew/bin/brew shellenv)"
```

### Apply the Changes

Changes to `~/.zprofile` take effect in new terminal windows. To apply them to the current session, use `source`, which reads and executes the file:

```zsh
source ~/.zprofile
echo $PATH
```

## Customize the Shell Prompt

The default prompt is configured in `/etc/zshrc`. Set your own prompt in `~/.zshrc`:

```zsh
vi ~/.zshrc
```

```zsh
PROMPT='%F{77}%n %1~ %#%f '
```

* `%F{color}` ... `%f`: start / stop a foreground color (0-255).
* `%n`: user name; `%1~`: current directory (last part); `%~`: full path.
* `%#`: `#` if the shell is running with privileges, `%` if not.

Reload the shell:

```zsh
exec zsh
```

* [Prompt expansion reference](https://zsh.sourceforge.io/Doc/Release/Prompt-Expansion.html#Prompt-Expansion)
* [256 color chart](https://upload.wikimedia.org/wikipedia/commons/1/15/Xterm_256color_chart.svg)

## References

* <https://www.freecodecamp.org/news/how-do-zsh-configuration-files-work/>
* <https://mac.install.guide/terminal/path>
