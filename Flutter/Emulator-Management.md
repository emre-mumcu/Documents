
# Android Emulator içine dosya göndermek:

Adım 1: Android Emulator'ü başlat.

Adım 2: Bilgisayarında terminal veya CMD aç.

Adım 3: Şu komutu çalıştır: 

```bash
adb push dosya.json /sdcard/Download/
```

Adım 4: Dosyanın kopyalandığını kontrol etmek için: 

```bash
adb shell ls /sdcard/Download/
```

# Flutter Emulator Yönetimi

Flutter ile Android Emulator'ü terminalden açabilir, kapatabilir, yeniden başlatabilir, uygulama yükleyebilir, dosya gönderebilir ve silebilirsin.

1. Emulator yönetimi

```bash
# mevcut emülatörleri listele:
flutter emulators

# mevcut emülatörü başlat:
flutter emulators --launch emulator_id
flutter emulators --launch Pixel_8_API_35

# çalışan emülatörleri listele:
flutter devices

# emülatörü kapat:
adb emu kill

# emülatörü yeniden başlatmak için:
adb emu kill
flutter emulators --launch Pixel_8_API_35
```

2. ADB ile cihaz yönetimi

```bash
# ADB bağlantısını kontrol et:
adb devices

# emülatöre bağlan:
adb connect 127.0.0.1:5555

# emülatörün Android sürümünü öğren:
adb shell getprop ro.build.version.release

# emülatörün modelini öğren:
adb shell getprop ro.product.model

# emülatörün terminaline gir:
adb shell
```

3. Emülatöre dosya ekleme

```bash
# Bilgisayarından emülatöre dosya gönder:
adb push dosya.txt /sdcard/Download/
adb push image.png /sdcard/Pictures/

# Bir klasör gönder:
adb push ./assets /sdcard/Download/assets

# Emülatörden bilgisayara dosya çek:
adb pull /sdcard/Download/dosya.txt ./
```

4. Emülatörden dosya silme

```bash
# Tek dosya sil:
adb shell rm /sdcard/Download/dosya.txt

# Klasör sil:
adb shell rm -r /sdcard/Download/assets

# Download klasörünü listele:
adb shell ls /sdcard/Download/

# Dosya oluştur:
adb shell touch /sdcard/Download/test.txt

# Dosya içeriğini görüntüle:
adb shell cat /sdcard/Download/test.txt
```

5. Uygulama yükleme ve silme

```bash
# APK yükle:
adb install app-release.apk

# Uygulamayı güncelle:
adb install -r app-release.apk

# Yüklü uygulamaları listele:
adb shell pm list packages

# Uygulamayı kaldır:
adb uninstall com.example.myapp

# Uygulamayı başlat:
adb shell monkey -p com.example.myapp 1
```

6. Flutter komutlarıyla uygulamayı yönetme

```bash
# Proje dizininde:
flutter run

# Hot reload:
r

# Hot restart:
R

# Uygulamayı durdur:
q

# APK oluştur:
flutter build apk

# Emülatörde çalışan uygulamayı logla:
flutter logs
```

7. Ekran görüntüsü ve ekran kaydı

```bash
# Ekran görüntüsü al:
adb shell screencap -p /sdcard/screenshot.png

# Bilgisayara indir:
adb pull /sdcard/screenshot.png ./

# Ekran kaydı başlat:
adb shell screenrecord /sdcard/video.mp4

# Kaydı durdurmak için Ctrl + C kullan.
```

8. En önemli komutların özeti

İşlem	                Komut
Emulator listele	    flutter emulators
Emulator aç	            flutter emulators --launch ID
Emulator kapat	        adb emu kill
Cihazları listele	    flutter devices
Dosya gönder	        adb push
Dosya indir	            adb pull
Dosya sil	            adb shell rm
APK yükle	            adb install
APK kaldır	            adb uninstall
Ekran görüntüsü	        adb shell screencap
Logları göster	        flutter logs