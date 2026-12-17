# Rocky Linux: Initial Server Setup and LEMP Stack

Setup of a Rocky Linux (RHEL-compatible) server with Nginx, MariaDB, PHP-FPM and WordPress. Replace `<server-ip>`, `<ssh-port>`, `<username>`, `example.com` and all `<...-password>` placeholders with your own values.

For Ubuntu servers see [Ubuntu Server](Ubuntu-Server.md), [SSH](SSH.md) and [Publish ASP.NET Core](Publish-ASPNET-Core.md).

## 1. Initial Server Setup

When you first create a new Rocky Linux server, there are a few configuration steps you should take early on as part of the basic setup.

```bash
ssh root@<server-ip>
```

Once logged in, change the root password to a strong one:

```bash
passwd
```

Keep the server up to date:

```bash
dnf update -y
```

### 1.1. Get the IP Address

Private IP:

```bash
hostname -I
hostname -I | awk '{print $1}'
ip addr          # or: ip a
ip route get 1.2.3.4 | awk '{print $7}'
nmcli -p device show
ifconfig -a      # legacy, needs net-tools
```

(Fedora desktop: Wi-Fi settings → gear icon next to the connected network → IPv4 and IPv6 addresses.)

Public IP:

```bash
curl ifconfig.me
curl -4 icanhazip.com      # -6 for IPv6
curl ipinfo.io/ip
curl api.ipify.org
dig +short myip.opendns.com @resolver1.opendns.com
```

### 1.2. Firewall (firewalld)

Firewalls provide a basic level of security for your server. If firewalld is not installed yet:

```bash
dnf install -y firewalld
systemctl enable --now firewalld
systemctl status firewalld
```

```bash
# Query
firewall-cmd --state
firewall-cmd --get-services
firewall-cmd --get-active-zones
firewall-cmd --permanent --list-all
firewall-cmd --zone=public --list-services
firewall-cmd --zone=public --list-ports

# Configure
firewall-cmd --permanent --zone=public --add-service=http
firewall-cmd --permanent --zone=public --add-service=https
firewall-cmd --permanent --zone=public --add-port=<port>/tcp
firewall-cmd --reload
```

### 1.3. SSH Configuration

By default, SSH runs on port 22. Changing it to another port reduces automated bot attacks. Set up key-based authentication first (see [SSH](SSH.md)).

Allow the new SSH port in the firewall (ports ≤ 1024 are reserved for system services; choose a higher one):

```bash
firewall-cmd --permanent --zone=public --add-port=<ssh-port>/tcp
firewall-cmd --reload
firewall-cmd --zone=public --list-ports
```

Allow the port in SELinux (don't disable SELinux for this):

```bash
sestatus
dnf install -y policycoreutils-python-utils
semanage port -a -t ssh_port_t -p tcp <ssh-port>
semanage port -l | grep ssh
```

Change the SSH configuration:

```bash
vi /etc/ssh/sshd_config
```

```text
Port <ssh-port>
PasswordAuthentication no
PermitRootLogin prohibit-password
ClientAliveInterval 300
ClientAliveCountMax 4
```

```bash
sshd -t
systemctl restart sshd
```

Reconnect using the new port (keep the old session open until it works), then remove the default SSH service from the firewall:

```bash
ssh -p <ssh-port> <username>@<server-ip>

firewall-cmd --permanent --remove-service=ssh
firewall-cmd --reload
```

### 1.4. Create a User with sudo Privileges

```bash
adduser <username>
passwd <username>
# Members of the wheel group are allowed to use sudo
usermod -aG wheel <username>
```

### 1.5. Create a System User (No Login)

For services such as a Kestrel (ASP.NET Core) application:

```bash
useradd --system --no-create-home --shell /usr/sbin/nologin kestrel
```

## 2. Install the LEMP Stack

Web stacks like MEAN, MERN, LEMP and PERN are bundles of software (operating system, web server, database, server-side language) used to build web applications.

LEMP stands for **L**inux, **N**ginx (pronounced "engine-x", hence the E), **M**ySQL/MariaDB and **P**HP.

### 2.1. Install Nginx

Nginx is a lightweight application that can be used as a web server or reverse proxy.

```bash
sudo dnf install -y nginx

sudo systemctl enable --now nginx
sudo systemctl status nginx

sudo systemctl restart nginx
sudo systemctl reload nginx

nginx -v          # version
sudo nginx -t     # validate the configuration
```

Allow HTTP and HTTPS in the firewall:

```bash
firewall-cmd --permanent --zone=public --add-service=http
firewall-cmd --permanent --zone=public --add-service=https
firewall-cmd --reload
```

Verify that the web server is accessible:

```bash
curl -4 <server-ip>
curl -4 icanhazip.com      # shows your public IP
```

#### Nginx Files

* `/etc/nginx`: the Nginx configuration directory.
* `/etc/nginx/nginx.conf`: the main configuration file (global settings).
* `/etc/nginx/conf.d/`: server block files; on Rocky Linux, sites are defined here, typically one file per site named after the domain (`example.com.conf`).
* `/usr/share/nginx/html`: the default document root.
* `/var/log/nginx/access.log`: every request is recorded here unless configured otherwise.
* `/var/log/nginx/error.log`: Nginx errors.

#### Setting Up Server Blocks

Server blocks (similar to virtual hosts in Apache) host more than one domain from a single server.

Instead of modifying `/usr/share/nginx/html`, create a directory per site (e.g., `/var/www/example.com`) and leave the default directory in place for requests that don't match any other site.

```bash
sudo mkdir -p /var/www/example.com
sudo chown -R $USER:$USER /var/www/example.com
vi /var/www/example.com/index.html
```

```html
<html>
    <head>
        <title>Welcome to example.com</title>
    </head>
    <body>
        <h1>Success! Nginx is configured for <em>example.com</em>.</h1>
        <p>This is a sample page.</p>
    </body>
</html>
```

Create a server block at `/etc/nginx/conf.d/example.com.conf`:

```nginx
server {
    listen 80;
    listen [::]:80;
    server_name example.com;

    root /var/www/example.com;
    index index.html index.htm;

    location / {
        try_files $uri $uri/ =404;
    }
}
```

Redirect `www` to the domain (`/etc/nginx/conf.d/www.example.com.conf`):

```nginx
server {
    listen 80;
    server_name www.example.com;
    return 301 $scheme://example.com$request_uri;
}
```

Test and restart Nginx:

```bash
sudo nginx -t
sudo systemctl restart nginx
```

If SELinux is enabled, label the custom document root so Nginx is allowed to serve it:

```bash
sudo semanage fcontext -a -t httpd_sys_content_t "/var/www/example.com(/.*)?"
sudo restorecon -Rv /var/www/example.com
# temporary alternative (lost on relabel):
# sudo chcon -R -t httpd_sys_content_t /var/www/example.com
```

### 2.2. Install MariaDB

```bash
dnf install -y mariadb-server mariadb

systemctl enable --now mariadb
systemctl status mariadb
```

Only if the database must be reachable from other hosts:

```bash
firewall-cmd --permanent --add-service=mysql
firewall-cmd --reload
```

Secure the installation (root password, remove anonymous users and the test database):

```bash
mariadb-secure-installation
```

Connect and list the databases:

```bash
mariadb -u root -p -e "SHOW DATABASES;"
```

Configuration file: `/etc/my.cnf.d/mariadb-server.cnf`.

MariaDB in Docker: see [Docker](../Docker/Docker.md).

### 2.3. Install PHP-FPM

Nginx can't run PHP scripts itself. PHP-FPM runs as a separate service; Nginx passes requests for PHP pages to it using FastCGI.

```bash
dnf install -y php php-fpm php-mysqlnd php-opcache php-gd php-xml php-mbstring php-intl php-zip php-curl
```

> Rocky Linux 9 provides several PHP versions as modules: `dnf module list php`, `dnf module enable php:8.3`. Rocky Linux 10 has no modules; the PHP version of the distribution is installed directly.

```bash
systemctl enable --now php-fpm
systemctl status php-fpm
```

By default, PHP-FPM runs as the `apache` user. Since we use Nginx, change the user in `/etc/php-fpm.d/www.conf`:

```ini
user = nginx
group = nginx
```

```bash
systemctl reload php-fpm
```

#### Nginx PHP Configuration

Add a PHP location block to the server block (or to the default server in `/etc/nginx/nginx.conf`). On Rocky Linux the `php-fpm` package already provides `/etc/nginx/default.d/php.conf` for the default server.

```nginx
server {
    listen       80;
    listen       [::]:80;
    server_name  _;
    root         /usr/share/nginx/html;
    index        index.php index.html;

    location ~ \.php$ {
        try_files $uri =404;
        fastcgi_split_path_info ^(.+\.php)(/.+)$;
        fastcgi_pass unix:/run/php-fpm/www.sock;
        fastcgi_index index.php;
        fastcgi_param SCRIPT_FILENAME $document_root$fastcgi_script_name;
        include fastcgi_params;
    }

    # Load configuration files for the default server block.
    include /etc/nginx/default.d/*.conf;
}
```

```bash
nginx -t
systemctl restart nginx php-fpm
```

Test PHP with a `phpinfo()` page in the document root, open `http://<server-ip>/info.php`, then **delete it** (it exposes server details):

```bash
echo "<?php phpinfo(); ?>" > /usr/share/nginx/html/info.php
rm /usr/share/nginx/html/info.php
```

#### File Upload Size Limits

By default PHP allows uploads up to 2 MB. Increase the limits in `/etc/php.ini`:

```ini
upload_max_filesize = 50M
post_max_size = 50M
; maximum number of files uploaded simultaneously
max_file_uploads = 25
```

And in Nginx (`/etc/nginx/nginx.conf`, inside the `http` block, e.g. after `include /etc/nginx/conf.d/*.conf;`):

```nginx
client_max_body_size 50M;
```

```bash
nginx -t
systemctl restart nginx php-fpm
```

### 2.4. Certbot (Let's Encrypt)

**Rocky Linux (RHEL)**

```bash
dnf install -y epel-release
dnf install -y certbot python3-certbot-nginx

# All sites in the Nginx configuration
certbot --nginx
# Specific sites
certbot --nginx -d example.com -d www.example.com

# Automatic renewal (systemd timer shipped with the package)
systemctl enable --now certbot-renew.timer
certbot renew --dry-run
```

**Ubuntu (Debian)**

```bash
sudo apt install certbot python3-certbot-nginx
# or the snap package recommended by the Certbot project:
# sudo snap install --classic certbot && sudo ln -s /snap/bin/certbot /usr/bin/certbot

sudo certbot --nginx                 # obtain and configure automatically
sudo certbot certonly --nginx        # obtain only, edit the Nginx configuration by hand
sudo certbot renew --dry-run         # test automatic renewal (timer is installed by the package)
```

Check your certificate configuration at <https://www.ssllabs.com/ssltest/>.

### 2.5. Self-Signed SSL Certificate

```bash
sudo openssl req -x509 -nodes -days 365 -newkey rsa:2048 \
  -keyout /etc/pki/tls/private/nginx-selfsigned.key \
  -out /etc/pki/tls/certs/nginx-selfsigned.crt
```

(On Ubuntu: `/etc/ssl/private/` and `/etc/ssl/certs/`.) More: see [OpenSSL](../Security/OpenSSL.md).

## 3. WordPress

WordPress is a feature-rich open-source content management system (CMS) written in PHP, with a MariaDB/MySQL database backend. It requires the LEMP (or LAMP) stack above.

### 3.1. Create the Database

```bash
mariadb -u root -p      # or: sudo mariadb -u root
```

```sql
-- Create a new database
CREATE DATABASE wordpress;

-- Create a user that can connect from localhost only (recommended)
CREATE USER `wpadmin`@`localhost` IDENTIFIED BY '<strong-db-password>';
GRANT ALL ON wordpress.* TO `wpadmin`@`localhost`;

-- Only if WordPress runs on another host: allow connections from any IP
-- CREATE USER `wpadmin`@`%` IDENTIFIED BY '<strong-db-password>';
-- GRANT ALL ON wordpress.* TO `wpadmin`@`%`;

FLUSH PRIVILEGES;
exit;
```

### 3.2. Configure Nginx for WordPress

```bash
mkdir -p /var/www/example.com
vi /etc/nginx/conf.d/example.com.conf
```

```nginx
server {
    listen         80;
    server_name    example.com;
    root           /var/www/example.com;
    index          index.php index.html index.htm;

    location / {
        # Prevent 404 when permalinks change
        try_files $uri $uri/ /index.php?$args;
        # If WordPress is in a sub folder (http://example.com/wordpress/):
        # try_files $uri $uri/ /wordpress/index.php?$args;
    }

    location ~ \.php$ {
        fastcgi_pass    unix:/run/php-fpm/www.sock;
        include         fastcgi_params;
        fastcgi_param   SCRIPT_FILENAME    $document_root$fastcgi_script_name;
        fastcgi_param   SCRIPT_NAME        $fastcgi_script_name;
    }
}
```

Add the `www` redirect as shown in [Setting Up Server Blocks](#setting-up-server-blocks), then:

```bash
nginx -t
systemctl restart nginx
```

### 3.3. Install WordPress

Download WordPress and extract it to the site folder:

```bash
cd /tmp
curl -L -O https://wordpress.org/latest.tar.gz
tar xf latest.tar.gz
mv wordpress/* /var/www/example.com/
```

Configure `wp-config.php`:

```bash
cd /var/www/example.com/
cp wp-config-sample.php wp-config.php
vi wp-config.php
```

```php
/** The name of the database for WordPress */
define( 'DB_NAME', 'wordpress' );
/** Database username */
define( 'DB_USER', 'wpadmin' );
/** Database password */
define( 'DB_PASSWORD', '<strong-db-password>' );
```

Also replace the authentication keys and salts with values from <https://api.wordpress.org/secret-key/1.1/salt/>.

Set the file ownership and the SELinux context (WordPress needs write access for uploads and updates):

```bash
chown -R nginx:nginx /var/www/example.com/
semanage fcontext -a -t httpd_sys_rw_content_t "/var/www/example.com(/.*)?"
restorecon -Rv /var/www/example.com/
```

Open `http://example.com` to complete the installation wizard, then enable HTTPS with Certbot (2.4).

### References

* <https://docs.rockylinux.org/>
* <https://www.digitalocean.com/community/tutorials/how-to-install-nginx-on-ubuntu-22-04>
* <https://developer.wordpress.org/advanced-administration/server/web-server/nginx/>
