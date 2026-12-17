# Entity Framework Core

Join queries are documented in [EFCore-Join.md](EFCore-Join.md).

## Installation

Install the EF Core .NET CLI tools (`dotnet ef`):

```bash
dotnet tool install --global dotnet-ef
dotnet tool update --global dotnet-ef
```

To use EF Core, install the package of the database provider(s) you want to target:

```bash
dotnet add package Microsoft.EntityFrameworkCore.Sqlite
dotnet add package Microsoft.EntityFrameworkCore.SqlServer
dotnet add package Npgsql.EntityFrameworkCore.PostgreSQL
```

Before you can use the EF Core tools on a project, add the `Microsoft.EntityFrameworkCore.Design` package to the **startup project**. It contains the design-time logic (migrations, scaffolding) and is a development dependency.

```bash
# Required for dotnet ef (CLI)
dotnet add package Microsoft.EntityFrameworkCore.Design

# Only required for the Package Manager Console in Visual Studio
# (Add-Migration, Update-Database ...)
dotnet add package Microsoft.EntityFrameworkCore.Tools
```

Keep the version of the tool, the provider and the Design package on the same major version as the runtime (e.g. all `10.0.x`).

## Common Options

| Option | Description |
| --- | --- |
| `-p, --project <PROJECT>` | Project that contains the DbContext (and migrations). Default: current folder. |
| `-s, --startup-project <PROJECT>` | Project that is built and run to create the DbContext (configuration, connection string). Default: current folder. |
| `-c, --context <DBCONTEXT>` | DbContext class to use when the project contains more than one. |
| `-o, --output-dir <PATH>` | Folder for migration files (only for `migrations add`). |

## Code First (Migrations)

```bash
# Add a migration
dotnet ef migrations add Mig0 [-p DataProject] [-s StartupProject] [-c MyDbContext] [-o Migrations/Folder]
dotnet ef migrations add Mig0 -o App_Data/Migrations

# List migrations
dotnet ef migrations list

# Remove the last migration (not applied to the database)
dotnet ef migrations remove

# Apply migrations
dotnet ef database update [-p DataProject] [-s StartupProject]

# Apply / revert to a specific migration
dotnet ef database update Mig0

# Unapply all migrations
dotnet ef database update 0

# Drop the database
dotnet ef database drop

# Generate SQL scripts
dotnet ef migrations script -o script.sql
dotnet ef migrations script Mig0 Mig1 -o script.sql
dotnet ef migrations script --idempotent -o script.sql
dotnet ef migrations script --help
```

To remove all migrations: run `dotnet ef database update 0`, then run `dotnet ef migrations remove` repeatedly (or delete the migrations folder).

## Database First (Scaffolding)

```bash
dotnet ef dbcontext scaffold "Server=.;Database=MyDb;Trusted_Connection=True;TrustServerCertificate=True" \
    Microsoft.EntityFrameworkCore.SqlServer -o Models --context-dir Data -c MyDbContext
```

## Inspecting Generated SQL

```cs
var query = db.Customers.Where(c => c.State == "CA");

// EF Core 5+
string sql = query.ToQueryString();

// Or log all commands
optionsBuilder.LogTo(Console.WriteLine, LogLevel.Information);
```

## Read-only Queries

Use `AsNoTracking()` for queries whose results are not updated; it is faster and uses less memory.

```cs
var customers = await db.Customers.AsNoTracking().ToListAsync();
```

## References

* https://learn.microsoft.com/en-us/ef/core/cli/dotnet
* https://learn.microsoft.com/en-us/ef/core/managing-schemas/migrations/
* https://learn.microsoft.com/en-us/ef/core/managing-schemas/scaffolding/
