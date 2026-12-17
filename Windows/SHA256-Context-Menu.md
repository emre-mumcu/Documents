# Sağ Tık Menüsüne "SHA256" Ekleme

Dosyaya sağ tıklandığında SHA-256 özetini hesaplayıp panoya kopyalayan ve mesaj kutusunda gösteren bağlam menüsü öğesi.

Hazır dosyalar:

* [get-file-hash-256.ps1](../Files/sha256-context-menu/get-file-hash-256.ps1): betik
* [get-file-hash-256.reg](../Files/sha256-context-menu/get-file-hash-256.reg): menü öğesini ekleyen kayıt defteri dosyası

## 1. Betiği Kopyalamak

[get-file-hash-256.ps1](../Files/sha256-context-menu/get-file-hash-256.ps1) dosyasını `C:\Scripts` klasörüne kopyalayın. Farklı bir klasör kullanırsanız aşağıdaki komutlardaki ve `.reg` dosyasındaki yolu da değiştirin.

> Betik Türkçe karakter içerdiği için **UTF-8 (BOM)** olarak kaydedilmiştir. Windows PowerShell 5.1, BOM olmayan dosyaları ANSI olarak okur ve karakterleri bozar.

## 2. Menü Öğesini Oluşturmak

Aşağıdaki iki yöntemden birini kullanın.

### PowerShell ile

```powershell
# Menü öğesi oluştur
$key = "HKCU:\Software\Classes\*\shell\ShowSHA256"
[void][Microsoft.Win32.Registry]::CurrentUser.CreateSubKey("Software\Classes\*\shell\ShowSHA256\command")
Set-ItemProperty -LiteralPath $key -Name "(Default)" -Value "SHA256 Hash Hesapla"

# İsteğe bağlı ikon
Set-ItemProperty -LiteralPath $key -Name "Icon" -Value "powershell.exe"

# Komut
Set-ItemProperty -LiteralPath "$key\command" -Name "(Default)" -Value 'powershell.exe -ExecutionPolicy Bypass -WindowStyle Hidden -File "C:\Scripts\get-file-hash-256.ps1" "%1"'
```

Kaldırmak için:

```powershell
Remove-Item -LiteralPath "HKCU:\Software\Classes\*\shell\ShowSHA256" -Recurse -Force
```

> Kayıt defteri yolundaki `*` karakteri joker karakter olarak yorumlanmasın diye `-LiteralPath` ve .NET kayıt defteri sınıfı kullanılır (`New-Item` komutunda `-LiteralPath` yoktur).

### .reg Dosyası ile

[get-file-hash-256.reg](../Files/sha256-context-menu/get-file-hash-256.reg) dosyasına çift tıklayın.

Kaldırmak için `.reg` dosyası:

```reg
Windows Registry Editor Version 5.00

[-HKEY_CURRENT_USER\Software\Classes\*\shell\ShowSHA256]
```

Windows 11'de öğe **Daha fazla seçenek göster** altında görünür (bkz. [Windows 11 Tweaks](Windows-11-Tweaks.md)).

## Komut Satırından Hash

```powershell
Get-FileHash .\dosya.iso -Algorithm SHA256
certutil -hashfile .\dosya.iso SHA256
```
