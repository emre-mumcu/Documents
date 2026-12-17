# Visual Studio Code

Linux-specific topics (installation, keyring warning, reset): see [VS Code on Ubuntu](../Linux/Ubuntu/VSCode.md). Context menu entries on Windows: see [Windows 11 Tweaks](../Windows/Windows-11-Tweaks.md#visual-studio-code-context-menu). Quick Action on macOS: see [Automator](../MacOS/Automator.md).

## Shortcuts

Default key bindings (open **Keyboard Shortcuts** with `Cmd+K Cmd+S` / `Ctrl+K Ctrl+S` to change them):

| Action | macOS | Windows / Linux |
|---|---|---|
| Command Palette | `Shift+Cmd+P` | `Ctrl+Shift+P` |
| Quick Open (go to file) | `Cmd+P` | `Ctrl+P` |
| Settings | `Cmd+,` | `Ctrl+,` |
| Toggle integrated terminal | ``Ctrl+` `` | ``Ctrl+` `` |
| Toggle panel | `Cmd+J` | `Ctrl+J` |
| Toggle line comment | `Cmd+/` | `Ctrl+/` (`Ctrl+ö` / `Ctrl+Shift+7` on some layouts) |
| Add line comment | `Cmd+K Cmd+C` | `Ctrl+K Ctrl+C` |
| Remove line comment | `Cmd+K Cmd+U` | `Ctrl+K Ctrl+U` |
| Toggle block comment | `Shift+Option+A` | `Shift+Alt+A` |
| Copy line down / up | `Shift+Option+↓` / `↑` | `Shift+Alt+↓` / `↑` |
| Move line down / up | `Option+↓` / `↑` | `Alt+↓` / `↑` |
| Quick Fix | `Cmd+.` | `Ctrl+.` |
| Format document | `Shift+Option+F` | `Shift+Alt+F` |
| Format selection | `Cmd+K Cmd+F` | `Ctrl+K Ctrl+F` |

Formatting can also be invoked from the Command Palette or the editor context menu.

## Code Formatter for C#

1. Install the official **C#** extension by Microsoft (or **C# Dev Kit**) from the Extensions view.
2. Open the Command Palette and select **Preferences: Open User Settings (JSON)**.
3. Add the default formatter for C# (and optionally format on save):

```json
"[csharp]": {
    "editor.defaultFormatter": "ms-dotnettools.csharp"
},
"editor.formatOnSave": true
```

Formatting rules are read from `.editorconfig`.

## Remove Unused Usings

Put the cursor on an unused `using`, press `Cmd+.` / `Ctrl+.` (Quick Fix) and select **Remove unnecessary usings**.

## Find & Replace with Regular Expressions

Enable regular expressions in the Find/Replace widget (`Alt+R` / `Option+Cmd+R`, or the `.*` button):

| Task | Find | Replace |
|---|---|---|
| Remove comments starting with `#` | `#.*` | (empty) |
| Remove empty lines | `^\s*$\n` | (empty) |

## Sort Lines

Command Palette: **Sort Lines Ascending** / **Sort Lines Descending**. To assign key bindings, open Keyboard Shortcuts and search for:

* `editor.action.sortLinesAscending`
* `editor.action.sortLinesDescending`

## Settings

Open the settings with `Cmd+,` / `Ctrl+,`; **Edit in settings.json** opens the JSON file.

### Disable Git Indicators

Search for **Diff Decorations Gutter** (`scm.diffDecorationsGutterAction`, `scm.diffDecorationsGutterWidth`, `scm.diffDecorationsGutterVisibility`), or add to `settings.json`:

```json
"scm.diffDecorations": "none",
"scm.diffDecorationsGutterAction": "none",
"scm.diffDecorationsGutterWidth": 1,
"scm.diffDecorationsGutterVisibility": "hover"
```

GitLens: uncheck **GitLens > Current Line: Enabled** (`gitlens.currentLine.enabled`), or toggle it with the command **GitLens: Toggle Line Blame**.

### CodeLens Font Size

```json
"editor.codeLensFontSize": 10
```

### Comment Color

```json
"editor.tokenColorCustomizations": {
    "comments": "#707070"
}
```

### Disable Inline (AI) Code Suggestions

Uncheck **Editor > Inline Suggest: Enabled**:

```json
"editor.inlineSuggest.enabled": false
```

GitHub Copilot can be disabled per language or completely with `"github.copilot.enable": { "*": false }`.

### Exclude Files and Folders in the Explorer Tree

Search for **Files: Exclude** (`files.exclude`), click **Add Pattern** and add the patterns. To hide `obj` and `bin` folders:

```json
"files.exclude": {
    "**/obj": true,
    "**/bin": true
}
```

## Extensions

Install an extension from Quick Open (`Cmd+P` / `Ctrl+P`):

```text
ext install bradgashler.htmltagwrap
```

### Export / Import Extensions

```bash
# Export the list
code --list-extensions > vscode-extensions.txt

# Print install commands (bash / zsh)
code --list-extensions | xargs -L 1 echo code --install-extension

# Install from the list (bash / zsh)
cat vscode-extensions.txt | xargs -L 1 code --install-extension
```

```powershell
# Print install commands (PowerShell)
code --list-extensions | % { "code --install-extension $_" }

# Install from the list (PowerShell)
Get-Content vscode-extensions.txt | % { code --install-extension $_ }
```

```cmd
rem Install from the list (cmd)
for /f %i in (vscode-extensions.txt) do code --install-extension %i
```

A sample list is in [vscode-extensions.txt](../Files/vscode-extensions.txt). Settings Sync (**Accounts > Backup and Sync Settings**) synchronizes extensions automatically.

## Set VS Code as the Default Text Editor on macOS

```zsh
defaults write com.apple.LaunchServices/com.apple.launchservices.secure LSHandlers -array-add '{LSHandlerContentType=public.plain-text;LSHandlerRoleAll=com.microsoft.VSCode;}'
```

Log out and back in (or restart) for the change to take effect.
