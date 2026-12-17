# Update Gradle Version

Flutter warns when the Gradle, Android Gradle Plugin (AGP) or Kotlin versions of a project are too old. Gradle and AGP work as a pair: if you upgrade one, you usually need to upgrade the other. Check the [AGP / Gradle compatibility table](https://developer.android.com/build/releases/about-agp) before choosing versions, and make sure the JDK used by Gradle is supported (see [Android Studio JDK and Gradle Configuration](JDK-and-Gradle.md)).

> The easiest way is often to let Android Studio do it: open the `android` folder as a project and use **Tools > AGP Upgrade Assistant**.

## Step 1: Update the Gradle Wrapper

This changes the version of Gradle itself.

Open `android/gradle/wrapper/gradle-wrapper.properties` and change the version in the `distributionUrl` line:

```properties
# before
distributionUrl=https\://services.gradle.org/distributions/gradle-8.9-all.zip
# after
distributionUrl=https\://services.gradle.org/distributions/gradle-9.5.0-all.zip
```

Or from the `android` folder:

```bash
./gradlew wrapper --gradle-version 9.5.0
```

## Step 2: Update the Android Gradle Plugin (AGP)

Open `android/settings.gradle.kts` (or `android/settings.gradle`; in very old projects `android/build.gradle`) and change the `com.android.application` version:

```kotlin
// settings.gradle.kts
plugins {
    id("dev.flutter.flutter-plugin-loader") version "1.0.0"
    id("com.android.application") version "9.3.1" apply false
    id("org.jetbrains.kotlin.android") version "2.4.20" apply false
}
```

```groovy
// settings.gradle
id "com.android.application" version "9.3.1" apply false
```

The versions above are the defaults of the Flutter 3.50 project template. To see the versions your own Flutter SDK uses, create an empty project (`flutter create`) and look at the same files. Minimum Gradle versions per AGP version:

| AGP | Minimum Gradle |
| --- | --- |
| 9.5, 9.4 | 9.6.0 |
| 9.3 | 9.5.0 |
| 9.2 | 9.4.1 |
| 9.1 | 9.3.1 |
| 9.0 | 9.1.0 |
| 8.13, 8.12, 8.11 | 8.13 |
| 8.9, 8.10 | 8.11.1 |
| 8.7 | 8.9 |

> **AGP 9.0+** has built-in Kotlin support, and apps that still apply the `kotlin-android` plugin in `app/build.gradle(.kts)` can fail to build. The Flutter migrator adds `android.builtInKotlin=false` to `gradle.properties` as a temporary solution. To switch to built-in Kotlin (Flutter 3.47+), remove the plugin and set it to `true`. See the [Flutter migration guide](https://docs.flutter.dev/release/breaking-changes/migrate-to-built-in-kotlin/for-app-developers).

## Step 3: Clean and Rebuild

After changing these files, clear the old build data:

```bash
flutter clean
flutter pub get
flutter run
```

Android Studio / Gradle downloads the new Gradle version automatically on the next build (this may take a while).

## Clearing Caches

1. **Project clean** (regularly): `flutter clean` deletes the project's `build/` folder.
2. **Gradle cache** (when builds behave strangely): close Android Studio and delete the global Gradle folder. It only contains downloaded tools and caches, not your code. The next build downloads everything again and takes longer.

    ```powershell
    Remove-Item -Recurse -Force "$env:USERPROFILE\.gradle\caches"   # Windows
    ```

    ```bash
    rm -rf ~/.gradle/caches   # macOS / Linux
    ```

3. **Android Studio caches**: **File > Invalidate Caches...**, select all checkboxes and click **Invalidate and Restart**.

## Quick Bypass

If you just want to run the app without fixing the versions right now, use the flag mentioned in the warning:

```bash
flutter run --android-skip-build-dependency-validation
```

This doesn't fix the problem, it only hides the warning. Prefer the steps above to keep the project up to date.

## References

* <https://developer.android.com/build/releases/about-agp>
* <https://docs.flutter.dev/release/breaking-changes/migrate-to-built-in-kotlin>
