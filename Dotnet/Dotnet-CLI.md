# dotnet CLI

The `dotnet` command has two functions:

* It provides commands for working with .NET projects (requires the SDK).
* It runs .NET applications (requires only the runtime).

Related documents:

* HTTPS development certificates: [DevCerts.md](DevCerts.md)
* Entity Framework Core tools (`dotnet ef`): [EFCore.md](EFCore.md)
* NuGet packages: [Nuget.md](Nuget.md)
* Changing bin/obj folders: [Bin-Obj-Folder-Locations.md](Bin-Obj-Folder-Locations.md)

## SDK and Runtime

The .NET SDK allows you to develop apps with .NET. If you install the .NET SDK, you don't need to install the corresponding runtime. The ASP.NET Core Runtime allows you to run apps that were made with .NET that didn't provide the runtime. As an alternative to the ASP.NET Core Runtime, you can install the .NET Runtime, which doesn't include ASP.NET Core support.

Use a supported version: **.NET 10** is the current LTS release and .NET 11 the latest release (both supported until November 2028). .NET 8 and .NET 9 reached end of support in November 2026. See the [support policy](https://dotnet.microsoft.com/platform/support/policy/dotnet-core).

```bash
dotnet --version          # SDK version in use
dotnet --info             # SDK, runtime and environment details
dotnet --list-sdks
dotnet --list-runtimes
dotnet sdk check          # Shows whether installed SDKs/runtimes are up to date
dotnet -h | --help
```

To run a command or an application:

```bash
dotnet <COMMAND> [-d|--diagnostics] [-h|--help] [--verbosity <LEVEL>] [command-options] [arguments]

dotnet [--additionalprobingpath <PATH>] [--additional-deps <PATH>]
    [--fx-version <VERSION>] [--roll-forward <SETTING>]
    <PATH_TO_APPLICATION> [arguments]
```

## Common Commands

| Command | Function |
| --- | --- |
| `dotnet new` | Creates a new project, configuration file or solution from a template (`dotnet new list` shows templates). |
| `dotnet restore` | Restores the dependencies of a project (runs implicitly with build/run/publish). |
| `dotnet build` | Builds a project and its dependencies. |
| `dotnet run` | Runs the application from source. Since .NET 10 it can also run a single file: `dotnet run app.cs`. |
| `dotnet watch` | Runs the app and restarts / hot-reloads it when source files change. |
| `dotnet test` | Runs unit tests. |
| `dotnet clean` | Cleans build outputs. |
| `dotnet publish` | Publishes a framework-dependent or self-contained application. |
| `dotnet pack` | Creates a NuGet package. |
| `dotnet format` | Formats code according to `.editorconfig`. |
| `dotnet sln` | Adds, removes and lists projects in a solution file (`.sln` or `.slnx`). |
| `dotnet add/remove package` | Adds/removes a NuGet package reference (.NET 10+: `dotnet package add/remove`). |
| `dotnet add/remove reference` | Adds/removes a project reference (.NET 10+: `dotnet reference add/remove`). |
| `dotnet list package` | Lists package references; use `--outdated` or `--vulnerable` (.NET 10+: `dotnet package list`). |
| `dotnet tool` | Installs, updates, lists and uninstalls .NET tools. |
| `dotnet workload` | Installs and manages optional workloads (MAUI, WASM tools, etc.). |
| `dotnet user-secrets` | Manages development secrets (see [Google-External-Login.md](Google-External-Login.md)). |
| `dotnet dev-certs` | Manages the HTTPS development certificate. |
| `dotnet nuget` | NuGet operations (push, delete, locals, sources). |
| `dotnet msbuild` | Provides access to the MSBuild command line. |
| `dotnet build-server` | Interacts with servers started by a build (`dotnet build-server shutdown`). |
| `dotnet exec` | Runs a .NET application DLL. |
| `dotnet help` | Shows the online documentation of a command. |

## Create a Solution

```bash
mkdir MyApp && cd MyApp
dotnet new sln                                   # .NET 10+ creates MyApp.slnx by default
dotnet new webapi -o Backend --use-controllers
dotnet sln add Backend/Backend.csproj
dotnet sln list
```

## .NET Tools

```bash
dotnet tool install --global <tool>
dotnet tool update --global <tool>
dotnet tool uninstall --global <tool>
dotnet tool list --global
```

Global tools are installed in `~/.dotnet/tools` (`%USERPROFILE%\.dotnet\tools` on Windows). The SDK installer adds this folder to PATH on Windows. On macOS with zsh, add it to your profile:

```zsh
cat << \EOF >> ~/.zprofile
# Add .NET Core SDK tools
export PATH="$PATH:$HOME/.dotnet/tools"
EOF
```

Then run `zsh -l` to make it available for the current session. To add it only to the current session:

```zsh
export PATH="$PATH:$HOME/.dotnet/tools"
```

### Update Outdated NuGet Packages

The built-in command lists outdated packages:

```bash
dotnet list package --outdated        # .NET 10+: dotnet package list --outdated
```

There isn't a built-in command to update all packages at once. The `dotnet-outdated` tool can list and update them:

```bash
dotnet tool install --global dotnet-outdated-tool

# List outdated packages (current, latest and compatible versions)
dotnet outdated

# Update all outdated packages in the project/solution
dotnet outdated --upgrade

# Restore after updating
dotnet restore
```

### dotnet-aspnet-codegenerator (Scaffolding)

The `dotnet aspnet-codegenerator` command runs the ASP.NET Core scaffolding engine. It is required to scaffold from the command line or when using Visual Studio Code.

```bash
dotnet tool install --global dotnet-aspnet-codegenerator
dotnet tool update --global dotnet-aspnet-codegenerator
dotnet tool uninstall --global dotnet-aspnet-codegenerator

# The project needs the design package
dotnet add package Microsoft.VisualStudio.Web.CodeGeneration.Design
```

Change the current working directory to the project folder and run:

```bash
# Create MVC Controller
dotnet aspnet-codegenerator -p . controller -name DemoController -outDir Controllers

# Create Web API Controller
dotnet aspnet-codegenerator -p . controller -name DemoController -outDir Controllers -api
```

Newer SDKs also offer the interactive `dotnet scaffold` tool (`dotnet tool install --global Microsoft.dotnet-scaffold`).

## Publish .NET Apps

Applications can be published in two modes, and the mode affects how a user runs your app:

* **Self-contained:** Includes the .NET runtime and libraries together with your application and its dependencies. Users can run it on a machine that doesn't have the .NET runtime installed. Produces a platform-specific executable.
* **Framework-dependent:** Includes only your application and its dependencies. Users have to install the .NET runtime separately.

Since .NET 8, `dotnet publish` uses the **Release** configuration by default and a runtime identifier (`-r`) no longer implies self-contained.

### Framework-dependent Deployment (FDD)

Produces a cross-platform `<PROJECT-NAME>.dll` in the `./bin/Release/<TFM>/publish/` folder. Run it with `dotnet <PROJECT-NAME>.dll`.

```bash
dotnet publish -p:UseAppHost=false
```

### Framework-dependent Executable (FDE)

The default mode of `dotnet publish`. In addition to the DLL, a platform-specific executable host (`<PROJECT-NAME>.exe` on Windows, `<PROJECT-NAME>` on Linux/macOS) is created for the current OS.

```bash
dotnet publish
dotnet publish -r <RID> --self-contained false
```

Whenever you use the `-r` switch, the output folder path changes to: `./bin/<CONFIGURATION>/<TFM>/<RID>/publish/`

### Self-contained Deployment (SCD)

Includes all required .NET files, but not the native dependencies of .NET (for example ICU or OpenSSL on Linux). These dependencies must be present on the system before the app runs.

```bash
dotnet publish -r <RID> --self-contained true

# Optional: single file and trimming
dotnet publish -r linux-x64 --self-contained true -p:PublishSingleFile=true -p:PublishTrimmed=true
```

### Runtime Identifiers (RID)

| OS | RIDs |
| --- | --- |
| Windows | `win-x64`, `win-x86`, `win-arm64` |
| Linux (glibc) | `linux-x64` (most desktop distributions like Debian, Fedora, Ubuntu), `linux-arm` (32-bit Arm, e.g. Raspberry Pi OS 32-bit), `linux-arm64` (64-bit Arm, e.g. Ubuntu Server on Raspberry Pi 3+) |
| Linux (musl) | `linux-musl-x64`, `linux-musl-arm64` (Alpine Linux, minimal Docker images) |
| Linux (bionic) | `linux-bionic-arm64` (Android bionic libc, e.g. Termux) |
| macOS | `osx-x64`, `osx-arm64` |
| iOS / Android | `ios-arm64`, `android-arm64` |

```bash
# On any platform, run a framework-dependent app with the dotnet command:
dotnet project-name.dll

# On macOS or Linux, run the executable:
./project-name
```

## .NET Uninstall Tool

The .NET Uninstall Tool (`dotnet-core-uninstall`) removes .NET SDKs and runtimes. It supports Windows and macOS; Linux isn't supported.

On macOS:

```zsh
mkdir -p ~/dotnet-core-uninstall
tar -zxf dotnet-core-uninstall.tar.gz -C ~/dotnet-core-uninstall
cd ~/dotnet-core-uninstall
./dotnet-core-uninstall -h
./dotnet-core-uninstall list
```

For Homebrew installations see [MacOS/Homebrew.md](../MacOS/Homebrew.md).

## References

* https://learn.microsoft.com/en-us/dotnet/core/tools/
* https://learn.microsoft.com/en-us/dotnet/core/deploying/
* https://learn.microsoft.com/en-us/dotnet/core/rid-catalog
* https://learn.microsoft.com/en-us/aspnet/core/fundamentals/tools/dotnet-aspnet-codegenerator
* https://learn.microsoft.com/en-us/dotnet/core/additional-tools/uninstall-tool-overview
* https://github.com/dotnet-outdated/dotnet-outdated
