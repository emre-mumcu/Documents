# vi / vim

## Modes

* **Normal mode** (default): navigation and commands. Press `Esc` to return to it.
* **Insert mode**: press `i` (before cursor), `a` (after cursor) or `o` (new line) to type text.
* **Command-line mode**: press `:` in normal mode.

## Save and Exit

| Command | Description |
|---|---|
| `:w` | Save |
| `:q` | Quit |
| `:wq` / `:x` / `ZZ` | Save and quit |
| `:q!` | Quit without saving |
| `:wq!` | Save (even a read-only file, if permitted) and quit |

## Delete Everything in a File

```text
:%d
```

Or in normal mode:

```text
gg   → go to the top of the file
V    → start linewise visual selection
G    → go to the end of the file (selects all lines)
d    → delete selection
```

Then save with `:w` or `:wq`.

## Other Useful Commands

| Command | Description |
|---|---|
| `dd` | Delete (cut) line |
| `yy` | Copy (yank) line |
| `p` | Paste after cursor |
| `u` / `Ctrl+r` | Undo / redo |
| `/text` | Search forward (`n` next, `N` previous) |
| `:%s/old/new/g` | Replace all |
| `:set number` | Show line numbers |
