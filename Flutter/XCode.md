# Flutter uygulamasını XCode ve Simulator de açmak

Mac'e kur: Xcode (App Store'dan) ve Flutter. Sonra projeyi klonla:

```bash
git clone https://github.com/emre-mumcu/VokabelnGame.git
cd VokabelnGame
flutter pub get
```

**İmzalamayı ayarla:**

```bash
# projeyi Xcode'da aç:
open ios/Runner.xcworkspace 
```
Xcode → Settings → Accounts'tan Apple kimliğinle giriş yap.

Runner hedefinde Signing & Capabilities sekmesinde Team olarak kendi adını (Personal Team) seç.

Bundle Identifier net.mumcu.vokabeln başka biri tarafından alınmışsa Xcode hata verir. O zaman sonuna bir ek yap (ör. net.mumcu.vokabeln.dev).

**iPhone'u hazırla:**

iPhone'u kabloyla Mac'e bağla ve "Bu bilgisayara güven" de.
Ayarlar → Gizlilik ve Güvenlik → Geliştirici Modu'nu aç (iOS 16 ve sonrası); telefon yeniden başlar.

**Çalıştır:**

```bash
flutter devices           # iPhone listede görünmeli
flutter run --release     # ya da debug için: flutter run
```

İlk açılışta iPhone "Güvenilmeyen geliştirici" uyarısı verebilir. Ayarlar → Genel → VPN ve Cihaz Yönetimi'nde kendi Apple kimliğine güven.

**Sınırlamalar:**

Ücretsiz hesapla yüklenen uygulama 7 gün sonra açılmaz; Mac'ten tekrar flutter run ile yüklemen gerekir.
Aynı anda en fazla 3 uygulama yüklenebilir.