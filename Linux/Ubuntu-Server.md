# Ubuntu Server

## Get IP Address

```bash
ip a
ip addr show
hostname -I
```

## Firewall (UFW)

On Ubuntu, the default and most commonly used firewall is UFW (Uncomplicated Firewall). Allow SSH **before** enabling it, otherwise you lock yourself out of a remote server:

```bash
sudo ufw allow ssh
sudo ufw allow http
sudo ufw allow https
sudo ufw enable
sudo ufw status verbose
```

More rules: see [UFW](UFW.md).

## Update Ubuntu Server

```bash
sudo apt update && sudo apt upgrade
sudo apt autoremove
```

The difference between `upgrade` and `full-upgrade`, and upgrading to a new Ubuntu release: see [Ubuntu Update Commands](Ubuntu/Update.md).

Automatic security updates are enabled by `unattended-upgrades` (installed by default):

```bash
sudo dpkg-reconfigure -plow unattended-upgrades
```

## Shutdown and Restart

```bash
# Shutdown
sudo shutdown now
sudo poweroff
sudo shutdown                    # after 1 minute (default)
sudo shutdown +5                 # after 5 minutes
sudo shutdown +10 "System will shut down in 10 minutes for maintenance."

# Restart
sudo reboot
sudo shutdown -r now
sudo shutdown -r +5

# Cancel a scheduled shutdown/restart
sudo shutdown -c
```

`init 0` / `init 6` still work on systemd systems but are legacy.

## Nginx: Static Site (Server Block)

```bash
sudo apt install nginx
sudo systemctl enable --now nginx
```

Nginx on Ubuntu has one server block enabled by default that serves `/var/www/html`. Instead of modifying it, create a directory per site and leave `/var/www/html` as the default for requests that don't match any other site:

```bash
sudo mkdir -p /var/www/example.com/html
sudo chown -R $USER:$USER /var/www/example.com/html
sudo chmod -R 755 /var/www/example.com
nano /var/www/example.com/html/index.html
```

Create `/etc/nginx/sites-available/example.com`:

```nginx
server {
    listen 80;
    listen [::]:80;

    root /var/www/example.com/html;
    index index.html index.htm index.nginx-debian.html;

    server_name example.com www.example.com;

    location / {
        try_files $uri $uri/ =404;
    }
}
```

Enable it by linking it to `sites-enabled`, which Nginx reads at startup (see [VPS Setup](VPS-Setup.md#sites-available-ve-sites-enabled)):

```bash
sudo ln -s /etc/nginx/sites-available/example.com /etc/nginx/sites-enabled/
sudo nginx -t
sudo systemctl restart nginx
```

Reverse proxy for an ASP.NET Core app: see [Publish ASP.NET Core](Publish-ASPNET-Core.md). HTTPS with Certbot: see [HTTPS with Let's Encrypt](Publish-ASPNET-Core.md#9-https-with-lets-encrypt).

## Some Useful Packages

```bash
sudo apt install net-tools       # ifconfig, netstat (legacy; prefer ip / ss)
sudo apt install htop unzip curl
```

## Related

* [SSH](SSH.md)
* [Publishing an ASP.NET Core app with Nginx](Publish-ASPNET-Core.md)
* [VPS (Vultr) setup checklist](VPS-Setup.md)
