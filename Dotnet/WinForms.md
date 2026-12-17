# WinForms Arayüz Şablonları

Klasik WinForms görünümünden kurtulmanın birkaç yolu var. Hepsi aynı efor/sonuç dengesinde değil.

## 1. WinForms’ta kalıp tema kütüphanesi kullanmak (en kolay)

* MaterialSkin.2: Google Material Design görünümü verir, ücretsiz ve açık kaynak. Mevcut formları çok değiştirmeden kullanabilirsin.
* ReaLTaiizor: Modern, flat ve koyu temalı hazır kontroller sunar. Ücretsiz ve açık kaynak.
* Krypton Toolkit: Daha kurumsal/Office tarzı bir görünüm verir. Ücretsiz, bakımı iyi.
* Guna.UI2: Çok şık ve yuvarlak köşeli kontrolleri var, ama ücretsiz sürümde sınırlamalar var.
* Syncfusion / DevExpress / Telerik: Çok profesyonel sonuç verir, ama ağırlıklı olarak ücretlidir. Syncfusion’ın topluluk lisansı bireysel kullanım için mümkün.

## 2. WinForms + Blazor WebView (modern görünüm için en iyi yol)

WinForms projesine BlazorWebView ekleyip arayüzü HTML/CSS/Razor ile yazarsın. MudBlazor gibi bir kütüphaneyle web kalitesinde, animasyonlu, koyu/açık temalı bir arayüz elde edersin. Arkada hâlâ .NET kodun ve WinForms çalışır. Web bilgin varsa bu en esnek seçenek.

## 3. Arayüz teknolojisini değiştirmek

* WPF + WPF UI (Fluent / Windows 11 görünümü), MaterialDesignInXAML veya ModernWpf: Tema ve stil desteği WinForms’tan çok daha güçlüdür.
* WinUI 3: En modern Windows görünümü, ama geliştirme deneyimi biraz daha ağır.
* Avalonia UI: WPF’e benzer, çapraz platform, tasarım özgürlüğü yüksek.

## 4. Yerleşik koyu mod

Koyu mod desteği .NET 9 ile deneysel olarak geldi, .NET 10 ile resmî özellik oldu. Tam bir tema değildir ama ek paket gerektirmeden daha modern bir görünüm sağlar:

```cs
// Program.cs - Main içinde, ilk form oluşturulmadan önce
Application.SetColorMode(SystemColorMode.System); // System, Dark veya Classic
```

> .NET 9'da API deneysel olduğu için `WFO5001` uyarısının bastırılması gerekir (`#pragma warning disable WFO5001`).

## MaterialSkin.2

NuGet paketini projene ekle:

```bash
dotnet add package MaterialSkin.2
```

Form1.cs dosyasında form sınıfını Form yerine MaterialForm’dan türet ve temayı tanımla:

```cs
using MaterialSkin;
using MaterialSkin.Controls;

public partial class Form1 : MaterialForm
{
    public Form1()
    {
        InitializeComponent();

        var skinManager = MaterialSkinManager.Instance;
        skinManager.AddFormToManage(this);
        skinManager.Theme = MaterialSkinManager.Themes.DARK; // veya LIGHT
        skinManager.ColorScheme = new ColorScheme(
            Primary.Indigo500,    // ana renk
            Primary.Indigo700,    // koyu ton
            Primary.Indigo100,    // açık ton
            Accent.Pink200,       // vurgu rengi
            TextShade.WHITE);     // yazı rengi
    }
}
```

Designer dosyasına (Form1.Designer.cs) dokunman gerekmez. Birden fazla formun varsa hepsi için aynı işlemi tekrarla (MaterialForm + AddFormToManage). Tema ve renk ayarı Instance üzerinden ortak olduğu için bir kez tanımlaman yeterli.

### Kontroller

Normal kontroller yerine Material ile başlayan karşılıklarını kullan:

| Klasik | MaterialSkin |
| --- | --- |
| Button | MaterialButton |
| TextBox | MaterialTextBox2 |
| Label | MaterialLabel |
| ComboBox | MaterialComboBox |
| CheckBox | MaterialCheckbox |
| ListView | MaterialListView |
| TabControl | MaterialTabControl + MaterialTabSelector |
| Panel | MaterialCard |

Paketi kurduktan sonra bu kontroller araç kutusunda (Toolbox) görünür. Görünmezse araç kutusuna sağ tıkla, Choose Items... de ve MaterialSkin.dll dosyasını ekle.

### Dikkat edilecekler

* DataGridView temalanmaz. Tablo için MaterialListView kullan (Details görünümünde) ya da DataGridView’i renklerini elle ayarlayarak kullan.
* Form üstünde başlık çubuğu için yer ayrıldığından kontrolleri en üstten biraz aşağıya yerleştir.
* Normal WinForms kontrolleri (örn. Button) tema renklerini almaz ve formda yabancı görünür. Mümkün olduğunca hepsini Material karşılıklarıyla değiştir.
* Koyu/açık geçişi çalışma anında da yapabilirsin: skinManager.Theme = MaterialSkinManager.Themes.LIGHT;

## ReaLTaiizor

### Kurulum

```bash
dotnet add package ReaLTaiizor
```

### Temel fikir

ReaLTaiizor’da tek bir tema sistemi yok, çok sayıda hazır tema ailesi var (Material, Metro, Poison, Dream, Hope, Forms vb.). Her ailenin kendi form ve kontrolleri bulunur. En önemli kural: aynı ailenin kontrollerini birlikte kullan, farklı ailelerden karıştırırsan görünüm tutarsız olur.

Yeni başlayanlar için en kolay ve tutarlı olanlar Material ve Poison ailesidir.

### Örnek: Material ailesi ile form

```cs
using ReaLTaiizor.Controls;
using ReaLTaiizor.Forms;

public partial class Form1 : MaterialForm
{
    public Form1()
    {
        InitializeComponent();
    }
}
```

Formu Form yerine MaterialForm’dan türetirsin (ReaLTaiizor.Forms içinde). Sonra Toolbox’tan o ailenin kontrollerini sürükleyip bırakırsın.

Not: Bu ailenin tema yöneticisi ve renk ayarı sınıfları paket sürümüne göre değişebiliyor, o yüzden tam ayar kodunu yazmadan önce paketin GitHub sayfasındaki örnek projeye bakmanı öneririm.

### Kontrolleri ekleme

* NuGet kurulumundan sonra Toolbox’ta ReaLTaiizor grubu görünür (görünmezse Choose Items... > Browse ile ReaLTaiizor.dll ekle).
* Kontroller aile adıyla başlar, örneğin:
    * MaterialButton, MaterialTextBox, MaterialLabel (Material)
    * PoisonButton, PoisonTextBox, PoisonGridView (Poison)
* Sürükle-bırak yap, Properties penceresinden ayarla.

### MaterialSkin.2'den farkı

* Çeşitlilik: Çok daha fazla tema ve kontrol var (örneğin Poison ailesinde temalı bir PoisonGridView bulunur).
* Dağınıklık: Aileler arasında geçiş yapmak ve doğru sınıfı bulmak biraz kafa karıştırabilir. Dokümantasyonu MaterialSkin.2'ye göre daha zayıf.
* Seçim: Sade ve tutarlı bir Material görünüm istiyorsan MaterialSkin.2 daha düzenli. Tablo gibi kontroller için daha fazla seçenek istiyorsan ReaLTaiizor daha esnek.

## References

* https://github.com/leocb/MaterialSkin
* https://github.com/Taiizor/ReaLTaiizor
* https://learn.microsoft.com/en-us/dotnet/desktop/winforms/whats-new/net100
