# Google External Login Setup in ASP.NET Core

## Create the App in Google

* Navigate to the [Google API & Services](https://console.cloud.google.com/apis) page of the Google Cloud platform.
* If no project exists, create a new project by selecting the **Create Project** button. To select a different project, select the loaded project's button in the top-left corner of the UI, followed by the project. To add a new project, select the loaded project's button in the top-left corner of the UI, followed by the **New project** button.
* When creating a new project:
	- Enter a Project name.
	- Optionally, select an Organization for the project.
	- Select the **Create** button.

After creating the project, the Dashboard page of the project loads, where it's possible to configure the project.

The prerequisite to creating the credentials is to configure the OAuth consent screen. If the consent isn't configured, there's a prompt to configure the consent screen.

* Select **Configure consent screen** or select **OAuth consent screen** in the sidebar.
* In the OAuth consent screen, select **Get started**.
* Set the **App name** and **User support email**.
* Set the audience type to **External**.
* Add **Contact information** by entering a contact email address.
* Agree to the terms.
* Select **Create**.

Create the client credentials for the app by opening the **Clients** sidebar menu item:

* Select the **Create client** button.
* Select **Web application** as the Application type.
* Enter a **Name** for the client.
* Add an **Authorized redirect URI**. For local testing, use the default address `https://localhost:{PORT}/signin-google`, where the `{PORT}` placeholder is the app's port.
* Select the **Create** button to create the client.
* Save the **Client ID** and **Client secret**, which are used later in the ASP.NET Core app configuration.

**Note**

The URI segment `/signin-google` is set as the default callback of the Google authentication provider. It's possible to change the default callback URI while configuring the Google authentication middleware via the inherited `RemoteAuthenticationOptions.CallbackPath` property.

When deploying the app, either:

* Update the app's redirect URI in the Google Console to the app's deployed redirect URI.
* Create a new Google API registration in the Google Console for the production app with its production redirect URI.

## Create a New Web Application

Create a new folder for your application, create an MVC project and open it in VS Code:

```bash
dotnet new mvc
code .
```

## Store the Google Client ID and Secret

Store sensitive settings, such as the Google client ID and secret values, with the Secret Manager tool. The Secret Manager hides implementation details, such as where and how the values are stored. The values are stored in a JSON file in the local machine's user profile folder:

* Windows: `%APPDATA%\Microsoft\UserSecrets\<user_secrets_id>\secrets.json`
* Linux/macOS: `~/.microsoft/usersecrets/<user_secrets_id>/secrets.json`

1. Enable secret storage:

	```bash
	dotnet user-secrets init
	```

	The command adds a `UserSecretsId` element within a `PropertyGroup` of the project file. By default, the inner text of `UserSecretsId` is a GUID. The inner text is arbitrary, but is unique to the project.

2. Store the client ID and secret with the keys `Authentication:Google:ClientId` and `Authentication:Google:ClientSecret`:

	```bash
	dotnet user-secrets set "Authentication:Google:ClientId" "{CLIENT ID}"
	dotnet user-secrets set "Authentication:Google:ClientSecret" "{CLIENT SECRET}"

	# List / remove secrets
	dotnet user-secrets list
	dotnet user-secrets remove "Authentication:Google:ClientSecret"
	```

	The Secret Manager tool can be used from other directories too. Use the `--project` option to supply the file system path at which the project file exists:

	```bash
	dotnet user-secrets set "Movies:ServiceApiKey" "12345" --project "C:\apps\WebApp1\src\WebApp1"
	```

> **Important:** The `:` separator doesn't work with environment variable hierarchical keys on all platforms (for example, it isn't supported by Bash). The double underscore `__` is supported by all platforms and automatically replaced by a colon `:`. Example: `Authentication__Google__ClientId`.

User secrets are loaded automatically only in the `Development` environment. In production use environment variables or a secret store (e.g. Azure Key Vault).

## Configure the Application

Add the NuGet package:

```bash
dotnet add package Microsoft.AspNetCore.Authentication.Google
```

`Program.cs`:

```cs
using Microsoft.AspNetCore.Authentication.Cookies;
using Microsoft.AspNetCore.Authentication.Google;

var builder = WebApplication.CreateBuilder(args);

builder.Services.AddAuthentication(options =>
{
    options.DefaultScheme = CookieAuthenticationDefaults.AuthenticationScheme;
    options.DefaultChallengeScheme = GoogleDefaults.AuthenticationScheme;
})
.AddCookie()
.AddGoogle(googleOptions =>
{
    googleOptions.ClientId = builder.Configuration["Authentication:Google:ClientId"]!;
    googleOptions.ClientSecret = builder.Configuration["Authentication:Google:ClientSecret"]!;
});

builder.Services.AddControllersWithViews();

var app = builder.Build();

app.UseHttpsRedirection();
app.UseStaticFiles();
app.UseRouting();
app.UseAuthentication();
app.UseAuthorization();

app.MapDefaultControllerRoute();

app.Run();
```

### Alternative: Google.Apis.Auth.AspNetCore3

```bash
dotnet add package Google.Apis.Auth.AspNetCore3
```

```cs
builder.Services.AddAuthentication().AddGoogleOpenIdConnect(googleOptions =>
{
    googleOptions.ClientId = builder.Configuration["Authentication:Google:ClientId"];
    googleOptions.ClientSecret = builder.Configuration["Authentication:Google:ClientSecret"];
});
```

## AccountController

Create `Controllers/AccountController.cs`:

```cs
using Microsoft.AspNetCore.Authentication;
using Microsoft.AspNetCore.Authentication.Cookies;
using Microsoft.AspNetCore.Authentication.Google;
using Microsoft.AspNetCore.Mvc;

public class AccountController : Controller
{
    public IActionResult Login()
    {
        // Redirects to the Google login page
        var properties = new AuthenticationProperties { RedirectUri = Url.Action("GoogleResponse") };
        return Challenge(properties, GoogleDefaults.AuthenticationScheme);
    }

    public async Task<IActionResult> GoogleResponse()
    {
        // Read the user claims after a successful login
        var result = await HttpContext.AuthenticateAsync(CookieAuthenticationDefaults.AuthenticationScheme);

        if (!result.Succeeded || result.Principal is null)
        {
            return RedirectToAction(nameof(Login));
        }

        var claims = result.Principal.Claims.Select(claim => new
        {
            claim.Issuer,
            claim.OriginalIssuer,
            claim.Type,
            claim.Value
        });

        // Save the user to a database or redirect to the home page here
        return Json(claims);
    }

    public async Task<IActionResult> Logout()
    {
        await HttpContext.SignOutAsync(CookieAuthenticationDefaults.AuthenticationScheme);
        return RedirectToAction("Index", "Home");
    }
}
```

## Views/Home/Index.cshtml

```cshtml
@if (User.Identity?.IsAuthenticated == true)
{
    <h3>Hoş geldin, @User.Identity.Name!</h3>
    <a href="/Account/Logout" class="btn btn-danger">Çıkış Yap</a>
}
else
{
    <h3>Lütfen giriş yapın</h3>
    <a href="/Account/Login" class="btn btn-primary">Google ile Giriş Yap</a>
}
```

## References

* https://learn.microsoft.com/en-us/aspnet/core/security/authentication/social/google-logins?view=aspnetcore-10.0
* https://learn.microsoft.com/en-us/aspnet/core/security/app-secrets?view=aspnetcore-10.0&tabs=windows
