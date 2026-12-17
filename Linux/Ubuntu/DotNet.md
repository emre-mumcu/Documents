# .NET SDK Installation (Ubuntu)

.NET is available in the official Ubuntu package feeds (Ubuntu 22.04 and later). Don't add the Microsoft package repository on these versions: mixing both sources causes package conflicts.

| Ubuntu | Built-in feed | Backports PPA |
| --- | --- | --- |
| 26.04 LTS | 10.0 | 11.0 (and the unsupported 9.0, 8.0) |
| 24.04 LTS | 10.0 (and the unsupported 8.0) | 11.0 (and the unsupported 9.0) |
| 22.04 LTS | unsupported versions only | 10.0 |

```bash
sudo apt update

# SDK (development; includes the runtimes)
sudo apt install -y dotnet-sdk-10.0

# ASP.NET Core Runtime (to run web apps; includes the .NET Runtime)
sudo apt install -y aspnetcore-runtime-10.0

# .NET Runtime only (console apps)
sudo apt install -y dotnet-runtime-10.0

dotnet --list-sdks
dotnet --list-runtimes
```

If a version is not in the built-in feed of your Ubuntu release, add the Ubuntu .NET backports PPA:

```bash
sudo add-apt-repository ppa:dotnet/backports
sudo apt update
sudo apt install -y dotnet-sdk-11.0
```

**Debian** uses the Microsoft repository (example for Debian 13):

```bash
wget https://packages.microsoft.com/config/debian/13/packages-microsoft-prod.deb -O packages-microsoft-prod.deb
sudo dpkg -i packages-microsoft-prod.deb
rm packages-microsoft-prod.deb
sudo apt update
sudo apt install -y dotnet-sdk-10.0
```

Alternatively, the `dotnet-install.sh` script installs any version into the user's home directory without root.

## Dependencies

When you install with a package manager, the required libraries are installed automatically. If you install .NET manually or publish a self-contained app, make sure these packages are installed (names for Ubuntu 24.04; the version numbers in names such as `libicu74` differ per release):

* ca-certificates
* libc6
* libgcc-s1
* libicu74
* liblttng-ust1
* libssl3
* libstdc++6
* zlib1g

Hosting an ASP.NET Core app with Nginx: see [Publish ASP.NET Core](../Publish-ASPNET-Core.md).

## References

* <https://learn.microsoft.com/en-us/dotnet/core/install/linux-ubuntu-install>
