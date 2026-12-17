# Encryption & Decryption — Temel Kavramlar

## 1. Temel Fikir

```text
Plaintext  →  [Encryption]  →  Ciphertext
"Merhaba"                      "x7Kp2m..."

Ciphertext →  [Decryption]  →  Plaintext
"x7Kp2m..."                    "Merhaba"
```

Şifreleme temelde matematiğe dayanır: veriyi öyle bir dönüşüme uğratırsın ki anahtarı olmayan biri geri döndüremesin.

## 2. Symmetric vs Asymmetric

### Symmetric (Simetrik) — Tek Anahtar

Şifrelemek ve çözmek için aynı anahtar kullanılır.

```text
Ali → [AES key ile şifrele] → "x7Kp..." → Ayşe → [aynı AES key ile çöz] → orijinal
```

* Hızlıdır, büyük veri için idealdir.
* Sorun: Anahtarı karşı tarafa güvenli şekilde nasıl ileteceksin?
* Örnekler: AES, ChaCha20 (DES/3DES artık güvenli kabul edilmez).

### Asymmetric (Asimetrik) — Çift Anahtar

Public key ile şifrelersin, private key ile çözersin. Public key private key'den türetilir, ancak tersi pratikte imkânsızdır.

```text
Ali → [Ayşe'nin public key'i ile şifrele] → "x7Kp..." → Ayşe → [kendi private key'i ile çöz]
```

* Yavaştır, küçük veri (ör. anahtarlar) için kullanılır.
* Anahtar dağıtım problemi yok: public key herkese açık olabilir.
* Private key ile **imzalama**, public key ile **imza doğrulama** da yapılır.
* Örnekler: RSA, ECC (ECDH, ECDSA, Ed25519), ElGamal.

### Pratikte İkisi Birlikte Kullanılır

HTTPS tam olarak bunu yapar: asimetrik yöntemlerle anahtar paylaşılır, simetrik algoritma ile veri şifrelenir.

```text
HTTPS bağlantısı:
1. Asimetrik yöntemle (ECDHE anahtar değişimi + sertifika) ortak AES anahtarı oluştur
2. Veriyi AES ile şifrele/çöz (symmetric)
```

## 3. Block Cipher vs Stream Cipher

### Block Cipher

Veriyi sabit boyutlu bloklara böler, her bloğu şifreler.

```text
"Merhaba Dünya" → [16 byte'lık bloklar] → her blok ayrı şifrelenir
```

AES bir block cipher'dır: blok boyutu 128 bit (16 byte); anahtar uzunluğu 128, 192 veya 256 bit olabilir.

### Stream Cipher

Veriyi bit bit / byte byte şifreler, blok beklemez (bir anahtar akışı üretip veriyle XOR'lar).

```text
"M" → şifrele → "x"
"e" → şifrele → "7"
"r" → şifrele → "K"
```

ChaCha20 bir stream cipher'dır; AES donanım hızlandırması olmayan düşük güçlü cihazlarda AES'ten hızlıdır.

## 4. AES ve Modları

AES (Advanced Encryption Standard) bugün en yaygın simetrik algoritmadır. Ancak AES tek başına yalnızca 16 byte'lık tek bir bloğu şifreler. Büyük veriyi şifrelemek için bir **mod** seçmek gerekir.

| Mod | Açıklama |
|---|---|
| **ECB** (Electronic Codebook) | **Kullanma.** Aynı plaintext bloğu → hep aynı ciphertext bloğu. Desen sızdırır: `"AAAA AAAA AAAA AAAA"` → `"X7K2 X7K2 X7K2 X7K2"` |
| **CBC** (Cipher Block Chaining) | Her blok, bir önceki şifreli blokla XOR'lanır. ECB'nin desen sorununu çözer ama rastgele IV gerektirir, paralel şifrelenemez ve tek başına bütünlük sağlamaz (padding oracle saldırıları). |
| **CTR** (Counter) | Bir sayacı şifreleyip plaintext ile XOR'lar; AES'i stream cipher'a dönüştürür. Paralel işlenebilir. |
| **GCM** (Galois/Counter Mode) | **Bugünün standardı.** CTR modunun üzerine authentication ekler (AEAD). Hem şifreler hem de verinin değiştirilmediğini garanti eder. |

```text
GCM çıktısı:
├── Ciphertext  (şifrelenmiş veri)
└── Auth Tag    (16 byte — "bu veri değiştirilmedi" garantisi)
```

## 5. IV ve Nonce

IV (Initialization Vector) veya Nonce (Number used once) şifrelemeye rastgelelik katar.

Neden gerekli: Aynı key ile aynı plaintext her seferinde farklı ciphertext üretmeli.

```text
IV olmadan:
"Merhaba" + key       → her zaman "x7Kp2m"   ← saldırgan deseni görür

IV ile:
"Merhaba" + key + IV₁ → "x7Kp2m"
"Merhaba" + key + IV₂ → "9qRs4n"             ← tamamen farklı
```

* IV gizli değildir; ciphertext ile birlikte saklanır. Gizli olan yalnızca key'dir.
* Nonce asla tekrar kullanılmamalıdır: GCM'de aynı key + aynı nonce ile iki farklı mesaj şifrelenirse güvenlik tamamen çöker. GCM için 12 byte rastgele nonce kullanılır.

## 6. Hashing — Şifreleme Değil

Hash fonksiyonları tek yönlüdür, geri döndürülemez.

```text
"Merhaba"     → SHA-256 → "7fdc9f47..."   ✅
"7fdc9f47..." → SHA-256 → ???             ❌ imkânsız
```

Nerelerde kullanılır:

* Şifre saklama (bcrypt, Argon2 gibi yavaş hash / KDF fonksiyonlarıyla)
* Dosya bütünlük kontrolü (SHA-256)
* Dijital imzalar (imzalanan, verinin hash'idir)
* PBKDF2 ile şifreden anahtar türetme

Şifre saklamak için AES kullanılmaz, hash kullanılır. Çünkü şifreyi plaintext'e geri döndürmen gerekmez; yalnızca "girilen şifre doğru mu?" sorusunu yanıtlarsın. MD5 ve SHA-1 artık güvenli kabul edilmez.

## 7. MAC ve Authentication

MAC (Message Authentication Code) verinin değiştirilmediğini ve doğru anahtara sahip biri tarafından üretildiğini kanıtlar.

```text
Veri + Key → HMAC → "a3f8..."

Karşı taraf aynı hesaplamayı yapar:
Veri + Key → HMAC → "a3f8..."  ← eşleşti, veri sağlam
                  → "b2e9..."  ← farklı, veri değiştirilmiş!
```

GCM'deki Auth Tag tam olarak budur: şifreleme ve authentication tek adımda.

## 8. PBKDF2, bcrypt, Argon2 — Key Derivation

İnsan tarafından hatırlanabilen şifreyi kriptografik anahtara (veya saklanabilir hash'e) dönüştürür. Her şifre için rastgele bir **salt** kullanılır.

Düz hash yeterli değildir çünkü çok hızlıdır:

```text
MD5("123456")    → ~1 nanosaniye  ← saldırgan saniyede milyarlarca deneme yapabilir
PBKDF2("123456") → ~100 ms+       ← her deneme pahalı, brute-force pratikte zorlaşır
```

| Algoritma | Özellik |
|---|---|
| PBKDF2 | İterasyon sayısı ayarlanır, yaygın ve standart (ör. .NET `Rfc2898DeriveBytes.Pbkdf2`) |
| bcrypt | Sabit, küçük bellek kullanımı; eski ama hâlâ güvenli |
| Argon2 (Argon2id) | Hem CPU hem bellek yoğun, modern öneri |

## 9. TLS/HTTPS — Hepsinin Bir Arada Kullanımı

```text
a. Sertifika doğrulama    → Asymmetric (RSA/ECDSA imzaları)
b. Anahtar değişimi       → (EC)Diffie-Hellman
c. Veri şifreleme         → Symmetric (AES-GCM veya ChaCha20-Poly1305)
d. Bütünlük kontrolü      → AEAD (GCM Auth Tag / Poly1305)
```

## Özet

| Kavram        | Ne Yapar                 | Örnek          |
| ------------- | ------------------------ | -------------- |
| Symmetric     | Tek key ile şifrele/çöz  | AES            |
| Asymmetric    | Public/private key çifti | RSA, ECC       |
| Block Cipher  | Blok blok şifreler       | AES            |
| Stream Cipher | Byte byte şifreler       | ChaCha20       |
| IV / Nonce    | Rastgelelik katar        | GCM nonce      |
| Hash          | Tek yönlü dönüşüm        | SHA-256        |
| MAC           | Bütünlük garantisi       | HMAC, GCM tag  |
| KDF           | Şifreden key türetir     | PBKDF2, Argon2 |

## Kaynaklar

* [OpenSSL komutları](OpenSSL.md)
* <https://cheatsheetseries.owasp.org/cheatsheets/Password_Storage_Cheat_Sheet.html>
* <https://learn.microsoft.com/en-us/dotnet/standard/security/cryptography-model>
* <https://developer.mozilla.org/en-US/docs/Web/API/SubtleCrypto>
