# Publishing and Hosting an ASP.NET Core Application on Ubuntu with Nginx Reverse Proxy

Kestrel is great for serving dynamic content from ASP.NET Core. However, its web serving capabilities aren't as feature-rich as servers such as IIS, Apache, or Nginx. A reverse proxy server can offload work such as serving static content, caching and compressing responses, and HTTPS termination from the application server.

In this setup the ASP.NET Core application listens on `http://127.0.0.1:5000` and runs behind a single Nginx instance on the same server. Replace `myapp`, `/var/www/myapp` and `example.com` with your own values.

## 1. Configure the Application

### Kestrel Endpoint

Since the application doesn't serve requests from the internet directly, it listens only on the loopback interface over HTTP. Nginx terminates HTTPS, so `app.UseHttpsRedirection()` is not needed in the application (redirect in Nginx instead).

Set the URL with an environment variable in the service file (recommended, see step 5):

```ini
Environment=ASPNETCORE_URLS=http://127.0.0.1:5000
```

Or in code:

```cs
#if !DEBUG
builder.WebHost.ConfigureKestrel(serverOptions =>
{
    serverOptions.ListenLocalhost(5000);
});
#endif
```

More Kestrel options: see [Kestrel](../Dotnet/Kestrel.md).

### Forwarded Headers

Nginx forwards requests, so the application sees Nginx as the client. Configure the Forwarded Headers Middleware so that the original scheme (`https`), host and client IP are used by redirects, authentication (OAuth redirect URIs), link generation and logging.

The Forwarded Headers Middleware must run before other middleware, so that middleware relying on the forwarded information can use it. If no `ForwardedHeadersOptions` are specified, the default headers to forward are `None`.

```cs
using Microsoft.AspNetCore.HttpOverrides;
using System.Net;

var builder = WebApplication.CreateBuilder(args);

builder.Services.Configure<ForwardedHeadersOptions>(options =>
{
    options.ForwardedHeaders =
        ForwardedHeaders.XForwardedFor |
        ForwardedHeaders.XForwardedProto |
        ForwardedHeaders.XForwardedHost;

    // Only needed if the proxy is NOT on the same machine (loopback is trusted by default):
    // options.KnownProxies.Add(IPAddress.Parse("10.0.0.100"));
});

var app = builder.Build();

app.UseForwardedHeaders();   // first in the pipeline

// app.UseHsts(); app.UseStaticFiles(); app.UseRouting(); app.UseAuthentication(); ...
```

Proxies running on loopback addresses (`127.0.0.0/8`, `[::1]`) are trusted by default. If other proxies or load balancers handle requests between the internet and the web server, add them to `KnownProxies` or `KnownNetworks` (`KnownIPNetworks` in .NET 10).

> Alternatively, set the environment variable `ASPNETCORE_FORWARDEDHEADERS_ENABLED=true` to enable forwarding of `X-Forwarded-For` and `X-Forwarded-Proto` without code changes.

## 2. Publish the Application

```bash
dotnet publish -c Release -o ./publish
```

Without `-o`, the output is placed in `bin/Release/net<version>/publish/`. Release is the default configuration for `dotnet publish` since .NET 8. The output of the Release configuration has minimal debug information and is fully optimized. `wwwroot` and `appsettings*.json` are included automatically in Web SDK projects.

By default, publishing creates a **framework-dependent** deployment: the server needs the .NET runtime installed. The output contains:

* `MyApp.dll`: run it with `dotnet MyApp.dll` on any platform that has the .NET runtime.
* `MyApp.exe` on Windows / `MyApp` on Linux: a framework-dependent executable for the platform the app was published for.

To publish for Linux from Windows, specify a runtime identifier: `dotnet publish -c Release -r linux-x64 --self-contained false -o ./publish`. Deployment types and RIDs are explained in [dotnet CLI](../Dotnet/Dotnet-CLI.md#publish-net-apps).

## 3. Install the .NET Runtime

Install the SDK (which includes the runtime) if you want to develop .NET apps on the server. To only run apps, install the **ASP.NET Core Runtime** (it includes the .NET Runtime).

```bash
sudo apt update
sudo apt install -y aspnetcore-runtime-10.0
```

Use the version your app targets. Versions per Ubuntu release, the backports PPA, Debian and the SDK packages are described in [.NET Installation on Ubuntu](Ubuntu/DotNet.md).

Check the installed versions:

```bash
dotnet --list-sdks
dotnet --list-runtimes
```

## 4. Transfer the Application Files

Copy the published files to the server with `scp` (or `rsync`). Create a zip file of the `publish` folder first to speed up the transfer.

```bash
scp /path/to/local/file <user>@<server>:/path/to/remote/destination
scp -P <ssh-port> myapp.zip <user>@<server>:/tmp/
scp -r ./publish <user>@<server>:/tmp/myapp           # entire directory

# rsync only transfers changed files
rsync -avz -e "ssh -p <ssh-port>" ./publish/ <user>@<server>:/var/www/myapp/
```

From PowerShell on Windows (OpenSSH client is built in):

```powershell
Compress-Archive -Path .\publish\* -DestinationPath .\myapp.zip -Force
scp -P <ssh-port> .\myapp.zip <user>@<server>:/tmp/
```

On the server:

```bash
sudo apt install unzip
sudo mkdir -p /var/www/myapp
sudo unzip -o /tmp/myapp.zip -d /var/www/myapp
```

SSH setup: see [SSH](SSH.md).

## 5. Create the Kestrel Service

Create a system user without a login shell to run the application:

```bash
sudo useradd --system --no-create-home --shell /usr/sbin/nologin kestrel
```

The service user only needs read access to the application files (and write access to folders the app writes to, e.g., logs or uploads):

```bash
sudo chown -R root:kestrel /var/www/myapp
sudo chmod -R 750 /var/www/myapp
```

Create a systemd service file:

```bash
sudo vi /etc/systemd/system/kestrel-myapp.service
```

```ini
[Unit]
Description=My ASP.NET Core application
After=network.target

[Service]
WorkingDirectory=/var/www/myapp
ExecStart=/usr/bin/dotnet /var/www/myapp/MyApp.dll
Restart=always
# Restart the service after 10 seconds if the dotnet process crashes
RestartSec=10
KillSignal=SIGINT
SyslogIdentifier=myapp
User=kestrel
Environment=ASPNETCORE_ENVIRONMENT=Production
Environment=ASPNETCORE_URLS=http://127.0.0.1:5000
Environment=DOTNET_NOLOGO=true
Environment=DOTNET_CLI_TELEMETRY_OPTOUT=1

[Install]
WantedBy=multi-user.target
```

Enable and start the service:

```bash
sudo systemctl daemon-reload
sudo systemctl enable --now kestrel-myapp.service
sudo systemctl status kestrel-myapp.service

# Logs
sudo journalctl -u kestrel-myapp -f

# After deploying new files
sudo systemctl restart kestrel-myapp

# Useful
sudo systemctl reset-failed
systemctl list-units 'kestrel-*' --all
systemctl list-unit-files 'kestrel-*'

# Test locally
curl -I http://127.0.0.1:5000
```

## 6. Install Nginx

The package creates a systemd service that starts Nginx on system startup.

```bash
sudo apt install nginx
sudo systemctl enable --now nginx
sudo systemctl status nginx
```

## 7. Configure Nginx

Create `/etc/nginx/sites-available/myapp`:

```nginx
server {
    listen 80;
    listen [::]:80;
    server_name example.com www.example.com;

    location / {
        proxy_pass         http://127.0.0.1:5000;
        proxy_http_version 1.1;
        proxy_set_header   Upgrade $http_upgrade;
        proxy_set_header   Connection $connection_upgrade;
        proxy_set_header   Host $host;
        proxy_cache_bypass $http_upgrade;
        proxy_set_header   X-Forwarded-For $proxy_add_x_forwarded_for;
        proxy_set_header   X-Forwarded-Proto $scheme;
        proxy_set_header   X-Forwarded-Host $host;
    }
}
```

`$connection_upgrade` (needed for WebSockets / SignalR) must be defined once in the `http` block, e.g. in `/etc/nginx/conf.d/connection_upgrade.conf`:

```nginx
map $http_upgrade $connection_upgrade {
    default upgrade;
    ''      close;
}
```

When no `server_name` matches, Nginx uses the default server; if none is defined, the first server in the configuration is used. As a best practice, add a default server that closes the connection (status 444) for unknown host names, and remove the `default` site:

```nginx
server {
    listen 80 default_server;
    listen [::]:80 default_server;
    server_name _;
    return 444;
}
```

Enable the site, test the configuration and reload Nginx:

```bash
sudo ln -s /etc/nginx/sites-available/myapp /etc/nginx/sites-enabled/
sudo rm /etc/nginx/sites-enabled/default
sudo nginx -t
sudo systemctl reload nginx
```

## 8. Configure the Firewall

If UFW is enabled, allow HTTP and HTTPS (see [UFW](UFW.md)):

```bash
sudo ufw allow 'Nginx Full'
sudo ufw status
```

## 9. HTTPS with Let's Encrypt

```bash
sudo apt install certbot python3-certbot-nginx
sudo certbot --nginx -d example.com -d www.example.com
sudo certbot renew --dry-run
```

Certbot adds the TLS configuration and the HTTP → HTTPS redirect to the Nginx site.

## 10. Check

```bash
curl -I http://example.com
curl -4 icanhazip.com     # public IPv4 address of the server
```

## References

* <https://learn.microsoft.com/en-us/aspnet/core/host-and-deploy/linux-nginx>
* <https://learn.microsoft.com/en-us/aspnet/core/host-and-deploy/proxy-load-balancer>
