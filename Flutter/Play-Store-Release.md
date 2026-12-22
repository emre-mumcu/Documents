# Flutter Uygulamasını İmzalama ve Google Play'de Yayınlama

Bu eğitimde bir Flutter uygulamasının Android sürümünü JKS (Java KeyStore) dosyasıyla imzalayıp Google Play Store'da yayınlamayı adım adım anlatıyorum. İmzalama üç iş görür:

- Uygulamanın geliştiricisini doğrular.
- Uygulamanın paketlendikten sonra değiştirilmediğini garanti eder.
- Güncellemelerin aynı geliştiriciden geldiğini kanıtlar. Farklı anahtarla imzalanmış bir sürüm, mevcut uygulamanın güncellemesi olarak kabul edilmez.

Genel akış:

```text
Flutter projesi (Dart kodu + android/ klasörü)
        │  flutter build appbundle --release
        ▼
Android App Bundle (.aab)  ──►  upload key (JKS) ile imzalanır
        │  Play Console'a yüklenir
        ▼
Google Play  ──►  app signing key ile cihaza özel APK'lar üretir ve imzalar
        ▼
Kullanıcının cihazı
```

## 1. Temel Kavramlar

| Kavram | Görevi |
| --- | --- |
| JKS / keystore | İmzalama anahtarlarını ve sertifikaları saklayan dosya (`upload-keystore.jks`) |
| Private key | İmzayı atan gizli anahtar; asla paylaşılmaz |
| Certificate | İmzayı doğrulamak için kullanılan açık sertifika |
| Alias | Keystore içindeki anahtarın adı (ör. `upload`) |
| `storePassword` / `keyPassword` | Keystore dosyasının ve içindeki anahtarın parolaları |
| `key.properties` | Keystore yolunu ve parolaları Gradle'a veren yerel dosya |
| Gradle | Android derleme ve imzalama aracı |
| AAB | Google Play'e yüklenen paket biçimi (Android App Bundle) |
| Upload key | Geliştiricide durur; AAB'yi Play'e yüklerken imzalar |
| App signing key | Google'da durur; kullanıcıya giden APK'ları imzalar |
| Play Console | Uygulamanın yönetildiği ve yayınlandığı Google paneli |

JKS dosyası kaynak kod değildir; uygulamanın dijital kimliğidir. Kaynak kodla birlikte depoya **eklenmez**.

## 2. Ön Koşullar

- Flutter SDK ve Android araçları kurulu olmalı: `flutter doctor` hatasız çıkmalı (bkz. [Getting Started](Getting-Started.md)).
- `keytool` komutu gerekir. JDK ile gelir; Android Studio'nun içindeki JBR'de de vardır. PATH'te değilse doğrudan çağırabilirsin:

```powershell
# Windows - Android Studio'nun JBR'si
& "C:\Program Files\Android\Android Studio\jbr\bin\keytool.exe" -help

# Flutter'ın kullandığı Java'nın yerini gösterir ("Java binary at:" satırı)
flutter doctor -v
```

JDK seçimi için bkz. [JDK and Gradle](JDK-and-Gradle.md).

## 3. Uygulama Kimliğini ve Sürümünü Ayarla

Yayından **önce** `applicationId` değerini kesinleştir. Play'de ilk yayından sonra değiştirilemez; değiştirirsen Play bunu yeni bir uygulama sayar.

`android/app/build.gradle.kts`:

```kotlin
android {
    namespace = "com.ornek.uygulamam"

    defaultConfig {
        applicationId = "com.ornek.uygulamam"
        // versionCode ve versionName pubspec.yaml'dan gelir
        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }
}
```

Sürüm numarası `pubspec.yaml` dosyasındadır:

```yaml
# versionName = 1.0.0, versionCode = 1
version: 1.0.0+1
```

Play'e yüklediğin her yeni paket için `+` sonrasındaki sayıyı (versionCode) artır. Aynı versionCode ile ikinci kez yükleme reddedilir.

## 4. Upload Keystore Oluştur

```powershell
# Windows (PowerShell)
keytool -genkeypair -v -keystore "$env:USERPROFILE\upload-keystore.jks" `
  -storetype JKS -keyalg RSA -keysize 2048 -validity 10000 -alias upload
```

```bash
# macOS / Linux
keytool -genkeypair -v -keystore ~/upload-keystore.jks \
  -storetype JKS -keyalg RSA -keysize 2048 -validity 10000 -alias upload
```

> PowerShell'de satır devamı için `` ` `` (backtick), bash'te `\` kullanılır. Komutu tek satıra da yazabilirsin.

Komut sırasıyla şunları sorar:

1. Keystore parolası (`storePassword`).
2. Ad, birim, kuruluş, şehir, ülke kodu gibi sertifika bilgileri.
3. Anahtar parolası (`keyPassword`). Enter'a basarsan keystore parolasıyla aynı olur.

`-validity 10000` yaklaşık 27 yıllık geçerlilik verir. Keystore'u proje klasörünün **dışında** tut.

Oluşan dosyayı kontrol et:

```bash
keytool -list -v -keystore ~/upload-keystore.jks -alias upload
```

Çıktıdaki SHA-1 ve SHA-256 parmak izleri, upload key'in kimliğidir.

## 5. key.properties Dosyasını Oluştur

`android/key.properties` (aynı klasörde `local.properties` bulunur):

```properties
storePassword=<store-password>
keyPassword=<key-password>
keyAlias=upload
storeFile=<keystore-yolu>/upload-keystore.jks
```

- Windows yollarında `/` ya da çift ters bölü (`\\`) kullan: `C:/Users/<kullanici>/upload-keystore.jks`.
- Göreli bir yol yazarsan `android/app` klasörüne göre çözülür.
- Bu dosya parola içerir; depoya **eklenmez** (bkz. [10. Güvenlik Kuralları](#10-güvenlik-kuralları)).

## 6. Gradle'da Release İmzasını Tanımla

Yeni Flutter projeleri Kotlin DSL kullanır: `android/app/build.gradle.kts`. Dosyanın başına keystore okuma kodunu, `android` bloğuna da imzalama ayarını ekle:

```kotlin
import java.io.FileInputStream
import java.util.Properties

plugins {
    // ... mevcut eklentiler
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
            // Şablondaki signingConfigs.getByName("debug") satırını bununla değiştir
            signingConfig = signingConfigs.getByName("release")
        }
    }
}
```

Flutter şablonu release derlemesini varsayılan olarak **debug anahtarıyla** imzalar. Bu satırı değiştirmezsen Play Console paketi "debug modunda imzalanmış" diyerek reddeder.

Eski (Groovy, `build.gradle`) projeler ile küçültme (`isMinifyEnabled`) ayarları için bkz. [Creating an App Bundle](App-Bundle.md).

## 7. Paketi Oluştur ve Doğrula

```bash
flutter clean        # isteğe bağlı: önceki derleme çıktısını temizler
flutter pub get
flutter build appbundle --release

# Sürümü komut satırından vermek istersen:
flutter build appbundle --release --build-name=1.0.1 --build-number=2
```

Çıktı:

```text
build/app/outputs/bundle/release/app-release.aab
```

Paketin doğru anahtarla imzalandığını kontrol et; parmak izleri 4. adımdaki değerlerle aynı olmalı:

```bash
keytool -printcert -jarfile build/app/outputs/bundle/release/app-release.aab
```

Sertifikada `CN=Android Debug` görüyorsan paket hâlâ debug anahtarıyla imzalanmıştır; 6. adımı kontrol et.

## 8. Google Play'de Yayınla

### Play App Signing

Google Play iki ayrı anahtar kullanır:

1. **Upload key (sende):** JKS dosyasındaki anahtar. AAB'yi imzalayıp Play'e yüklemek için kullanılır.
2. **App signing key (Google'da):** Google, yüklediğin AAB'den cihaza özel APK'lar üretir ve bunları bu anahtarla imzalar.

Ağustos 2021'den beri yeni uygulamaların AAB ile yayınlanması zorunludur; bu da Play App Signing'i zorunlu kılar. İlk sürümü yüklediğinde Google app signing key'i senin için oluşturur ve saklar. Bu düzenin avantajları:

- Asıl imza anahtarı Google'ın altyapısında korunur.
- Upload key kaybolsa ya da ele geçirilse bile sıfırlanabilir (bkz. [9. Upload Key Kaybolursa](#9-upload-key-kaybolursa)).
- Uygulamanın imzası tüm güncellemelerde aynı kalır.

### Yayın adımları

1. Play Console'da geliştirici hesabı aç ve **Uygulama oluştur** ile yeni uygulamayı ekle.
2. Mağaza kaydını hazırla: uygulama adı, kısa ve uzun açıklama, simge (512×512), öne çıkan görsel (1024×500) ve ekran görüntüleri.
3. **Uygulama içeriği** bölümündeki beyanları doldur: gizlilik politikası URL'si, veri güvenliği (Data safety), içerik derecelendirmesi, hedef kitle, reklam beyanı.
4. Bir test kanalında (dahili, kapalı veya açık test) yeni sürüm oluştur ve `app-release.aab` dosyasını yükle.
5. Testleri tamamla ve sürümü **Üretim (Production)** kanalına gönder; Google incelemesinden sonra yayına girer.

> 13 Kasım 2023'ten sonra açılan **kişisel** geliştirici hesaplarında üretime çıkmadan önce kapalı test zorunludur: en az 12 test kullanıcısı, 14 gün kesintisiz. Kurumsal hesaplarda bu şart yoktur.

> Google Play, uygulamanın güncel bir Android API seviyesini hedeflemesini (`targetSdk`) şart koşar ve bu şartı her yıl yükseltir. Flutter'ı güncel tutmak genellikle yeterlidir; güncel değeri [Target API level requirements](https://developer.android.com/google/play/requirements/target-sdk) sayfasından kontrol et.

### Firebase ve Google Sign-In için SHA parmak izi

Kullanıcıya giden uygulama Google'ın app signing key'iyle imzalandığı için Firebase, Google Sign-In ve Maps gibi servislere **app signing key**'in SHA-1/SHA-256 değerlerini de eklemen gerekir. Bu değerleri Play Console'da **Test ve yayınla → Uygulama bütünlüğü → Play uygulama imzalama** sayfasında bulursun. Yerel testler için upload key ve debug key parmak izleri de eklenebilir.

## 9. Upload Key Kaybolursa

Play App Signing kullanılan uygulamada (tüm yeni uygulamalar) upload key kaybolduğunda ya da sızdığında uygulama kaybolmaz; anahtar sıfırlanır:

1. Yeni bir upload keystore oluştur (4. adım).
2. Yeni anahtarın sertifikasını PEM biçiminde dışa aktar:

   ```bash
   keytool -export -rfc -keystore upload-keystore.jks -alias upload -file upload_certificate.pem
   ```

3. Play Console'da **Uygulama bütünlüğü → Play uygulama imzalama** sayfasından **Yükleme anahtarı sıfırlama isteği** gönder ve `.pem` dosyasını ekle.
4. Google isteği onaylar ve yeni anahtarın hangi tarihten itibaren geçerli olacağını bildirir. O tarihten sonra `key.properties` dosyasını yeni keystore'a göre güncelleyip yüklemeye devam edersin.

Play App Signing'e geçirilmemiş eski bir uygulamada imza anahtarı kaybolursa uygulama **güncellenemez**; yeni `applicationId` ile ayrı bir uygulama olarak yayınlamak gerekir. Bu yüzden anahtarın yedeği hayati önemdedir.

## 10. Güvenlik Kuralları

- JKS dosyasını ve parolalarını kaybetme; en az iki ayrı yerde (ör. şifreli yedek ve parola yöneticisi) sakla.
- `key.properties` ve `*.jks` dosyalarını GitHub gibi depolara gönderme. Flutter'ın `android/.gitignore` şablonunda bu kayıtlar vardır; eski projelerde kontrol et:

  ```gitignore
  key.properties
  **/*.keystore
  **/*.jks
  ```

- Yanlışlıkla gönderdiysen dosyayı silmek yetmez, git geçmişinde kalır: upload key sıfırlaması yap (9. adım) ve parolaları değiştir.
- Her yüklemede `versionCode` değerini artır.
- Release paketini debug anahtarıyla imzalama.
- `applicationId` değerini ilk yayından önce kesinleştir.
- CI/CD ortamında keystore'u ve parolaları dosya olarak değil, gizli değişken (secret) olarak ver.

## References

- [Flutter – Build and release an Android app](https://docs.flutter.dev/deployment/android)
- [Android – Sign your app](https://developer.android.com/studio/publish/app-signing)
- [Play Console Help – Use Play App Signing](https://support.google.com/googleplay/android-developer/answer/9842756)
- [Play Console Help – App testing requirements for new personal developer accounts](https://support.google.com/googleplay/android-developer/answer/14151465)
- [Android – Target API level requirements](https://developer.android.com/google/play/requirements/target-sdk)
