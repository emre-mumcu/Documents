# Homebrew

```zsh
# Install Homebrew
/bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"

# Apple silicon: add brew to PATH (the installer prints this command)
echo 'eval "$(/opt/homebrew/bin/brew shellenv)"' >> ~/.zprofile
eval "$(/opt/homebrew/bin/brew shellenv)"

# Validate the installation
brew doctor
brew config

# Search, info, install, uninstall
brew search <name>
brew info <name>
brew install <formula>
brew install --cask <app>
brew uninstall <name>

# List installed packages
brew list
brew list --cask

# Update Homebrew and upgrade packages
brew update
brew outdated
brew upgrade
brew cleanup
```

PATH configuration: see [zsh](Zsh.md).

## .NET SDK

```zsh
# Install
brew install --cask dotnet-sdk

# List installed .NET versions
dotnet --list-sdks
dotnet --list-runtimes
```

### Uninstall .NET

```zsh
# See how dotnet was installed: look for dotnet or dotnet-sdk
brew list --cask
brew list

# Depending on how dotnet was installed (cask or formula), use the corresponding command (you can run both):
brew uninstall --ignore-dependencies --force --cask dotnet-sdk
brew uninstall --ignore-dependencies --force dotnet

# Clean up completely
rm -rf ~/.dotnet
rm -rf ~/.nuget
sudo rm -rf /usr/local/share/dotnet
```

Also remove exported paths from your shell profile (`~/.zprofile`, `~/.zshrc`, `~/.bash_profile` or `~/.bashrc`), e.g.:

```zsh
export DOTNET_ROOT=$HOME/.dotnet
export PATH=$PATH:$HOME/.dotnet
```

Then reload the profile and verify the removal:

```zsh
source ~/.zshrc
which dotnet
dotnet --version
```

The [.NET Uninstall Tool](../Dotnet/Dotnet-CLI.md#net-uninstall-tool) removes individual SDK/runtime versions.

## JDK

```zsh
# Eclipse Temurin (OpenJDK)
brew install --cask temurin
brew install --cask temurin@17
brew install --cask temurin@21
brew install --cask temurin@25

# OpenJDK formula
brew install openjdk
brew install openjdk@17

# Oracle JDK
brew install --cask oracle-jdk

/usr/libexec/java_home -V    # list installed JDKs
```

## Node.js

```zsh
brew install node        # latest version
brew install node@24     # specific major version (keg-only, see the caveats for PATH)

node -v
npm -v
```

A version manager (nvm, fnm) is more flexible; see [Node](../Web/Node.md).

## Angular CLI

```zsh
brew install angular-cli
ng version
```

## pgloader

```zsh
brew install pgloader
```

Usage: see [PgLoader](../Docker/PgLoader.md).

## 7-Zip

```zsh
brew install sevenzip
7zz --help

# Extract a password-protected 7z file to the specified destination
7zz x MyArch.7z -oDestination/Path -p<password>
```

## Git

```zsh
brew install git
```

## Python

```zsh
brew install python
```

## mkcert

[mkcert](https://github.com/FiloSottile/mkcert) creates locally trusted development certificates.

```zsh
brew install mkcert
brew install nss          # only if you use Firefox

# Install the local CA into the system trust store
mkcert -install
mkcert -CAROOT            # show the CA folder

# Create PEM certificates
mkcert localhost 127.0.0.1 ::1
mkcert example.com "*.example.com" example.test

# Convert PEM certificate + key to PFX (PKCS#12)
openssl pkcs12 -export -inkey localhost-key.pem -in localhost.pem -out localhost.pfx
openssl pkcs12 -info -in localhost.pfx

# Create a PKCS#12 certificate directly (.p12 = .pfx format; default password: changeit)
mkcert -pkcs12 localhost
openssl pkcs12 -info -in localhost.p12

# PKCS#12 → PEM (certificate and unencrypted key)
openssl pkcs12 -in localhost.p12 -out localhost.pem -nodes -password pass:<password>
```

More OpenSSL commands: see [OpenSSL](../Security/OpenSSL.md). ASP.NET Core development certificates: see [DevCerts](../Dotnet/DevCerts.md).

## DBeaver Community

```zsh
brew install --cask dbeaver-community
```

## Font Awesome

```zsh
brew install --cask font-fontawesome
```

## Popular Brews

```text
wget
tree
htop
yt-dlp
ffmpeg
httpie
jq
bash
zsh-syntax-highlighting
sqlite
mariadb
postgresql@18
rabbitmq
nginx
certbot
links
midnight-commander
```

Casks: `docker-desktop`, `gimp`, `visual-studio-code`.
