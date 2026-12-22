# Creating an App Bundle

To publish on the Play Store, you need to sign your app with a digital certificate.

Android uses two signing keys: upload and app signing.

1.  Developers upload an `.aab` (or `.apk`) file signed with an **upload key** to the Play Store.

    Android requires that all APKs be digitally signed with a certificate before they are installed on a device or updated. When releasing using Android App Bundles, you need to sign your app bundle with an upload key before uploading it to the Play Console.

2.  End users download APKs signed with the **app signing key**.

    With Play App Signing, Google manages and protects your app's signing key for you and uses it to sign optimized distribution APKs that are generated from your app bundles. Play App Signing stores your app signing key on Google's secure infrastructure and offers upgrade options to increase security.

## Create a Keystore

Use `keytool` (part of the JDK; Android Studio's bundled JBR also contains it under `jbr/bin`) to create an upload keystore:

```powershell
# Windows
keytool -genkey -v -keystore "$env:USERPROFILE\upload-keystore.jks" `
  -storetype JKS -keyalg RSA -keysize 2048 -validity 10000 -alias upload
```

```bash
# macOS / Linux
keytool -genkey -v -keystore ~/upload-keystore.jks \
  -storetype JKS -keyalg RSA -keysize 2048 -validity 10000 -alias upload
```

The tool prompts for the passwords and the certificate details. Keep the keystore file private and **do not** check it into source control; keep a backup, a lost upload key must be reset through the Play Console.

You can check and validate the keystore with:

```bash
keytool -list -v -keystore <path-to>/upload-keystore.jks
```

## Creating key.properties

The `key.properties` file stores the keystore path, passwords, and alias separately from the build files.

Add `key.properties` (and `*.jks`) to `.gitignore` so it is not committed to source control by accident.

Create a file named `key.properties` in the `android` folder (where `local.properties` is located):

```properties
storeFile=<path-to>/upload-keystore.jks
storePassword=<store-password>
keyAlias=upload
keyPassword=<key-password>
```

- `storePassword` is the password for the entire keystore file (the *Enter keystore password* prompt of `keytool`).
- `keyPassword` is the password for the specific key (alias) inside the keystore. Each key in the keystore can have its own password.

The keystore (`.jks` file) is a container that holds one or more keys. The `storePassword` secures the container itself; the `keyPassword` secures an individual key (identified by its alias).

> Use forward slashes (`/`) or escaped backslashes (`\\`) in `storeFile` on Windows.

## Modify the Gradle Build File

New Flutter projects use the Kotlin DSL (`android/app/build.gradle.kts`):

```kotlin
import java.util.Properties
import java.io.FileInputStream

plugins {
    // ...
}

val keystoreProperties = Properties()
val keystorePropertiesFile = rootProject.file("key.properties")
if (keystorePropertiesFile.exists()) {
    keystoreProperties.load(FileInputStream(keystorePropertiesFile))
}

android {
    // ...

    signingConfigs {
        create("release") {
            keyAlias = keystoreProperties["keyAlias"] as String
            keyPassword = keystoreProperties["keyPassword"] as String
            storeFile = keystoreProperties["storeFile"]?.let { file(it) }
            storePassword = keystoreProperties["storePassword"] as String
        }
    }

    buildTypes {
        release {
            signingConfig = signingConfigs.getByName("release")
            isMinifyEnabled = true
            isShrinkResources = true
            proguardFiles(getDefaultProguardFile("proguard-android-optimize.txt"), "proguard-rules.pro")
        }
    }
}

flutter {
    source = "../.."
}
```

Older projects use the Groovy DSL (`android/app/build.gradle`):

```groovy
plugins {
    // ...
}

def keystoreProperties = new Properties()
def keystorePropertiesFile = rootProject.file('key.properties')
if (keystorePropertiesFile.exists()) {
    keystoreProperties.load(new FileInputStream(keystorePropertiesFile))
}

android {
    // ...

    signingConfigs {
        release {
            keyAlias keystoreProperties['keyAlias']
            keyPassword keystoreProperties['keyPassword']
            storeFile keystoreProperties['storeFile'] ? file(keystoreProperties['storeFile']) : null
            storePassword keystoreProperties['storePassword']
        }
    }

    buildTypes {
        release {
            signingConfig = signingConfigs.release
            minifyEnabled true
            shrinkResources true
            proguardFiles getDefaultProguardFile('proguard-android-optimize.txt'), 'proguard-rules.pro'
        }
    }
}

flutter {
    source = "../.."
}
```

## Version Number

The app version is taken from `pubspec.yaml` (`version: 1.0.0+1` → `versionName` 1.0.0, `versionCode` 1). Increase the build number (`+N`) for every upload to the Play Store, or override it on the command line:

```bash
flutter build appbundle --build-name=1.0.1 --build-number=2
```

## Create the App Bundle

```bash
# Build AAB (required for new apps on the Play Store)
flutter build appbundle --release

# Build APK
flutter build apk --release
flutter build apk --split-per-abi   # smaller, ABI-specific APKs
```

Output files:

- `build/app/outputs/bundle/release/app-release.aab`
- `build/app/outputs/flutter-apk/app-release.apk`

## References

- [Build and release an Android app](https://docs.flutter.dev/deployment/android)
- [Sign your app](https://developer.android.com/studio/publish/app-signing)
- [Play Store Release (TR)](Play-Store-Release.md): step-by-step publishing tutorial
