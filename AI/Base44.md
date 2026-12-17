# Base44

Base44 üzerinde oluşturulan bir uygulamanın kaynak kodunu CLI ile yerel ortama almak (eject) ve çalıştırmak için kullanılan adımlar.

## Kurulum ve Eject

```bash
# Base44 CLI'yi kur (veya en güncel sürüme yükselt)
npm install -g base44@latest

# Base44 hesabına giriş yap
base44 login

# Projenin kaynak kodunu yerel klasöre çıkar
base44 eject
```

## Yerel Çalıştırma

```bash
npm install
npm run dev
```

## Bağımlılıklar

Base44'ten alınan kod genellikle tamamen bağımsız değildir. Çoğu projede şu Base44 servislerine bağımlılık bulunur:

* `@base44/sdk`
* Base44 authentication
* Base44 entities
* Base44 functions

Uygulamayı Base44 dışında barındırmak için bu bağımlılıkların kendi altyapınızla (kimlik doğrulama, veritabanı, sunucu fonksiyonları) değiştirilmesi gerekir.

## Faydalı Harici API'ler

* [TMDB API (The Movie Database)](https://developer.themoviedb.org/)
* [OMDb API (Open Movie Database)](https://www.omdbapi.com/)

## References

* https://www.npmjs.com/package/base44
