# Node.js and npm

## Install and Update Node.js

Use a version manager instead of updating Node.js with npm. (`npm install -g node` does not update the Node.js runtime; the `n` package works only on macOS/Linux.)

```bash
node --version        # or: node -v
npm --version
```

**Windows**

```powershell
# winget (LTS)
winget install OpenJS.NodeJS.LTS
winget upgrade OpenJS.NodeJS.LTS

# or nvm-windows (multiple versions): https://github.com/nvm-windows/nvm
nvm install lts
nvm use lts
nvm list
```

**macOS / Linux**

```bash
# nvm: https://github.com/nvm-sh/nvm
nvm install --lts
nvm use --lts
nvm alias default lts/*
nvm ls

# or Homebrew (macOS)
brew install node
brew upgrade node

# or n (macOS / Linux)
npm install -g n
n lts          # or: n latest, n 24
n prune        # remove previously installed versions
```

Alternative cross-platform version manager: [fnm](https://github.com/Schniz/fnm).

## Update npm

```bash
npm install -g npm@latest
npm cache clean --force     # only if the cache is corrupted
npm cache verify
```

## Packages

```bash
npm install                  # install dependencies from package.json
npm ci                       # clean install from package-lock.json (CI)
npm install <pkg>            # add dependency
npm install -D <pkg>         # add dev dependency
npm install -g <pkg>         # global install
npm uninstall <pkg>
npm list --depth=0           # installed top-level packages
npm list -g --depth=0        # global packages
npm outdated                 # list outdated packages
npm update                   # update within the version ranges in package.json
npx npm-check-updates -u     # bump version ranges in package.json to latest, then npm install
npm audit
npm audit fix
```

## npm Config (Corporate Network)

Proxy and private registry (e.g., Nexus / Artifactory) settings are stored in `~/.npmrc` (user) or `.npmrc` (project):

```bash
npm config set proxy http://<proxy-host>:<port>
npm config set https-proxy http://<proxy-host>:<port>
npm config set registry https://<nexus-host>/repository/npm-group/

# Trust the corporate CA certificate (preferred)
npm config set cafile "<path-to>/corporate-ca.pem"

# Last resort (insecure): disable SSL verification
npm config set strict-ssl false

npm config list
npm config get registry
npm config delete proxy
```

## Related

* Angular CLI and creating an ASP.NET Core + Angular project: [Angular](Angular.md)
* `.http` files for testing APIs: [.NET Snippets](../Dotnet/Snippets.md#http-files)
