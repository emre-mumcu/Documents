# Android Project Structure (Gradle)

Android projects use a "nested" structure where settings trickle down from the top (the project) to the bottom (the app). In a Flutter project these files are in the `android/` folder. New projects use the Kotlin DSL (`*.gradle.kts`); older projects use Groovy (`*.gradle`).

| File | Role |
|---|---|
| `android/settings.gradle(.kts)` | The manager / project map |
| `android/build.gradle(.kts)` | Project-level configuration |
| `android/app/build.gradle(.kts)` | Module-level configuration (the worker) |
| `android/gradle/wrapper/gradle-wrapper.properties` | Gradle version (`distributionUrl`) |
| `android/gradle.properties` | Gradle/JVM settings (`org.gradle.jvmargs`, `org.gradle.java.home`, ...) |
| `android/local.properties` | Local SDK paths (`sdk.dir`, `flutter.sdk`), not committed |

## 1. settings.gradle (The Manager)

The first file Gradle reads.

- Defines which folders are modules (like `:app`) and where to find plugins.
- Declares plugin versions globally (Android Gradle Plugin, Kotlin) in the `plugins { }` block, so you don't have to repeat them in every module.

## 2. build.gradle (Project-level)

In modern projects this file is almost empty.

- Holds configuration that applies to every module (repositories, build directory, `clean` task).

## 3. app/build.gradle (The Worker)

The most important file for daily work. It lives inside the `app` folder and contains the instructions for building your app:

- **SDK versions**: `minSdk`, `targetSdk`, `compileSdk` (Flutter defaults come from `flutter.minSdkVersion` etc.).
- **Application ID**: `applicationId` (e.g., `com.example.app`) and `namespace`.
- **Version**: `versionCode` / `versionName` (Flutter takes them from `pubspec.yaml`).
- **Dependencies**: native Android libraries your code needs.
- **Signing and build types**: see [Creating AppBundle](App-Bundle.md).

## Where to Put Your Changes

| Task | File |
|---|---|
| Add a native Android library | `app/build.gradle` → `dependencies` |
| Change the app version | `pubspec.yaml` → `version` (Flutter) or `app/build.gradle` → `defaultConfig` |
| Change min/target SDK | `app/build.gradle` → `defaultConfig` |
| Fix a "Plugin not found" error / update AGP or Kotlin | `settings.gradle` → `plugins` |
| Update Gradle | `gradle-wrapper.properties` → see [Update Gradle Version](Update-Gradle.md) |
