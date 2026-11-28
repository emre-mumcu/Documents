# Tüm .NET projelerinin otomatik olarak ortak bir bin/obj dizinini kullanmasını sağlamak

Windows genelinde geçerli olacak merkezi bir MSBuild ayarı ile

MSBuild'in otomatik yüklediği Directory.Build.props mekanizması kullanılarak

1. Merkezi yapılandırma klasörünü oluştur

```
D:\DotNetBuild\
    bin\
    obj\
    config\
```

2. MSBuild'in kullanıcı genelindeki ImportBefore klasörünü kullan. Windows'ta Win + R tuşlarına basıp şu adresi aç:

```
%LOCALAPPDATA%\Microsoft\MSBuild\Current\Imports\Microsoft.Common.props\ImportBefore
```

Buraya şu isimle bir dosya oluştur:

```
RedirectBuildOutput.props
```

İçeriği:

```xml
<Project>
  <PropertyGroup>
    <BaseOutputPath>D:\DotNetBuild\bin\$(MSBuildProjectName)\</BaseOutputPath>

    <BaseIntermediateOutputPath>D:\DotNetBuild\obj\$(MSBuildProjectName)\</BaseIntermediateOutputPath>

    <MSBuildProjectExtensionsPath>$(BaseIntermediateOutputPath)</MSBuildProjectExtensionsPath>
  </PropertyGroup>
</Project>
```

Bu yöntem MSBuild'in kullanıcı seviyesindeki genişletme mekanizmasını kullanır. Böylece her proje için ayrı dosya hazırlamazsın.

# Bireysel .NET projelerinde bin ve obj klasörlerini proje klasörünün dışında oluşturmak

Bunu MSBuild üzerinden merkezi olarak yönetebilirsin. Proje dosyalarını tek tek değiştirmene gerek yok. En pratik yöntem: 

Solution dosyanın bulunduğu ana dizine `Directory.Build.props` isimli bir dosya oluştur.

İçeriği:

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
