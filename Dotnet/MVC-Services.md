# MVC Service Registration: AddControllers, AddControllersWithViews, AddRazorPages, AddMvc

ASP.NET Core registers the MVC and Razor Pages services with extension methods on `IServiceCollection`. Choose the most specific method, so that only the features the application needs are registered.

| Application | Method |
| --- | --- |
| Web API (RESTful services) | `AddControllers()` |
| MVC (controllers and views) | `AddControllersWithViews()` |
| Razor Pages | `AddRazorPages()` |
| MVC + Razor Pages | `AddControllersWithViews()` and `AddRazorPages()`, or `AddMvc()` |

```csharp
var builder = WebApplication.CreateBuilder(args);

builder.Services.AddControllersWithViews(options =>
{
    options.Filters.Add(new AutoValidateAntiforgeryTokenAttribute());
});

var app = builder.Build();

app.MapDefaultControllerRoute();
// app.MapControllers();   // attribute-routed APIs
// app.MapRazorPages();    // Razor Pages

app.Run();
```

Each method has an overload without parameters (default services) and one that takes an options delegate; see [Delegates](Delegates.md).

## Features of Each Method

| Feature | AddControllers | AddControllersWithViews | AddRazorPages | AddMvc |
| --- | :---: | :---: | :---: | :---: |
| Controllers | ✅ | ✅ | ❌ | ✅ |
| Model binding | ✅ | ✅ | ✅ | ✅ |
| API Explorer | ✅ | ✅ | ❌ | ✅ |
| Authorization | ✅ | ✅ | ✅ | ✅ |
| CORS | ✅ | ✅ | ❌ | ✅ |
| Validation | ✅ | ✅ | ✅ | ✅ |
| Formatter mapping | ✅ | ✅ | ❌ | ✅ |
| Antiforgery | ❌ | ✅ | ✅ | ✅ |
| TempData | ❌ | ✅ | ✅ | ✅ |
| Views | ❌ | ✅ | ❌ | ✅ |
| Razor Pages | ❌ | ❌ | ✅ | ✅ |
| Tag Helpers | ❌ | ✅ | ✅ | ✅ |
| Memory cache | ❌ | ✅ | ✅ | ✅ |

* **Controllers:** handle incoming HTTP requests and return responses.
* **Model binding:** maps route data, query strings, form data and JSON bodies to action parameters or Razor Page models.
* **API Explorer:** provides metadata about the endpoints, used to generate OpenAPI / Swagger documents.
* **Authorization:** checks whether a user may access a resource.
* **CORS:** allows requests from other origins, e.g. a single-page application on another domain.
* **Validation:** checks incoming data against rules (Data Annotations, FluentValidation).
* **Formatter mapping:** selects the response format (JSON, XML).
* **Antiforgery:** protects forms against cross-site request forgery (CSRF).
* **TempData:** keeps data until it is read, typically across one redirect.
* **Views / Razor Pages:** render HTML with Razor; a Razor Page combines the view with its own page model.
* **Tag Helpers:** generate HTML elements on the server (`asp-action`, `asp-for`, ...).
* **Memory cache:** stores frequently used data in memory.

## Using MVC in a Class Library

A class library (`Microsoft.NET.Sdk`) that contains controllers, filters or other ASP.NET Core types must reference the shared framework instead of individual NuGet packages:

```xml
<ItemGroup>
    <FrameworkReference Include="Microsoft.AspNetCore.App" />
</ItemGroup>
```

## References

* https://dotnettutorials.net/lesson/difference-between-addmvc-and-addmvccore-method/
* https://learn.microsoft.com/en-us/aspnet/core/fundamentals/target-aspnetcore
