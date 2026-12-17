# Kestrel Endpoint and HTTPS Configuration

Kestrel is the cross-platform web server of ASP.NET Core.

## Default Endpoints

* New ASP.NET Core projects bind to a random HTTP port (5000–5300) and a random HTTPS port (7000–7300). The selected ports are stored in `Properties/launchSettings.json`, which is used **only** in local development.
* If there's no endpoint configuration, Kestrel binds to `http://localhost:5000`.
* Container images (.NET 8+) listen on port `8080` by default (`ASPNETCORE_HTTP_PORTS`).

Endpoints can be configured (in order of increasing precedence) with `ASPNETCORE_URLS` / `ASPNETCORE_HTTP_PORTS` / `ASPNETCORE_HTTPS_PORTS` environment variables, the `--urls` command-line argument, the `Kestrel` section of `appsettings.json`, or code (`ConfigureKestrel`).

## Configuration with appsettings.json

`WebApplication.CreateBuilder` loads the `Kestrel` section automatically; no code is required.

`appsettings.Development.json`:

```json
{
	"Kestrel": {
		"Endpoints": {
			"Http": {
				"Url": "http://*:5000"
			},
			"Https": {
				"Url": "https://*:5001",
				"Certificate": {
					"Path": "localhost.pfx",
					"Password": "<pfx-password>"
				}
			}
		},
		"Certificates": {
			"Default": {
				"Path": "localhost.pfx",
				"Password": "<pfx-password>"
			}
		},
		"Limits": {
			"MaxConcurrentConnections": 100,
			"MaxRequestBodySize": 10485760
		}
	}
}
```

* `Certificates:Default` is used by HTTPS endpoints that don't specify their own certificate.
* `MaxRequestBodySize` is in bytes (10485760 = 10 MB).
* Don't keep real certificate passwords in `appsettings.json`; use [user secrets](Google-External-Login.md) in development and environment variables or a secret store in production.

## Configuration in Code

```cs
using System.Net;
using System.Security.Authentication;
using Microsoft.AspNetCore.Server.Kestrel.Https;

var builder = WebApplication.CreateBuilder(args);

builder.WebHost.ConfigureKestrel((context, serverOptions) =>
{
	// Listen on port 5000 for HTTP (all interfaces)
	serverOptions.ListenAnyIP(5000);

	// Listen on port 5001 for HTTPS (loopback only)
	serverOptions.Listen(IPAddress.Loopback, 5001, listenOptions =>
	{
		// Use the default dotnet development certificate:
		// listenOptions.UseHttps();

		// Use a custom certificate:
		listenOptions.UseHttps("localhost.pfx", "<pfx-password>");
	});

	// Defaults for all HTTPS endpoints
	serverOptions.ConfigureHttpsDefaults(listenOptions =>
	{
		listenOptions.ClientCertificateMode = ClientCertificateMode.AllowCertificate;
		listenOptions.SslProtocols = SslProtocols.Tls12 | SslProtocols.Tls13;
	});

	serverOptions.Limits.MaxConcurrentConnections = 100;
	serverOptions.Limits.MaxRequestBodySize = 10 * 1024 * 1024; // 10 MB
});
```

To load the endpoints from a custom configuration section instead of `Kestrel`:

```cs
builder.WebHost.ConfigureKestrel((context, options) =>
{
	options.Configure(context.Configuration.GetSection("MyKestrel"));
});
```

To create a certificate for development see [DevCerts.md](DevCerts.md) or [Security/OpenSSL.md](../Security/OpenSSL.md).

## References

* https://learn.microsoft.com/en-us/aspnet/core/fundamentals/servers/kestrel/endpoints
* https://learn.microsoft.com/en-us/aspnet/core/fundamentals/servers/kestrel/options
