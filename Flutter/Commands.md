# Flutter Commands

## Create Flutter Project

```bash
flutter create --project-name my_app --org com.example --platforms=android,ios MyApp

# Kotlin/Swift are the defaults; choose another language for platform code
flutter create --org com.example -a java -i objc my_app
```

## Everyday Commands

```bash
flutter doctor -v
flutter devices
flutter run                  # debug
flutter run --release
flutter clean
flutter pub get
flutter pub add <package_name>
flutter analyze
flutter analyze --suggestions   # checks Java/Gradle/AGP compatibility of the project
dart fix --apply                # applies automated fixes for deprecated APIs
dart pub deps --style=compact
flutter upgrade
```

Find unused dependencies with a community tool:

```bash
dart pub global activate dependency_validator
dart run dependency_validator
```

## Android SDK Location

```bash
flutter config --android-sdk "<path-to-android-sdk>"
```

Add `<path-to-android-sdk>/platform-tools` to `PATH` to use `adb` from the terminal. See [Getting Started](Getting-Started.md).

## Gradle

Updating Gradle / AGP versions and clearing Gradle caches: see [Update Gradle Version](Update-Gradle.md).
