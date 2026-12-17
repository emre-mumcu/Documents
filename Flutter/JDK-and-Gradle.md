# JDK and Gradle Configuration

Gradle Build Tool is a fast, dependable, and adaptable open-source build automation tool with an elegant and extensible declarative build language.

Gradle runs on the Java Virtual Machine (JVM), which is provided by a JDK or JRE. Each Gradle version supports a specific range of JVM versions:

- **Gradle 9.x** requires **JVM 17 or later** to run the Gradle daemon.
- Gradle 8.x runs on JVM 8 – 24 (depending on the minor version).
- Very new JDKs are supported only by recent Gradle versions; check the matrix below before upgrading the JDK.

To check the Gradle version used by the wrapper, open `android/gradle/wrapper/gradle-wrapper.properties` in the project and look at the `distributionUrl` line. See [Update Gradle Version](Update-Gradle.md) for upgrading.

- [Compatibility Matrix](https://docs.gradle.org/current/userguide/compatibility.html#java)
- [Gradle Wrapper](https://docs.gradle.org/current/userguide/gradle_wrapper.html#sec:upgrading_wrapper)
- [Android Gradle Plugin / Gradle / JDK compatibility](https://developer.android.com/build/releases/about-agp)

## Android Studio Java Development Kit

The JetBrains Runtime (JBR) is an enhanced JDK distributed with Android Studio. It is deployed with and used to test Android Studio, and includes enhancements for optimal Android Studio usage. To make sure the JBR is used instead of another JDK, don't set the `STUDIO_JDK` environment variable.

The startup scripts for Android Studio look for a JVM in the following order:

1. `STUDIO_JDK` environment variable
2. `studio.jdk` directory (in the Android Studio distribution)
3. `jbr` directory (JetBrains Runtime) in the Android Studio distribution (**recommended**)
4. `JDK_HOME` environment variable
5. `JAVA_HOME` environment variable
6. `java` executable in the `PATH` environment variable

If you run Gradle from the Android Studio UI, the JDK set in the Android Studio settings is used to run Gradle.

If you run Gradle in a terminal, either inside or outside Android Studio, the `JAVA_HOME` environment variable (if set) determines which JDK runs the Gradle scripts. If `JAVA_HOME` is not set, the `java` command on your `PATH` is used. Setting `JAVA_HOME` is described [below](#install-a-separate-jdk-and-set-java_home).

For the most consistent results, set `JAVA_HOME` and the Gradle JDK in Android Studio to the same JDK.

Flutter uses the JDK bundled with Android Studio by default. You can point Flutter to another JDK with:

```bash
flutter config --jdk-dir "<path-to-jdk>"
flutter doctor -v   # shows the Java binary used by Flutter
```

## Gradle JDK Configuration in Android Studio

To modify the Gradle JDK of an existing project, open Android Studio and select:

* **File > Settings > Build, Execution, Deployment > Build Tools > Gradle** (Windows / Linux)
* **Android Studio > Settings > Build, Execution, Deployment > Build Tools > Gradle** (macOS)

Be aware that there are multiple JDKs in play:

1. **JDK that runs Android Studio**: let it default to the JetBrains Runtime (JBR) that comes with Android Studio.
2. **JDK that runs Gradle**: set it in Android Studio for Studio builds, or via `org.gradle.java.home` in `gradle.properties` (defaults to `JAVA_HOME`) for shell builds.
3. **Toolchain JDK**: the default for source and target levels, and the JDK used to run unit tests. Prefer a Java toolchain over `sourceCompatibility`, `targetCompatibility` and `jvmTarget`:

```kotlin
// android/app/build.gradle.kts
kotlin {
    jvmToolchain(17)
}
```

## Install a Separate JDK and Set JAVA_HOME

The bundled JBR is enough in most cases. Install a separate JDK (for example [Eclipse Temurin](https://adoptium.net/)) when you need to build from the command line with a specific version.

```powershell
# Windows (winget)
winget install EclipseAdoptium.Temurin.17.JDK
```

```bash
# macOS (Homebrew)
brew install --cask temurin@17
/usr/libexec/java_home -V     # list installed JDKs
```

### Set the JAVA_HOME Environment Variable (Windows)

1. Open the Start Menu, search for "Environment Variables", and select **Edit the system environment variables**.
2. In the System Properties window, click the **Environment Variables** button.
3. Under **System variables**, click **New**:
    - Variable name: `JAVA_HOME`
    - Variable value: path to your JDK directory (e.g., `C:\Program Files\Eclipse Adoptium\jdk-17.0.x-hotspot`)
4. Click **OK** to save the new variable.

Or with PowerShell (machine scope, run as administrator):

```powershell
[Environment]::SetEnvironmentVariable("JAVA_HOME", "C:\Program Files\Eclipse Adoptium\jdk-17.0.x-hotspot", "Machine")
```

### Add JAVA_HOME to the PATH Variable

1. In the Environment Variables window, under **System variables**, select **Path** and click **Edit**.
2. Click **New** and add `%JAVA_HOME%\bin`.
3. Click **OK** to close all the windows.

### macOS / Linux

```bash
# ~/.zshrc or ~/.bashrc
export JAVA_HOME=$(/usr/libexec/java_home -v 17)   # macOS
# export JAVA_HOME=/usr/lib/jvm/java-17-openjdk-amd64   # Linux (Debian/Ubuntu)
export PATH="$JAVA_HOME/bin:$PATH"
```

### Verify

Open a new terminal and run:

```bash
java -version
echo $JAVA_HOME        # macOS / Linux
echo $env:JAVA_HOME    # PowerShell
```
