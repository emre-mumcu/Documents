# Branching the Middleware Pipeline: Map, MapWhen and UseWhen

Middleware registered **before** any of these calls applies to all requests.

| Method | Branch condition | Rejoins the main pipeline? |
| --- | --- | --- |
| `Map` | Request path starts with the given segment (the segment is removed from `Request.Path`) | No |
| `MapWhen` | Any predicate on `HttpContext` | No |
| `UseWhen` | Any predicate on `HttpContext` | Yes (unless the branch short-circuits) |

## MapWhen

`MapWhen` splits the middleware pipeline into two completely separate branches by specifying a predicate. If the predicate is true, the branch executes; otherwise the following middleware executes. There is no way for both the branch and the following middleware to execute for a single request — it is an either/or case.

For example, `MapWhen` can restrict the static files middleware to requests under a certain path:

```cs
app.MapWhen(
    context => context.Request.Path.StartsWithSegments("/assets"),
    appBuilder => appBuilder.UseStaticFiles());
```

The static files middleware only runs for request paths starting with `/assets` (where the static files are stored). Requests that don't match skip the static files middleware and the next registered middleware runs directly instead.

```cs
app.MapWhen(context => context.Request.Path.StartsWithSegments("/api"), appBuilder =>
{
    appBuilder.UseMiddleware<MiddlewareTwo>();
});
```

> A branch created with `Map`/`MapWhen` is terminal: if no middleware in the branch writes a response, the request ends with `404`.

## UseWhen

The primary difference between `UseWhen` and `MapWhen` is how later (registered below) middleware is executed. Unlike `MapWhen`, `UseWhen` continues to execute later middleware regardless of whether the predicate was true or false.

`UseWhen` is very useful: rather than the middleware itself deciding whether it should execute (for example via configuration), we control it by choosing how we register it. Examples:

* Restrict output caching to anonymous users.
* Add diagnostic headers for a certain IP subnet.
* Handle errors differently for API and MVC actions.
* Exclude certain requests from analytics.

```cs
app.UseWhen(context => context.Request.Path.StartsWithSegments("/api"), appBuilder =>
{
    appBuilder.UseStatusCodePagesWithReExecute("/apierror/{0}");
    appBuilder.UseExceptionHandler("/apierror/500");
});
```

## Map

```cs
app.Map("/health", appBuilder =>
{
    appBuilder.Run(async context => await context.Response.WriteAsync("OK"));
});
```

## References

* https://learn.microsoft.com/en-us/aspnet/core/fundamentals/middleware/#branch-the-middleware-pipeline
