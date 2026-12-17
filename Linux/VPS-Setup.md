# VPS (Vultr) Üzerinde Ubuntu Sunucu Kurulumu

Bir VPS sağlayıcısında (ör. Vultr) Ubuntu sunucu oluşturup ASP.NET Core uygulamasını Nginx arkasında yayınlamak için kontrol listesi. Ayrıntılı açıklamalar:

* SSH anahtarları, port değiştirme, parola ile girişin kapatılması: [SSH](SSH.md)
* .NET kurulumu, Kestrel servisi, Nginx, Let's Encrypt: [Publish ASP.NET Core](Publish-ASPNET-Core.md)
* Güvenlik duvarı: [UFW](UFW.md)

Örneklerde `<server-ip>`, `<ssh-port>`, `example.com` ve `myapp` yerine kendi değerlerini kullan.

## 1. Sunucu Oluştur

Vultr panelinde **Deploy Server** → Shared CPU / High Frequency → Ubuntu Server (LTS). Oluştururken SSH public key'ini eklersen 2. adıma gerek kalmaz.

## 2. SSH Anahtarı Oluştur ve Sunucuya Ekle

```powershell
ssh-keygen -t ed25519 -f $env:USERPROFILE\.ssh\myserver_ed25519 -C "myserver"
type $env:USERPROFILE\.ssh\myserver_ed25519.pub
```

Çıktıyı sunucudaki `~/.ssh/authorized_keys` dosyasının sonuna ekle (bkz. [SSH](SSH.md#step-2-copy-the-public-key-to-the-server)).

## 3. SSH Portunu Değiştir ve Parola ile Girişi Kapat

```bash
sudo ufw allow <ssh-port>/tcp
sudo nano /etc/ssh/sshd_config
#   Port <ssh-port>
#   PasswordAuthentication no
sudo sshd -t && sudo systemctl restart ssh
# Ubuntu 22.10+ (ssh.socket): sudo systemctl daemon-reload && sudo systemctl restart ssh.socket
# Yeni portla bağlandığını doğruladıktan sonra:
sudo ufw delete allow 22/tcp
sudo ufw enable
sudo ufw status
```

## 4. .NET Runtime ve Nginx Kurulumu

```bash
sudo apt update
sudo apt install -y aspnetcore-runtime-10.0     # SDK gerekiyorsa: dotnet-sdk-10.0
sudo apt install -y nginx unzip
sudo ufw allow 'Nginx Full'
curl localhost
```

## 5. Uygulamayı Sunucuya Gönder

```powershell
scp -P <ssh-port> .\myapp.zip root@<server-ip>:/tmp/
ssh root@<server-ip> -p <ssh-port>
```

```bash
sudo systemctl stop kestrel-myapp.service      # güncelleme ise
sudo unzip -o /tmp/myapp.zip -d /var/www/myapp
sudo systemctl start kestrel-myapp.service
```

## 6. Kestrel Servisi

`/etc/systemd/system/kestrel-myapp.service` dosyasını [Publish ASP.NET Core](Publish-ASPNET-Core.md#5-create-the-kestrel-service) belgesindeki gibi oluştur, sonra:

```bash
sudo systemctl daemon-reload
sudo systemctl enable --now kestrel-myapp
sudo systemctl status kestrel-myapp
```

### Dosya ve Klasör İzinleri

Uygulama bir dosyaya yazıyorsa (ör. SQLite veritabanı), servis kullanıcısının (`kestrel`) yazma izni olmalıdır. SQLite, veritabanının bulunduğu klasöre de (journal/WAL dosyaları için) yazar:

```bash
ls -ld /var/www/myapp
ls -l /var/www/myapp/app.db

sudo chown -R kestrel:kestrel /var/www/myapp/data
sudo chmod 775 /var/www/myapp/data
sudo chmod 664 /var/www/myapp/data/app.db
```

## 7. Nginx Yapılandırması

### sites-available ve sites-enabled

Ubuntu/Debian Nginx kurulumlarında bu yapı aktif/pasif site yönetimi için kullanılır:

* `/etc/nginx/sites-available/` → tüm site konfigürasyonlarının bulunduğu yer
* `/etc/nginx/sites-enabled/` → Nginx'in gerçekten yüklediği aktif siteler (sembolik linkler)

Ana config dosyası `/etc/nginx/nginx.conf` içinde genellikle `include /etc/nginx/sites-enabled/*;` satırı bulunur; Nginx yalnızca `sites-enabled` içindekileri okur.

```bash
# Siteyi etkinleştir
sudo ln -s /etc/nginx/sites-available/myapp /etc/nginx/sites-enabled/
# Siteyi kapat (konfigürasyon sites-available içinde kalır)
sudo rm /etc/nginx/sites-enabled/myapp
# Varsayılan siteyi kaldır
sudo rm /etc/nginx/sites-enabled/default

ls -la /etc/nginx/sites-available/ /etc/nginx/sites-enabled/
sudo nginx -t && sudo systemctl reload nginx
```

### Site Konfigürasyonu

`/etc/nginx/sites-available/myapp` dosyası [Publish ASP.NET Core](Publish-ASPNET-Core.md#7-configure-nginx) belgesindeki gibi oluşturulur.

Domain henüz yönlendirilmemişse, siteye IP adresiyle de erişmek için sunucuyu `default_server` yapıp `server_name` listesine IP'yi ve `_` (her host adını yakalar) ekleyebilirsin:

```nginx
server {
    listen 80 default_server;
    listen [::]:80 default_server;

    server_name example.com www.example.com <server-ip> _;

    location / {
        proxy_pass         http://127.0.0.1:5000;
        proxy_http_version 1.1;
        proxy_set_header   Upgrade $http_upgrade;
        proxy_set_header   Connection $connection_upgrade;
        proxy_set_header   Host $host;
        proxy_set_header   X-Real-IP $remote_addr;
        proxy_set_header   X-Forwarded-For $proxy_add_x_forwarded_for;
        proxy_set_header   X-Forwarded-Proto $scheme;
    }
}
```

Etkin konfigürasyonu görmek için:

```bash
sudo nginx -T
sudo nginx -T | grep -n "server_name"
```

### Test

`Host` başlığını taklit ederek Nginx ve uygulamayı DNS'ten bağımsız test et (ASP.NET Core `AllowedHosts` kontrolünü de test eder):

```bash
curl -H "Host: example.com" http://127.0.0.1
curl -H "Host: example.com" http://localhost:5000
curl -4 icanhazip.com      # sunucunun genel IPv4 adresi
```

## 8. DNS Kontrolü

Domain'in name server ve A kayıtlarını kontrol et:

```bash
nslookup -type=ns example.com 8.8.8.8
nslookup example.com ns1.vultr.com

sudo apt install dnsutils whois
dig example.com NS
dig example.com A +short
dig example.com +trace
whois example.com
```

## 9. SSL (Let's Encrypt)

Sertifika kurulumu [Publish ASP.NET Core](Publish-ASPNET-Core.md#9-https-with-lets-encrypt) belgesindedir. Kurulumdan sonra otomatik yenilemeyi kontrol et:

```bash
systemctl status certbot.timer
sudo certbot renew --dry-run
sudo certbot certificates
```

HTTPS arkasında doğru şema ve istemci IP'si için uygulamada Forwarded Headers Middleware gereklidir (bkz. [Publish ASP.NET Core](Publish-ASPNET-Core.md#forwarded-headers)).

## İlgili

* Sunucuyu kapatma / yeniden başlatma: [Ubuntu Server](Ubuntu-Server.md#shutdown-and-restart)
* Docker ve Portainer: [Docker](../Docker/Docker.md)
* VMware/VirtualBox misafir araçları: [VM Guest Tools](VM-Guest-Tools.md)
