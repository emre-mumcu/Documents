# .NET Code Snippets

Kestrel endpoint configuration is documented in [Kestrel.md](Kestrel.md).

## AsEnumerable and Cast&lt;T&gt;

`AsEnumerable()` is a LINQ (`System.Linq`) extension method for strongly-typed collections (`IEnumerable<T>` such as `int[]`, `string[]`, `List<T>`).

Non-generic collections (`System.Array` typed as `Array`, `ArrayList`, `DataRowCollection` etc.) only implement `IEnumerable`, so `AsEnumerable()` is not available on them. Use `Cast<T>()` (throws if an element can't be cast) or `OfType<T>()` (skips such elements) to convert them to `IEnumerable<T>`.

```cs
using System.Collections;
using System.Linq;

int[] numbers = { 1, 2, 3 };
IEnumerable<int> typed = numbers.AsEnumerable();

Array array = Array.CreateInstance(typeof(int), 3);   // non-generic Array
IEnumerable<int> fromArray = array.Cast<int>();

ArrayList mixed = new() { 1, "two", 3 };
IEnumerable<int> onlyInts = mixed.OfType<int>();       // 1, 3
```

## IConfiguration

Building a configuration manually (for example in a console app):

```cs
var environment = Environment.GetEnvironmentVariable("DOTNET_ENVIRONMENT") ?? "Production";

IConfiguration configuration = new ConfigurationBuilder()
    .AddJsonFile("appsettings.json", optional: false, reloadOnChange: true)
    .AddJsonFile($"appsettings.{environment}.json", optional: true)
    .AddUserSecrets<Program>()
    .AddEnvironmentVariables()
    .Build();

var myConfiguration = configuration.Get<MyConfiguration>();
```

## A Custom Middleware

```cs
// Add custom middleware for diagnostics
app.Use(async (context, next) =>
{
    // Log the request
    Console.WriteLine($"Request: {context.Request.Method} {context.Request.Path}");
    await next(context); // Call the next middleware
    // Log the response
    Console.WriteLine($"Response: {context.Response.StatusCode}");
});
```

Branching the pipeline with `MapWhen` / `UseWhen` is documented in [Map / MapWhen / UseWhen](Middleware-Branching.md).

## HttpLogging

```cs
builder.Services.AddHttpLogging(logging =>
{
    logging.LoggingFields = HttpLoggingFields.RequestProperties | HttpLoggingFields.ResponseProperties;
});

var app = builder.Build();
app.UseHttpLogging();
```

## HttpClient

Prefer `IHttpClientFactory` (`builder.Services.AddHttpClient()`) instead of creating `HttpClient` instances manually in long-running apps.

```cs
private async Task<List<UserData>> GetUserDatas()
{
    using HttpClient httpClient = new() { BaseAddress = new Uri("http://localhost:7001") };
    using HttpResponseMessage httpResponse = await httpClient.GetAsync("datas.json");

    if (httpResponse.StatusCode == HttpStatusCode.OK)
    {
        return await httpResponse.Content.ReadFromJsonAsync<List<UserData>>() ?? [];
    }

    throw new HttpRequestException($"Request failed: {httpResponse.StatusCode}");
}
```

## Installer Services

Registers services from all `IInstaller` implementations in an assembly:

```cs
public interface IInstaller
{
    void InstallServices(IServiceCollection services, IConfiguration config);
}

public static class InstallerExtensions
{
    public static void InstallServicesFromAssembly<T>(this IServiceCollection services, IConfiguration config)
    {
        var installers = typeof(T).Assembly.ExportedTypes
            .Where(x => typeof(IInstaller).IsAssignableFrom(x) && x is { IsInterface: false, IsAbstract: false })
            .Select(Activator.CreateInstance)
            .Cast<IInstaller>()
            .ToList();

        installers.ForEach(installer => installer.InstallServices(services, config));
    }
}

// Program.cs
builder.Services.InstallServicesFromAssembly<Program>(builder.Configuration);
```

## Number Formats

```cs
// Currency without decimals (uses the current culture)
string currency = string.Format("{0:C0}", Model.Data);

// Custom group separator
var nfi = (NumberFormatInfo)CultureInfo.InvariantCulture.NumberFormat.Clone();
nfi.NumberGroupSeparator = " ";

string formatted = 1234897.11m.ToString("#,0.00", nfi); // "1 234 897.11"
```

## Allow Synchronous IO (IIS)

Synchronous IO is disabled by default in ASP.NET Core. Some legacy libraries require it:

```cs
builder.Services.Configure<IISServerOptions>(options => { options.AllowSynchronousIO = true; });
builder.Services.Configure<KestrelServerOptions>(options => { options.AllowSynchronousIO = true; });
```

## .http Files

`.http` files contain HTTP requests that can be sent from the editor to test an API. The format was inspired by the VS Code [REST Client](https://marketplace.visualstudio.com/items?itemName=humao.rest-client) extension; Visual Studio 2022+ and VS Code (with REST Client) support it, and `.rest` is accepted as an alternative extension. New ASP.NET Core Web API projects include a `<ProjectName>.http` file.

```http
@HostAddress = https://localhost:5001

GET {{HostAddress}}/weatherforecast
Accept: application/json

###

POST {{HostAddress}}/api/todos
Content-Type: application/json

{
  "title": "Buy milk",
  "isComplete": false
}
```

Run the project (`dotnet run`), then click **Send Request** above a request line. Requests are separated by `###`.

## References

* https://learn.microsoft.com/en-us/dotnet/api/system.linq.enumerable.cast
* https://learn.microsoft.com/en-us/aspnet/core/fundamentals/http-logging/
* https://learn.microsoft.com/en-us/dotnet/core/extensions/httpclient-factory
* https://learn.microsoft.com/en-us/aspnet/core/test/http-files
