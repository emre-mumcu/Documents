# Flutter Emulator Yönetimi

Flutter ve `adb` ile Android Emulator'ü terminalden açabilir, kapatabilir, yeniden başlatabilir, uygulama yükleyebilir, dosya gönderebilir ve silebilirsin. `adb` komutunun çalışması için `<android-sdk>/platform-tools` klasörü PATH'te olmalıdır (bkz. [Getting Started](Getting-Started.md)).

## 1. Emulator Yönetimi

```bash
# Mevcut emülatörleri listele:
flutter emulators

# Emülatörü başlat:
flutter emulators --launch <emulator_id>
flutter emulators --launch Pixel_9_API_36

# Yeni emülatör oluştur:
flutter emulators --create --name Pixel_Test

# Çalışan cihaz/emülatörleri listele:
flutter devices

# Emülatörü kapat:
adb emu kill

# Emülatörü yeniden başlat:
adb emu kill
flutter emulators --launch Pixel_9_API_36

# Emülatörü doğrudan Android SDK ile başlat (temiz başlatma):
emulator -list-avds
emulator -avd Pixel_9_API_36 -wipe-data
```

## 2. ADB ile Cihaz Yönetimi

```bash
# ADB bağlantısını kontrol et:
adb devices

# Ağ üzerinden bir cihaza/emülatöre bağlan:
adb connect 127.0.0.1:5555

# Birden fazla cihaz varsa hedef seç:
adb -s emulator-5554 shell

# Android sürümünü öğren:
adb shell getprop ro.build.version.release

# Modeli öğren:
adb shell getprop ro.product.model

# Emülatörün terminaline gir:
adb shell
```

## 3. Emülatöre Dosya Gönderme / Alma

```bash
# Bilgisayardan emülatöre dosya gönder:
adb push dosya.json /sdcard/Download/
adb push image.png /sdcard/Pictures/

# Klasör gönder:
adb push ./assets /sdcard/Download/assets

# Dosyanın kopyalandığını kontrol et:
adb shell ls /sdcard/Download/

# Emülatörden bilgisayara dosya çek:
adb pull /sdcard/Download/dosya.txt ./
```

## 4. Emülatörde Dosya İşlemleri

```bash
# Tek dosya sil:
adb shell rm /sdcard/Download/dosya.txt

# Klasör sil:
adb shell rm -r /sdcard/Download/assets

# Dosya oluştur:
adb shell touch /sdcard/Download/test.txt

# Dosya içeriğini görüntüle:
adb shell cat /sdcard/Download/test.txt
```

## 5. Uygulama Yükleme ve Silme

```bash
# APK yükle:
adb install app-release.apk

# Uygulamayı güncelle (verileri koruyarak):
adb install -r app-release.apk

# Yüklü uygulamaları listele:
adb shell pm list packages
adb shell pm list packages | grep example

# Uygulama verilerini temizle:
adb shell pm clear com.example.myapp

# Uygulamayı kaldır:
adb uninstall com.example.myapp

# Uygulamayı başlat:
adb shell monkey -p com.example.myapp 1
```

## 6. Flutter Komutlarıyla Uygulamayı Yönetme

```bash
# Proje dizininde:
flutter run
flutter run -d emulator-5554

# flutter run çalışırken klavye kısayolları:
#   r  Hot reload
#   R  Hot restart
#   q  Uygulamayı durdur

# APK oluştur:
flutter build apk

# Çalışan uygulamanın loglarını göster:
flutter logs
adb logcat
```

## 7. Ekran Görüntüsü ve Ekran Kaydı

```bash
# Ekran görüntüsü al ve bilgisayara indir:
adb shell screencap -p /sdcard/screenshot.png
adb pull /sdcard/screenshot.png ./

# Flutter ile doğrudan:
flutter screenshot

# Ekran kaydı başlat (durdurmak için Ctrl + C):
adb shell screenrecord /sdcard/video.mp4
adb pull /sdcard/video.mp4 ./
```

## 8. Özet

| İşlem | Komut |
|---|---|
| Emulator listele | `flutter emulators` |
| Emulator aç | `flutter emulators --launch <ID>` |
| Emulator kapat | `adb emu kill` |
| Cihazları listele | `flutter devices` |
| Dosya gönder | `adb push` |
| Dosya indir | `adb pull` |
| Dosya sil | `adb shell rm` |
| APK yükle | `adb install` |
| APK kaldır | `adb uninstall` |
| Ekran görüntüsü | `adb shell screencap` / `flutter screenshot` |
| Logları göster | `flutter logs` / `adb logcat` |
