# Documents

Personal reference notes for software development, system administration and tooling. Each document keeps its original language (EN = English, TR = Türkçe).

## Conventions

- One topic per document; the title is a single `#` heading.
- Code blocks are language-tagged (`bash`, `powershell`, `csharp`, `yaml`, ...).
- Values that differ per environment are written as placeholders: `<username>`, `<password>`, `<server-ip>`, `<your-domain>`.
- Sources are listed in a **References** section at the end of the document.
- Supporting files live in [Files/](Files/) and screenshots in [Images/](Images/).

## Contents

### AI

| Document | Lang | Description |
| --- | --- | --- |
| [Base44](AI/Base44.md) | TR | Base44 AI app builder notes |
| [ComfyUI – Local Install](AI/ComfyUI/Local-Install.md) | EN | Installing ComfyUI on Windows, shared model paths |
| [ComfyUI – Image Generation](AI/ComfyUI/Image-Generation.md) | EN | Creating an image with a ComfyUI workflow |
| [ComfyUI – HiDream](AI/ComfyUI/HiDream-In-ComfyUI.md) | EN | Running the HiDream model in ComfyUI |

### .NET

| Document | Lang | Description |
| --- | --- | --- |
| [dotnet CLI](Dotnet/Dotnet-CLI.md) | EN | SDK, templates, build/publish commands |
| [Snippets](Dotnet/Snippets.md) | EN | General .NET snippets, `.http` files |
| [bin / obj Locations](Dotnet/Bin-Obj-Folder-Locations.md) | TR | Moving build output out of the project folder |
| [Dev Certs](Dotnet/DevCerts.md) | EN | `dotnet dev-certs` HTTPS certificates |
| [Kestrel](Dotnet/Kestrel.md) | EN | Endpoint and HTTPS configuration |
| [Map / MapWhen / UseWhen](Dotnet/Middleware-Branching.md) | EN | Branching the middleware pipeline |
| [Multiple Submit Buttons](Dotnet/Multiple-Submit-Buttons.md) | EN | Four ways to handle them in ASP.NET Core |
| [Google External Login](Dotnet/Google-External-Login.md) | EN | Google authentication in ASP.NET Core |
| [OAuth 2.0 / OpenID Connect](Dotnet/OAuth2.md) | EN | Flows and terminology |
| [Entity Framework Core](Dotnet/EFCore.md) | EN | Migrations and common EF Core commands |
| [EF Core Joins](Dotnet/EFCore-Join.md) | EN | Joining entities |
| [LINQ](Dotnet/Linq.md) | EN | LINQ query examples |
| [NuGet](Dotnet/Nuget.md) | EN | Creating and publishing a NuGet package |
| [WebSockets](Dotnet/WebSockets.md) | EN | WebSockets in ASP.NET Core |
| [WinForms](Dotnet/WinForms.md) | TR | WinForms UI templates |
| [Delegates](Dotnet/Delegates.md) | EN | Delegates, `Func`, `Action` |
| [MVC Service Registration](Dotnet/MVC-Services.md) | EN | `AddControllers`, `AddControllersWithViews`, `AddRazorPages`, `AddMvc` |

### Web

| Document | Lang | Description |
| --- | --- | --- |
| [Angular](Web/Angular.md) | EN | CLI, updating, ASP.NET Core + Angular structure |
| [Node.js and npm](Web/Node.md) | EN | Version managers, npm configuration |
| [JavaScript Functions](Web/JavaScript-Functions.md) | EN | Function types and scope |
| [Shadow DOM](Web/Shadow-DOM.md) | TR | Shadow DOM basics |
| [Rainbow Text](Web/CSS-Rainbow-Text.md) | EN | CSS gradient text |

### Flutter

| Document | Lang | Description |
| --- | --- | --- |
| [Getting Started](Flutter/Getting-Started.md) | EN | SDK, Android CLI tools, first project |
| [JDK and Gradle](Flutter/JDK-and-Gradle.md) | EN | Installing a JDK, choosing the JDK used by Gradle |
| [Update Gradle Version](Flutter/Update-Gradle.md) | EN | Gradle / AGP / Kotlin upgrades |
| [Android Project Structure](Flutter/Project-Structure.md) | EN | Gradle files explained |
| [Flutter Build Errors](Flutter/Build-Errors.md) | EN | Common build errors and fixes |
| [Emulator Management](Flutter/Emulator-Management.md) | TR | Creating and running emulators |
| [Physical Device](Flutter/Physical-Device.md) | EN | USB and wireless debugging |
| [Creating an App Bundle](Flutter/App-Bundle.md) | EN | Signing and building `.aab` |
| [Play Store Release](Flutter/Play-Store-Release.md) | TR | Tutorial: JKS signing, Play App Signing, publishing, lost upload key |
| [Xcode](Flutter/XCode.md) | TR | Running on iPhone with Xcode |
| [Create a Package](Flutter/Create-Package.md) | EN | Creating and publishing a package |
| [Packages](Flutter/Packages.md) | EN | Useful packages |
| [Widgets](Flutter/Widgets.md) | EN | Common widgets with examples |
| [Commands](Flutter/Commands.md) | EN | Flutter CLI commands |
| [Dart](Flutter/Dart.md) | EN | Dart language notes |

### Databases

| Document | Lang | Description |
| --- | --- | --- |
| [SQL](Databases/SQL.md) | EN | DDL, DQL, DML, DCL, TCL |
| [SQL Server Meta Queries](Databases/SQL-Server.md) | EN | Querying tables, columns, sizes |
| [DB2 SQL0418](Databases/DB2-SQL0418.md) | EN | Parameterized iDB2 queries |
| [Oracle Data Integrator](Databases/Oracle-ODI.md) | EN | ODI install, master/work repositories |

### Docker

| Document | Lang | Description |
| --- | --- | --- |
| [Docker](Docker/Docker.md) | EN | Common Docker commands |
| [Graylog](Docker/Graylog.md) | EN | Graylog with Docker Compose ([compose files](Docker/graylog/)) |
| [PostgreSQL](Docker/PostgreSQL.md) | EN | PostgreSQL container |
| [pgloader](Docker/PgLoader.md) | EN | Migrating MySQL to PostgreSQL |
| [Oracle Database](Docker/Oracle-Database.md) | EN | Oracle Database container |
| [Redis](Docker/Redis.md) | EN | Redis container |

### Git

| Document | Lang | Description |
| --- | --- | --- |
| [Git](Git/Git.md) | EN | Concepts and undoing changes |
| [Git Commands](Git/Git-Commands.md) | EN | Command reference |
| [Git Configuration](Git/Git-Configuration.md) | EN | `git config` settings |
| [Git Credential Manager](Git/Git-Credential-Manager.md) | EN | Credentials, PATs, `gh auth` |
| [Re-link a Repository](Git/ReLink-Git-Repo.md) | EN | Binding a project to a new remote |
| [Diverged Branches](Git/Diverged-Git-Branches.md) | EN | Merge vs. rebase vs. reset |

### Linux

| Document | Lang | Description |
| --- | --- | --- |
| [Top Linux Commands](Linux/Linux-Commands.md) | TR | Everyday command reference |
| [vi / vim](Linux/vi.md) | EN | Editor basics |
| [SSH](Linux/SSH.md) | EN | Keys, `~/.ssh/config`, server hardening |
| [UFW](Linux/UFW.md) | EN | Firewall essentials |
| [Kernel Modules](Linux/Kernel-Modules.md) | EN | `lsmod`, `modprobe` |
| [Samba](Linux/Samba.md) | EN | File sharing |
| [Ubuntu Server](Linux/Ubuntu-Server.md) | EN | Initial setup, Nginx |
| [Publish ASP.NET Core](Linux/Publish-ASPNET-Core.md) | EN | Kestrel + Nginx + certbot on Ubuntu |
| [Rocky Linux LEMP](Linux/RockyLinux-LEMP.md) | EN | Nginx, MariaDB, PHP-FPM, WordPress |
| [VPS Setup (Vultr)](Linux/VPS-Setup.md) | TR | VPS checklist |
| [VM Guest Tools](Linux/VM-Guest-Tools.md) | EN | VirtualBox / VMware / Hyper-V guests |
| [Qubes OS](Linux/QubesOS.md) | EN | Qubes OS notes |
| [Tails](Linux/Tails.md) | EN | Writing Tails to USB |
| [Ubuntu – .NET SDK](Linux/Ubuntu/DotNet.md) | EN | Installing .NET on Ubuntu |
| [Ubuntu – Applications](Linux/Ubuntu/Applications.md) | EN | apt, Snap, Flatpak, AppImage |
| [Ubuntu – Desktop Shortcuts](Linux/Ubuntu/Desktop-Shortcuts.md) | EN | `.desktop` files |
| [Ubuntu – Docker](Linux/Ubuntu/Docker.md) | EN | Installing Docker Engine |
| [Ubuntu – Update](Linux/Ubuntu/Update.md) | EN | apt update / upgrade |
| [Ubuntu – VS Code](Linux/Ubuntu/VSCode.md) | EN | Installing VS Code |
| [Ubuntu – Secret Tool](Linux/Ubuntu/Secret-Tool.md) | EN | GNOME keyring from the CLI |
| [Ubuntu – Cursor Themes](Linux/Ubuntu/Cursor-Themes.md) | EN | Mouse cursor themes |

### macOS

| Document | Lang | Description |
| --- | --- | --- |
| [macOS Tips](MacOS/MacOS.md) | EN | System tips and settings |
| [macOS Commands](MacOS/Commands.md) | EN | Terminal commands, bootable USB |
| [Homebrew](MacOS/Homebrew.md) | EN | Package management |
| [zsh](MacOS/Zsh.md) | EN | Shell configuration |
| [Automator](MacOS/Automator.md) | EN | "Open in VS Code" Quick Action |

### Windows

| Document | Lang | Description |
| --- | --- | --- |
| [Windows](Windows/Windows.md) | EN | Commands, users, robocopy, Sandbox |
| [Windows 11 Tweaks](Windows/Windows-11-Tweaks.md) | EN | Registry and settings tweaks |
| [PowerShell Scripts](Windows/PowerShell-Scripts.md) | EN | Useful PowerShell snippets |
| [SHA256 Context Menu](Windows/SHA256-Context-Menu.md) | TR | Right-click hash calculation |
| [WinGet](Windows/WinGet.md) | EN | Package manager |
| [WSL](Windows/WSL.md) | TR | Windows Subsystem for Linux |
| [WinPE](Windows/WinPE.md) | EN | Bootable WinPE media |
| [Boot Loader Repair](Windows/Bootloader.md) | EN | `bootrec`, `bcdboot` |
| [Power Configuration](Windows/Powercfg.md) | EN | `powercfg` settings |
| [Take Ownership](Windows/Take-Ownership.md) | EN | `takeown` / `icacls` |
| [Smart App Control](Windows/Smart-App-Control.md) | TR | Build errors caused by Smart App Control |

### Security

| Document | Lang | Description |
| --- | --- | --- |
| [Encryption & Decryption](Security/Cryptography.md) | TR | Cryptography basics |
| [OpenSSL](Security/OpenSSL.md) | EN | Keys, certificates, encryption |

### Tools, Hardware & Misc

| Document | Lang | Description |
| --- | --- | --- |
| [Visual Studio Code](Tools/VSCode.md) | EN | Shortcuts, settings, extensions |
| [yt-dlp](Tools/yt-dlp.md) | EN | Downloading media, helper scripts |
| [Startup Boot Menu Keys](Hardware/Boot-Menu-Keys.md) | EN | Boot menu / BIOS keys by vendor |
| [Motherboard Form Factors](Hardware/Motherboard-Form-Factors.md) | EN | ITX, Micro-ATX, ATX size comparison |
| [Privacy Policy](Public/Privacy_Policy.md) | EN | Privacy policy for published apps |

## Files

Ready-to-use scripts and configuration files:

| File | Used by |
| --- | --- |
| [Docker/graylog/](Docker/graylog/) | [Graylog](Docker/Graylog.md) – compose files and `.env.example` |
| [get-file-hash-256.ps1](Files/sha256-context-menu/get-file-hash-256.ps1), [.reg](Files/sha256-context-menu/get-file-hash-256.reg) | [SHA256 Context Menu](Windows/SHA256-Context-Menu.md) |
| [sandbox/](Files/sandbox/) | [Windows](Windows/Windows.md) – Windows Sandbox |
| [yt-dlp/](Files/yt-dlp/) | [yt-dlp](Tools/yt-dlp.md) |
| [vscode-extensions.txt](Files/vscode-extensions.txt) | [Visual Studio Code](Tools/VSCode.md) – extension list |
