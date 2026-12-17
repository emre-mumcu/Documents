# Flutter Build Errors

## FAILURE: Build failed with an exception (JdkImageTransform / jlink)

You may get the following error while running a Flutter application with Java 21 or later (e.g., the JBR bundled with Android Studio Ladybug and newer):

```text
Launching lib\main.dart on sdk gphone64 x86 64 in debug mode...

FAILURE: Build failed with an exception.

* What went wrong:
Execution failed for task ':path_provider_android:compileDebugJavaWithJavac'.
> Could not resolve all files for configuration ':path_provider_android:androidJdkImage'.
   > Failed to transform core-for-system-modules.jar to match attributes {artifactType=_internal_android_jdk_image, org.gradle.libraryelements=jar, org.gradle.usage=java-runtime}.
      > Execution failed for JdkImageTransform: <android-sdk>\platforms\android-34\core-for-system-modules.jar.
         > Error while executing process <android-studio>\jbr\bin\jlink.exe with arguments {--module-path <user-home>\.gradle\caches\transforms-3\...\jmod --add-modules java.base --output <user-home>\.gradle\caches\transforms-3\...\jdkImage --disable-plugin system-modules}

BUILD FAILED in 7s

┌─ Flutter Fix ─────────────────────────────────────────────────────────────────────────────┐
│ [!] This is likely due to a known bug in Android Gradle Plugin (AGP) versions less than   │
│ 8.2.1, when                                                                               │
│   1. setting a value for SourceCompatibility and                                          │
│   2. using Java 21 or above.                                                              │
│ To fix this error, please upgrade your AGP version to at least 8.2.1. The version of AGP  │
│ that your project uses is likely defined in:                                              │
│ <project>\android\settings.gradle,                                                        │
│ in the 'plugins' closure (by the number following "com.android.application").            │
│  Alternatively, if your project was created with an older version of the templates, it  │
│ is likely in the buildscript.dependencies closure of the top-level build.gradle:          │
│ <project>\android\build.gradle,                                                           │
│ as the number following "com.android.tools.build:gradle:".                                │
└───────────────────────────────────────────────────────────────────────────────────────────┘
Error: Gradle task assembleDebug failed with exit code 1
```

### Fix

Upgrade AGP (at least 8.2.1), Gradle and Kotlin, and set Java 17 as source/target level. Edit the following files (see also [Update Gradle Version](Update-Gradle.md)):

* `android/app/build.gradle`
* `android/settings.gradle`
* `android/gradle/wrapper/gradle-wrapper.properties`

`android/app/build.gradle`

```groovy
android {
    ndkVersion "25.1.8937393"

    compileOptions {
        sourceCompatibility JavaVersion.VERSION_17
        targetCompatibility JavaVersion.VERSION_17
    }

    kotlinOptions {
        jvmTarget = 17
    }
}
```

`android/settings.gradle`

```groovy
id "com.android.application" version "8.3.2" apply false
id "org.jetbrains.kotlin.android" version "2.0.20" apply false
```

`android/gradle/wrapper/gradle-wrapper.properties`

```properties
distributionUrl=https\://services.gradle.org/distributions/gradle-8.10.2-all.zip
```

This is the first combination of versions reported to work in [flutter/flutter#156304](https://github.com/flutter/flutter/issues/156304); newer compatible versions work as well. Projects created with a current Flutter version already use newer versions and Kotlin DSL files (`*.gradle.kts`).

Alternatively, run Gradle with JDK 17 instead of the bundled JDK 21 (`flutter config --jdk-dir "<path-to-jdk-17>"`).

## References

* <https://github.com/flutter/flutter/issues/156304>
* <https://issuetracker.google.com/issues/294137077>
