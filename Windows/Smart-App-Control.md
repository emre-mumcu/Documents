# Akıllı Uygulama Denetimi (Smart App Control) Derleme Hatası

```text
Uygulama Denetimi ilkesi bu dosyayı engelledi. (0x800711C7)
An Application Control policy has blocked this file. (0x800711C7)
```

Smart App Control (SAC), Windows 11'de imzasız veya güvenilir olarak tanınmayan uygulama ve DLL'leri engeller. Derleme sırasında oluşan `bin\Debug` altındaki dosyalar, özellikle yerel (native) kütüphaneler ve yeni derlenmiş ikililer, sık sık bu engele takılır.

Çözüm seçenekleri (kolaydan zora):

## 1. Smart App Control'ü Kapatmak

Geliştirici makinelerinde en pratik yol:

**Ayarlar → Gizlilik ve güvenlik → Windows Güvenliği → Uygulama ve tarayıcı denetimi → Akıllı Uygulama Denetimi ayarları → Kapalı**

> **Dikkat:** Eski Windows 11 sürümlerinde SAC bir kez kapatılınca Windows'u sıfırlamadan (temiz kurulum) yeniden açılamaz. Yeni sürümlerde (2025 sonrası güncellemeler) yeniden açılabilir. SAC "Değerlendirme" modundaysa, Windows tipik kullanım sırasında onu otomatik olarak kapatabilir.

## 2. Geliştirme İçin Dev Drive Kullanmak

Windows 11'deki Dev Drive (ReFS tabanlı) güvenilir geliştirici birimi olarak işaretlenebilir ve derleme çıktılarında Defender taramalarını azaltır (performans modu). Projeyi Dev Drive olarak biçimlendirilmiş bir birime taşımak işe yarayabilir.

**Ayarlar → Sistem → Depolama → Gelişmiş depolama ayarları → Diskler ve birimler → Dev Drive oluştur**

## 3. Dosyanın Engelini Kaldırmak (Mark of the Web)

Dosya internetten indirilmiş bir pakete aitse (ZIP içinden çıkarılmış DLL'ler gibi), PowerShell'de:

```powershell
Get-ChildItem -Recurse "C:\path\to\project" -Include *.dll | Unblock-File
```

SAC için genellikle yetmez ama MOTW kaynaklı engelleri temizler.

## 4. NuGet Önbelleğini ve Çıktıyı Temizleyip Yeniden Derlemek

Resmî NuGet paketleri imzalı geldiği için bozuk veya değiştirilmiş bir kopya varsa sorun bu şekilde çözülebilir:

```powershell
dotnet nuget locals all --clear
Remove-Item -Recurse -Force .\src\MyApp.Api\bin, .\src\MyApp.Api\obj
dotnet restore
dotnet build
```

bin/obj temizleme betikleri: bkz. [Bin-Obj-Folder-Locations](../Dotnet/Bin-Obj-Folder-Locations.md).

## 5. Alternatif: Windows'un Yerleşik SQLite Kütüphanesi

`SQLitePCLRaw.bundle_e_sqlite3` paketi yerel `e_sqlite3.dll` dosyasını kullanır. Sorun bu DLL'de devam ederse, `Microsoft.Data.Sqlite` yerine `Microsoft.Data.Sqlite.Core` + Windows'ta yerleşik ve imzalı `winsqlite3.dll` dosyasını kullanan `SQLitePCLRaw.provider.winsqlite3` paketine geçmeyi düşünebilirsin (SAC sorun çıkarmaz). Uygulama başlangıcında:

```cs
SQLitePCL.raw.SetProvider(new SQLitePCL.SQLite3Provider_winsqlite3());
```
