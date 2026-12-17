# WSL (Windows Subsystem for Linux)

## Kurulum

Yönetici olarak açılmış PowerShell'de:

```powershell
wsl --install                  # WSL + varsayılan dağıtım (Ubuntu)
wsl --install -d Ubuntu        # belirli bir dağıtım
wsl --list --online            # kurulabilir dağıtımlar
```

Kurulumdan sonra bilgisayarı yeniden başlat ve Linux kullanıcı adı/şifresini belirle.

## Kullanım

```powershell
wsl                            # varsayılan dağıtımı aç
wsl.exe -d Ubuntu              # belirli dağıtımı aç
wsl --list --verbose           # kurulu dağıtımlar, durum ve WSL sürümü
wsl --set-default Ubuntu
wsl --update                   # WSL'i güncelle
wsl --shutdown                 # tüm dağıtımları ve WSL sanal makinesini kapat
wsl --unregister Ubuntu        # dağıtımı ve TÜM verilerini sil
```

Dağıtım içinde:

```bash
sudo apt update && sudo apt upgrade
sudo apt install git
```

## Dosya Erişimi

Ubuntu içinden Windows dosyalarına:

```bash
cd /mnt/c/Users/<kullanici_adi>/Desktop
explorer.exe .                 # bulunulan Linux klasörünü Dosya Gezgini'nde aç
```

Windows'tan Ubuntu içindeki dosyalara: Dosya Gezgini adres çubuğuna yaz:

```text
\\wsl$\Ubuntu\
\\wsl.localhost\Ubuntu\
```

> Performans için projeleri Linux dosya sisteminde (`~/projects`) tut; `/mnt/c` üzerinden erişim yavaştır.

## Kaynaklar

* <https://learn.microsoft.com/en-us/windows/wsl/>
