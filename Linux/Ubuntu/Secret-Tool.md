# Secret Tool

`secret-tool` is a command-line interface for the GNOME Keyring (or any libsecret-compatible keyring). It lets you view, search, add, or delete stored secrets from the terminal instead of using a GUI like Seahorse ("Passwords and Keys").

```bash
sudo apt update
sudo apt install libsecret-tools
```

```bash
# Search / show secrets
secret-tool search --all service vscode

# Store a secret (the value is read from stdin / prompt)
secret-tool store --label="My API key" service myapp username me

# Read a secret
secret-tool lookup service myapp username me

# Delete secrets
secret-tool clear service vscode
```

Used by VS Code (see [VSCode](VSCode.md)) and the Git libsecret credential helper (see [Git Credential Manager](../../Git/Git-Credential-Manager.md)).
