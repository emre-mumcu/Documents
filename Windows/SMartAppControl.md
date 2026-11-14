Uygulama Denetimi ilkesi bu dosyayı engelledi. (0x800711C7)

Smart App Control (SAC), Windows 11'de imzasız veya güvenilir olarak tanınmayan DLL’leri engeller. Derleme sırasında oluşan bin\Debug altındaki dosyalar, özellikle yerel (native) kütüphaneler ve yeni derlenmiş ikililer, sık sık bu engele takılır.

Çözüm seçenekleri (kolaydan zora):

# Smart App Control’ü kapatmak (geliştirici makinelerinde en pratik yol)

Ayarlar → Gizlilik ve güvenlik → Windows Güvenliği → Uygulama ve tarayıcı denetimi → Akıllı Uygulama Denetimi ayarları → Kapalı.

**Dikkat: Bir kez kapatınca tekrar açmak için Windows’u sıfırlamanız gerekir (yeniden açılamaz). Eğer SAC “Değerlendirme” modundaysa, zaten otomatik olarak kapanabilir.**

# Geliştirme için Dev Drive kullanmak

Windows 11'deki Dev Drive (ReFS tabanlı), güvenilir geliştirici birimi olarak işaretlenebilir ve derleme çıktılarında SAC/Defender taramalarını azaltır. Projeyi (A: sürücüsü ayrı bir sürücü ise) Dev Drive olarak biçimlendirilmiş bir birime taşımak işe yarayabilir.

# Dosyanın engelini kaldırmak (Mark of the Web)

Dosya internetten indirilmiş bir pakete aitse, PowerShell’de şunu deneyin:
   Get-ChildItem -Recurse "A:\AIStore\WordBank" -Include *.dll | Unblock-File

SAC için genellikle yetmez ama MOTW kaynaklı engelleri temizler.

NuGet önbelleğini ve çıktıyı temizleyip yeniden derlemek
   dotnet nuget locals all --clear
   Remove-Item -Recurse -Force .\src\WordBank.Api\bin, .\src\WordBank.Api\obj
   dotnet restore
   dotnet build

Resmî NuGet paketi imzalı geldiği için bazen bozuk veya değiştirilmiş bir kopya sorunu çözülür.

# Alternatif: Yönetilen SQLite sağlayıcısı

SQLitePCLRaw.batteries_v2 yerel e_sqlite3.dll kullanır. Sorun devam ederse Microsoft.Data.Sqlite.Core + SQLitePCLRaw.bundle_e_sqlite3 yerine sistem SQLite’ını kullanan SQLitePCLRaw.provider.winsqlite3 paketine geçmeyi düşünebilirsiniz (Windows’ta yerleşik winsqlite3.dll imzalıdır, SAC sorun çıkarmaz). Örnek:
   SQLitePCL.raw.SetProvider(new SQLitePCL.SQLite3Provider_winsqlite3());