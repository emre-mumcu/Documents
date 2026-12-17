# bin ve obj Klasörlerinin Konumunu Değiştirmek

.NET projelerinde derleme çıktıları varsayılan olarak proje klasörü altındaki `bin` ve `obj` klasörlerine yazılır. Bu klasörleri proje dışına almak için MSBuild özellikleri kullanılır:

| Özellik | Açıklama |
| --- | --- |
| `BaseOutputPath` | `bin` klasörünün yerini belirler (varsayılan `bin\`). Yapılandırma/TFM alt klasörleri bunun altına eklenir. |
| `OutputPath` | Derlenmiş çıktının (DLL/EXE) tam yolu. Genellikle `BaseOutputPath` ayarlamak yeterlidir. |
| `BaseIntermediateOutputPath` | `obj` klasörünün yerini belirler (varsayılan `obj\`). |
| `MSBuildProjectExtensionsPath` | NuGet restore dosyalarının (`project.assets.json`, `*.nuget.g.props`) yazıldığı yer. Varsayılan olarak `BaseIntermediateOutputPath` değerini alır. |

> **Önemli:** `BaseIntermediateOutputPath` ve `MSBuildProjectExtensionsPath`, SDK içe aktarılmadan **önce** tanımlanmalıdır. Bu yüzden `.csproj` dosyasına yazılmamalı, `Directory.Build.props` (veya aşağıdaki kullanıcı geneli props) dosyasında tanımlanmalıdır. `.csproj` içinde tanımlanırsa `MSB3539` uyarısı alınır ve NuGet restore dosyaları yine `obj` altında oluşur.

Değişikliklerden sonra eski çıktıları temizleyip yeniden derleyin:

```bash
dotnet clean
dotnet build
```

## Yöntem 1: Artifacts Output Layout (.NET 8 ve sonrası, önerilen)

.NET 8 SDK ile gelen *artifacts output layout*, tüm projelerin çıktısını tek bir `artifacts` klasöründe toplar. Solution klasöründe şu komutu çalıştırın:

```bash
dotnet new buildprops --use-artifacts
```

Oluşan `Directory.Build.props`:

```xml
<Project>
  <PropertyGroup>
    <ArtifactsPath>$(MSBuildThisFileDirectory)artifacts</ArtifactsPath>
  </PropertyGroup>
</Project>
```

Çıktılar `artifacts\bin\<Proje>\<yapılandırma>`, `artifacts\obj\<Proje>\...` ve `artifacts\publish\<Proje>\...` altında oluşur. `ArtifactsPath` değerini istediğiniz bir klasöre (örn. `D:\DotNetBuild`) yönlendirebilirsiniz.

## Yöntem 2: Solution Geneli (Directory.Build.props)

Proje dosyalarını tek tek değiştirmeden, solution dosyasının bulunduğu ana dizine `Directory.Build.props` isimli bir dosya oluşturun. MSBuild bu dosyayı alt klasörlerdeki tüm projeler için otomatik yükler.

```xml
<Project>
  <PropertyGroup>
    <!-- Tüm projelerin çıktı klasörü -->
    <BaseOutputPath>D:\DotNetBuild\bin\$(MSBuildProjectName)\</BaseOutputPath>
    <!-- Ara derleme dosyaları -->
    <BaseIntermediateOutputPath>D:\DotNetBuild\obj\$(MSBuildProjectName)\</BaseIntermediateOutputPath>
  </PropertyGroup>
</Project>
```

Yapılandırmaya göre farklı klasörler kullanmak için `Condition` eklenebilir:

```xml
<Project>
  <PropertyGroup Condition="'$(Configuration)'=='Debug'">
    <BaseOutputPath>..\build\debug\bin\$(MSBuildProjectName)\</BaseOutputPath>
  </PropertyGroup>
  <PropertyGroup Condition="'$(Configuration)'=='Release'">
    <BaseOutputPath>..\build\release\bin\$(MSBuildProjectName)\</BaseOutputPath>
  </PropertyGroup>
</Project>
```

> `Configuration` değeri `Directory.Build.props` yüklendiği anda yalnızca komut satırından (`-c Release`) verilmişse doludur; `obj` yolunu yapılandırmaya göre ayırmayın.

## Yöntem 3: Kullanıcı Geneli (Tüm .NET Projeleri)

Windows kullanıcısının derlediği **tüm** .NET projelerinin ortak bir `bin`/`obj` dizinini kullanması için MSBuild'in kullanıcı seviyesindeki `ImportBefore` genişletme mekanizması kullanılabilir. Böylece her proje veya solution için ayrı dosya hazırlamak gerekmez.

1. Merkezi klasörü oluşturun:

    ```text
    D:\DotNetBuild\
        bin\
        obj\
    ```

2. `Win + R` ile şu klasörü açın (yoksa oluşturun):

    ```text
    %LOCALAPPDATA%\Microsoft\MSBuild\Current\Imports\Microsoft.Common.props\ImportBefore
    ```

3. Bu klasöre `RedirectBuildOutput.props` adında bir dosya oluşturun:

    ```xml
    <Project>
      <PropertyGroup>
        <BaseOutputPath>D:\DotNetBuild\bin\$(MSBuildProjectName)\</BaseOutputPath>
        <BaseIntermediateOutputPath>D:\DotNetBuild\obj\$(MSBuildProjectName)\</BaseIntermediateOutputPath>
        <MSBuildProjectExtensionsPath>$(BaseIntermediateOutputPath)</MSBuildProjectExtensionsPath>
      </PropertyGroup>
    </Project>
    ```

> Bu ayar o kullanıcının derlediği tüm projeleri etkiler. Geri almak için dosyayı silmeniz yeterlidir. Farklı adlı iki projede aynı `$(MSBuildProjectName)` varsa çıktılar çakışır.

## Eski bin ve obj Klasörlerini Silmek (PowerShell)

Yalnızca içinde `*.csproj` bulunan (gerçek .NET projesi olan) klasörlerin `bin` ve `obj` klasörlerini hedefler.

Önce silmeden hangi klasörlerin etkileneceğini görün:

```powershell
Get-ChildItem -Path "D:\Projeler" -Filter *.csproj -Recurse | ForEach-Object {
    $projectDir = $_.Directory.FullName
    if (Test-Path "$projectDir\bin") { Write-Host "BIN: $projectDir\bin" }
    if (Test-Path "$projectDir\obj") { Write-Host "OBJ: $projectDir\obj" }
}
```

Liste doğruysa silin:

```powershell
Get-ChildItem -Path "D:\Projeler" -Filter *.csproj -Recurse | ForEach-Object {
    $projectDir = $_.Directory.FullName
    Remove-Item "$projectDir\bin" -Recurse -Force -ErrorAction SilentlyContinue
    Remove-Item "$projectDir\obj" -Recurse -Force -ErrorAction SilentlyContinue
}
```

Tek satır halinde, silinen klasörleri tarih/saat ile log dosyasına yazarak:

```powershell
Get-ChildItem "D:\Projeler" -Filter *.csproj -Recurse | % { "$($_.Directory.FullName)\bin","$($_.Directory.FullName)\obj" | ? { Test-Path $_ } | % { "$(Get-Date -Format 'yyyy-MM-dd HH:mm:ss') - $_" | Add-Content "D:\silinen-bin-obj.log"; Remove-Item $_ -Recurse -Force -ErrorAction SilentlyContinue } }
```

### *.csproj Kontrolü Olmadan

> Dikkat: Bu yöntem adı `bin` veya `obj` olan **tüm** klasörleri bulur (örn. node_modules içindekiler veya .NET dışı projeler).

```powershell
# Önce listeleyin
Get-ChildItem -Path "D:\Projeler" -Directory -Recurse |
    Where-Object { $_.Name -in @("bin", "obj") } |
    Select-Object FullName

# Liste doğruysa silin
Get-ChildItem -Path "D:\Projeler" -Directory -Recurse |
    Where-Object { $_.Name -in @("bin", "obj") } |
    Remove-Item -Recurse -Force
```

Visual Studio projeleri varsayılan klasörde ise yol olarak `"$env:USERPROFILE\source\repos"` kullanılabilir.

## References

* https://learn.microsoft.com/en-us/visualstudio/msbuild/customize-by-directory
* https://learn.microsoft.com/en-us/dotnet/core/sdk/artifacts-output
* https://learn.microsoft.com/en-us/visualstudio/msbuild/common-msbuild-project-properties
