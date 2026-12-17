# Creating a NuGet Package

Before you create a NuGet package, set the package metadata in your project file (`MyLibrary.csproj`). Open the project file and add the following elements under the `<Project>` node:

```xml
<Project Sdk="Microsoft.NET.Sdk">

	<PropertyGroup>
		<TargetFramework>net10.0</TargetFramework>
		<IsPackable>true</IsPackable>
		<PackageId>MyCompany.MyLibrary</PackageId>
		<Version>1.0.0</Version>
		<Title>Package Title</Title>
		<Authors>Author Name</Authors>
		<Company>Company Name</Company>
		<Description>Package Description</Description>
		<PackageTags>package;tags</PackageTags>
		<Copyright>Copyright © 2026</Copyright>
		<PackageLicenseExpression>MIT</PackageLicenseExpression>
		<PackageProjectUrl>https://github.com/user/repository</PackageProjectUrl>
		<RepositoryUrl>https://github.com/user/repository.git</RepositoryUrl>
		<PackageReadmeFile>readme.md</PackageReadmeFile>
		<PackageIcon>icon.png</PackageIcon>
	</PropertyGroup>

	<ItemGroup>
		<None Include="icon.png" Pack="true" PackagePath="\" />
		<None Include="readme.md" Pack="true" PackagePath="\" />
	</ItemGroup>

	<!-- Only if the library uses ASP.NET Core types -->
	<ItemGroup>
		<FrameworkReference Include="Microsoft.AspNetCore.App" />
	</ItemGroup>

</Project>
```

* `Version` (or `PackageVersion`) is the package version. It can be overridden on the command line: `dotnet pack -p:Version=1.2.0`.
* The package icon should be a PNG/JPEG of 128x128 pixels.

## Template Packages

A package that contains `dotnet new` templates instead of a library uses a different configuration. The template content (with its `.template.config/template.json`) is packed as content and no build output is included:

```xml
<PropertyGroup>
	<PackageType>Template</PackageType>
	<IncludeContentInPack>true</IncludeContentInPack>
	<IncludeBuildOutput>false</IncludeBuildOutput>
	<EnableDefaultContentItems>false</EnableDefaultContentItems>
	<NoDefaultExcludes>true</NoDefaultExcludes>
</PropertyGroup>

<ItemGroup>
	<Content Include="**\**" Exclude="**\bin\**;**\obj\**;**\.vs\**;**\.git\**" />
	<Content Remove=".gitignore;.gitattributes;.editorconfig" />
</ItemGroup>
```

Install a template package locally with `dotnet new install ./bin/Release/MyCompany.Templates.1.0.0.nupkg`.

## Build and Pack

```bash
dotnet build

# Creates bin/Release/MyCompany.MyLibrary.1.0.0.nupkg
# (.NET 8+ packs in Release configuration by default)
dotnet pack
dotnet pack -c Release -o ./nupkgs
```

## Publish the Package (Optional)

To share your package, publish it to a NuGet repository. Register for a [NuGet.org](https://www.nuget.org/) account and create an API key (Account → API Keys). Keep the key out of source control, for example in an environment variable:

```bash
dotnet nuget push bin/Release/MyCompany.MyLibrary.1.0.0.nupkg --api-key $NUGET_API_KEY --source https://api.nuget.org/v3/index.json
```

To publish to a private NuGet server, replace the URL with the URL of your private repository.

Once your package is published (validation and indexing can take a few minutes), verify it by searching on NuGet.org or by installing it in a different project:

```bash
dotnet add package MyCompany.MyLibrary --version 1.0.0
```

## Automating with VS Code Tasks (Optional)

You can create custom tasks in VS Code to automate these steps (build, pack, push). Create a `.vscode/tasks.json` file in your project:

```json
{
  "version": "2.0.0",
  "tasks": [
    {
      "label": "Build Project",
      "type": "shell",
      "command": "dotnet build",
      "group": "build",
      "problemMatcher": "$msCompile"
    },
    {
      "label": "Pack Project",
      "type": "shell",
      "command": "dotnet pack -c Release",
      "group": "build",
      "problemMatcher": "$msCompile"
    },
    {
      "label": "Publish to NuGet",
      "type": "shell",
      "command": "dotnet nuget push bin/Release/*.nupkg --api-key ${env:NUGET_API_KEY} --source https://api.nuget.org/v3/index.json --skip-duplicate",
      "group": "build",
      "problemMatcher": "$msCompile"
    }
  ]
}
```

Run these tasks from VS Code's **Terminal → Run Task** menu.

## References

* https://learn.microsoft.com/en-us/nuget/create-packages/creating-a-package-dotnet-cli
* https://learn.microsoft.com/en-us/nuget/nuget-org/publish-a-package
* https://learn.microsoft.com/en-us/dotnet/core/tools/custom-templates
