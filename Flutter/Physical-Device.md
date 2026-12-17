# How to Use Physical Device as Emulator

Instead of a virtual emulator, you can run and debug your Flutter app directly on a physical Android device.

## Install Google USB Driver (Windows)

Open Android Studio and install **Google USB Driver** from **SDK Manager > SDK Tools**. (Not needed on macOS/Linux. Some manufacturers such as Samsung provide their own OEM USB drivers.)

## Set Up Your Device for Development

1.  Enable Developer Options on your Android device:
    **Settings > About phone** > tap **Build number** (on some devices *OS version*) 7 times.

2.  Enable USB Debugging:
    **Settings (or Additional settings) > Developer options** > turn on **USB debugging** (and **Install via USB** if your device has it).

3.  Connect your device to your computer via USB and allow the RSA key / USB debugging prompt on the device screen.

## Connect Your Device

Verify that the device is connected:

```bash
flutter devices
adb devices
```

**NOTE:** If the device is not detected, disconnect unnecessary USB devices (flash drives, USB disks, card readers, etc.), try another cable/port and run `adb kill-server` followed by `adb devices`.

## Wireless Debugging (Android 11+)

1. Device and computer must be on the same Wi-Fi network.
2. **Developer options > Wireless debugging** > turn on, then select **Pair device with pairing code**.
3. Pair and connect from the computer:

```bash
adb pair <device-ip>:<pairing-port>     # enter the pairing code
adb connect <device-ip>:<port>          # port shown on the Wireless debugging screen
flutter devices
```

Android Studio can also pair the device via **Device Manager > Pair Devices Using Wi-Fi**.

## Run the Project

```bash
flutter run -d <device-id>
```

Or select your physical device from the device list in Android Studio / VS Code.
