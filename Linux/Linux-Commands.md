# Top Linux Commands

## Dosya ve Dizin İşlemleri

| Komut | Açıklama |
|---|---|
| `pwd` | Bulunulan dizini gösterir |
| `cd <dizin>` / `cd ~` / `cd ..` | Dizin değiştirir |
| `ls` / `ls -la` | Dosyaları listeler (`-a` gizli dosyalar, `-l` ayrıntılı) |
| `tree` | Dizin ağacını gösterir |
| `touch dosya` | Boş dosya oluşturur (veya zaman damgasını günceller) |
| `mkdir -p a/b/c` | Dizin oluşturur |
| `cp kaynak hedef` / `cp -r` | Kopyalar |
| `mv kaynak hedef` | Taşır / yeniden adlandırır |
| `rm dosya` | Dosya siler |
| `rmdir dizin` | Boş dizini siler |
| `rm -rf dizin` | Dizini içeriğiyle birlikte siler (**dikkat:** geri alınamaz; `rm -rf *` bulunulan dizindeki her şeyi siler) |
| `ln -s hedef link` | Sembolik link oluşturur (`-s` olmadan hard link) |
| `find ~ -name dosya 2>/dev/null` | Dosya arar (hata mesajlarını gizler) |

## Dosya İçeriği

| Komut | Açıklama |
|---|---|
| `cat dosya` | Dosyayı ekrana yazar |
| `less dosya` | Sayfa sayfa görüntüler (`q` çıkış) |
| `head dosya` / `tail dosya` | İlk / son 10 satır (`tail -f` canlı takip) |
| `nano dosya` / `vi dosya` | Metin editörü (bkz. [vi](vi.md)) |
| `echo merhaba > dosya` | Dosyaya yazar (üzerine yazar) |
| `echo merhaba >> dosya` | Dosyanın sonuna ekler |
| `wc -l dosya` | Satır / kelime / byte sayar |
| `diff dosya1 dosya2` | İki dosyayı karşılaştırır |
| `cat dosya \| grep kelime` / `grep kelime dosya` | Metin arar (`-i` büyük/küçük harf duyarsız, `-r` alt dizinler) |
| `sha256sum dosya` | SHA-256 özetini hesaplar (indirilen dosyayı doğrulamak için) |

## İzinler ve Kullanıcılar

| Komut | Açıklama |
|---|---|
| `sudo komut` | Komutu root yetkisiyle çalıştırır |
| `passwd` | Kullanıcı şifresini değiştirir |
| `chmod +x script.sh` / `chmod 644 dosya` | Dosya izinlerini değiştirir |
| `chown kullanici:grup dosya` | Dosya sahibini değiştirir |

## Sistem Bilgisi ve Süreçler

| Komut | Açıklama |
|---|---|
| `uname -a` | Çekirdek ve sistem bilgisi |
| `uptime` | Çalışma süresi ve yük ortalaması |
| `free -h` | Bellek kullanımı |
| `df -h` | Disk kullanımı (dosya sistemleri) |
| `du -h` / `du -sh dizin` | Dizin boyutları |
| `top` / `htop` | Çalışan süreçler |
| `ps aux` | Süreç listesi |
| `kill <PID>` / `kill -9 <PID>` | Süreci sonlandırır (`-9` zorla) |
| `pkill ad` | Ada göre süreç sonlandırır |
| `systemctl status ollama` | Servis durumu (`start`, `stop`, `restart`, `enable`) |
| `journalctl -u ollama -f` | Servis logları |
| `neofetch` / `fastfetch` | Sistem özeti |
| `history` | Komut geçmişi |
| `clear` | Ekranı temizler |

## Ağ

| Komut | Açıklama |
|---|---|
| `ip address` (`ip a`) | IP adresleri |
| `ping google.com` | Bağlantı testi |
| `mtr google.com` | ping + traceroute |
| `curl -O https://example.com/dosya` | Dosya indirir / HTTP isteği |
| `wget https://example.com/dosya` | Dosya indirir |
| `ss -tulpn` | Dinleyen portlar |

## Yardım

| Komut | Açıklama |
|---|---|
| `man komut` | Komutun kılavuz sayfası |
| `whatis komut` | Tek satırlık açıklama |
| `komut --help` | Kısa yardım |
