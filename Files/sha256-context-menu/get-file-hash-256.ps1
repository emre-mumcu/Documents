param([string]$FilePath)

$hash = (Get-FileHash -LiteralPath $FilePath -Algorithm SHA256).Hash

Set-Clipboard $hash

Add-Type -AssemblyName PresentationFramework
[void][System.Windows.MessageBox]::Show(
    "SHA256 hash panoya kopyalandı.`n`n$hash",
    "Dosya Hash"
)
