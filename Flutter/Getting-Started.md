# Getting Started

[Flutter](https://github.com/flutter/flutter) is an open-source UI toolkit (framework) by Google for building natively compiled applications for mobile, web, and desktop from a single codebase. It uses the Dart programming language and provides fast development with features like hot reload.

## Create a Development Environment

Your [Flutter development environment](https://docs.flutter.dev/install) must have the following components:

* [Flutter SDK](https://docs.flutter.dev/install)
* [Git](https://git-scm.com/)
* [Android Studio](https://developer.android.com/studio)
* [Visual Studio Code](https://code.visualstudio.com/download) (with the Flutter extension)
* A virtual device (emulator) or a physical device (see [Physical Device](Physical-Device.md))

The examples below use `C:\FlutterDev` as the root folder. You can choose any destination, but don't use a path that contains special characters or spaces, or one that requires elevated privileges (like `C:\Program Files`).

### 1. Install the Flutter SDK

Download the [Flutter SDK bundle](https://docs.flutter.dev/install/archive) and extract it to `C:\FlutterDev\flutter`, or clone it with Git:

```powershell
git clone https://github.com/flutter/flutter.git -b stable C:\FlutterDev\flutter
```

Add the Flutter `bin` directory to the user `PATH`. The following only adds the folder if it isn't already there (avoids duplicates):

```powershell
function Add-UserPath([string]$folder) {
    $userPath = [Environment]::GetEnvironmentVariable("Path", "User")
    if (($userPath -split ";") -notcontains $folder) {
        [Environment]::SetEnvironmentVariable("Path", "$userPath;$folder", "User")
    }
}

Add-UserPath "C:\FlutterDev\flutter\bin"

# System PATH instead (administrator required):
# [Environment]::SetEnvironmentVariable("Path", [Environment]::GetEnvironmentVariable("Path", "Machine") + ";C:\FlutterDev\flutter\bin", "Machine")
```

> Don't use `$env:Path + ";..."` as the new value: `$env:Path` contains both the machine and user paths, so the machine entries would be copied into the user `PATH`.

Close and reopen the terminal, then verify:

```powershell
$env:Path -split ";"
where.exe flutter
flutter --version
dart --version
```

### 2. Install Android Studio

Download and install Android Studio (the installer, or the zip file extracted to e.g. `C:\FlutterDev\android-studio`). Run the Android Studio Setup Wizard, select **Custom** setup and set the Android SDK path to `C:\FlutterDev\android-sdk`.

After the wizard completes, open **Android Studio > More Actions > SDK Manager** (or **Settings > Languages & Frameworks > Android SDK** inside a project).

From the **SDK Platforms** tab, install:

* The latest (or your preferred) Android version

From the **SDK Tools** tab, install:

* Android SDK Build-Tools
* Android SDK Command-line Tools (latest)
* Android Emulator
* Android SDK Platform-Tools
* CMake
* NDK (Side by side)
* Google USB Driver (Windows, for physical devices)

Click **OK** to apply.

From **Plugins**, install the **Flutter** plugin (the **Dart** plugin is installed with it).

Add the Android SDK tools to `PATH` (uses `Add-UserPath` from step 1):

```powershell
Add-UserPath "C:\FlutterDev\android-sdk\platform-tools"
Add-UserPath "C:\FlutterDev\android-sdk\emulator"
Add-UserPath "C:\FlutterDev\android-sdk\cmdline-tools\latest\bin"
```

Close and reopen the terminal. Point Flutter to the Android SDK, accept the licenses and check the setup:

```powershell
flutter config --android-sdk "C:\FlutterDev\android-sdk"
flutter doctor --android-licenses
flutter doctor -v
```

### 3. Check the Android SDK Location

Open **Android Studio > gear icon (Settings) > Languages & Frameworks > Android SDK** and validate that the Android SDK Location is `C:\FlutterDev\android-sdk`.

## Android CLI (optional)

SDK packages can also be managed from the command line:

```powershell
winget install --id Google.AndroidCLI
android info
android sdk list
android sdk install "ndk;28.2.13676358"
android --sdk="C:\FlutterDev\android-sdk" sdk install "ndk;28.2.13676358"
```

With the classic SDK command-line tools:

```powershell
sdkmanager --list
sdkmanager "platform-tools" "platforms;android-36" "ndk;28.2.13676358"
```

## Configuration

Show the Flutter configuration:

```bash
flutter config --list
```

Reset feature flags to their default state (the settings are stored in `~/.flutter_settings`):

```bash
flutter config --clear-features
```

Enable or disable platforms:

```bash
flutter config --enable-windows-desktop
flutter config --enable-macos-desktop
flutter config --enable-linux-desktop
flutter config --no-enable-web
```

## Create First Application

Project names must be valid Dart package names: lowercase letters, digits and underscores (no spaces or dashes).

```bash
# Create app
flutter create first_app

# Specify organization (used for the Android package name / iOS bundle id):
flutter create --org com.example my_app

# Create only specific platforms:
flutter create --platforms=android,ios my_app

# Create with a specific template (app, module, package, plugin, ...):
flutter create --template=app my_app

# List devices
flutter devices

# Run app
cd my_app
flutter run

# Clean and restore dependencies
flutter clean
flutter pub get
flutter run
```

More commands: [Commands](Commands.md).

While Flutter apps can run on many platforms, try running your new app on the web:

* Open the command palette in VS Code and start typing `flutter:`.
* Select the **Flutter: Select Device** command.
* From the **Select Device** prompt, select **Chrome**.
* Go to **Run > Start Debugging** or press **F5**.

`flutter run -d chrome` does the same from the terminal: it builds the app and opens a new Chrome instance running it.

## Uninstall Android Studio

1. Run the Android Studio uninstaller (Settings > Apps) if available.
2. In File Explorer, go to your user folder `%USERPROFILE%` and delete `.android`, `.AndroidStudio*`, `.gradle`, `.m2` and `.konan` if they exist.
3. Delete the `AndroidStudio*` directories in `%LOCALAPPDATA%\Google` and `%APPDATA%\Google`.
4. Delete the `C:\Program Files\Android` directory.
5. To delete the SDK (default location), delete `%LOCALAPPDATA%\Android`.

**Summary of leftover file paths**

* `C:\Program Files\Android`
* `%LOCALAPPDATA%\Android`
* `%LOCALAPPDATA%\Google\AndroidStudio<version>`
* `%APPDATA%\Google\AndroidStudio<version>`
* `%USERPROFILE%\.gradle`
* `%USERPROFILE%\.android`
* `%USERPROFILE%\.AndroidStudio*`
* `%USERPROFILE%\.konan`
* `%USERPROFILE%\.m2`
