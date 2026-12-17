# Flutter Uygulamasını Xcode ve iPhone'da Çalıştırmak

Mac'e Xcode (App Store'dan), CocoaPods ve Flutter kurulu olmalı. Kontrol için:

```bash
flutter doctor -v
sudo xcodebuild -license accept
xcodebuild -runFirstLaunch
```

Projeyi klonla ve bağımlılıkları yükle:

```bash
git clone https://github.com/<kullanici>/<proje>.git
cd <proje>
flutter pub get
cd ios && pod install && cd ..   # yalnızca projede Podfile varsa (Swift Package Manager kullanan projelerde gerekmez)
```

## İmzalamayı Ayarla

```bash
# Projeyi Xcode'da aç (.xcodeproj değil, .xcworkspace açılmalı)
open ios/Runner.xcworkspace
```

1. Xcode → Settings → Accounts'tan Apple kimliğinle giriş yap.
2. **Runner** hedefinde **Signing & Capabilities** sekmesinde Team olarak kendi adını (Personal Team) seç.
3. Bundle Identifier (ör. `com.example.app`) başka biri tarafından alınmışsa Xcode hata verir. O zaman sonuna bir ek yap (ör. `com.example.app.dev`).

## Simulator'da Çalıştır

```bash
open -a Simulator
flutter devices
flutter run
```

## iPhone'u Hazırla

1. iPhone'u kabloyla Mac'e bağla ve "Bu bilgisayara güven" de.
2. Ayarlar → Gizlilik ve Güvenlik → **Geliştirici Modu**'nu aç (iOS 16 ve sonrası); telefon yeniden başlar.

## Çalıştır

```bash
flutter devices           # iPhone listede görünmeli
flutter run               # debug
flutter run --release     # release
```

İlk açılışta iPhone "Güvenilmeyen geliştirici" uyarısı verebilir. Ayarlar → Genel → VPN ve Cihaz Yönetimi'nde kendi Apple kimliğine güven.

## Sınırlamalar (Ücretsiz Apple Hesabı)

- Ücretsiz hesapla yüklenen uygulama 7 gün sonra açılmaz; Mac'ten tekrar `flutter run` ile yüklemen gerekir.
- Aynı anda en fazla 3 uygulama yüklenebilir.
- App Store / TestFlight dağıtımı için ücretli Apple Developer Program üyeliği gerekir.

## Referanslar

- [iOS setup (Flutter)](https://docs.flutter.dev/install)
- [Build and release an iOS app](https://docs.flutter.dev/deployment/ios)
