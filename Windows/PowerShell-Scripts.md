# PowerShell Scripts

## Stop a Process by Name

```powershell
Get-Process MyApp.Web | Stop-Process
Get-Process MyApp.Web -ErrorAction SilentlyContinue | Stop-Process -Force
```

## Create Empty Files from a List

Creates an empty file for every line of `files.txt`. Existing files are not overwritten:

```powershell
Get-Content .\files.txt | Where-Object { $_ -and -not (Test-Path -LiteralPath $_) } | ForEach-Object { New-Item -ItemType File -Path $_ }
```

## Replace Non-ASCII Characters in File Names

Replaces every non-ASCII character (e.g., `ç`, `ş`, `ü`) in file names with `_`.

### One-Liners

```powershell
# Files in a specific folder (no subfolders)
Get-ChildItem -Path "C:\Your\Target\Folder" -File | ForEach-Object { $new=$_.Name -replace '[^\x00-\x7F]','_'; if($_.Name -ne $new){Rename-Item -LiteralPath $_.FullName -NewName $new} }

# Files in the current folder (no subfolders), with log
Get-ChildItem -Path . -File | ForEach-Object { $new=$_.Name -replace '[^\x00-\x7F]','_'; if($_.Name -ne $new){Rename-Item -LiteralPath $_.FullName -NewName $new; "$($_.FullName) -> $new" | Out-File -FilePath .\rename_log.txt -Append } }

# Files AND folders in the current folder and all subfolders, with log
# (-Recurse processes children before renaming their parent folders by sorting the deepest paths first)
Get-ChildItem -Path . -Recurse | Sort-Object { $_.FullName.Length } -Descending | ForEach-Object { $new=$_.Name -replace '[^\x00-\x7F]','_'; if($_.Name -ne $new){Rename-Item -LiteralPath $_.FullName -NewName $new; "$($_.FullName) -> $new" | Out-File -FilePath .\rename_log.txt -Append } }
```

### Script with Conflict Handling

Logs every rename and adds a numeric suffix (`_1`, `_2`, ...) if the new name already exists. `-LiteralPath` makes it safe for names containing `[`, `]` or other wildcard characters. Add `-Recurse` to `Get-ChildItem` to include subfolders.

```powershell
# Set the target folder
$FolderPath = "C:\path\to\folder"

Get-ChildItem -Path $FolderPath -File | ForEach-Object {
    $new = $_.Name -replace '[^\x00-\x7F]', '_'
    if ($_.Name -ne $new) {
        $dir   = $_.DirectoryName
        $base  = [System.IO.Path]::GetFileNameWithoutExtension($new)
        $ext   = [System.IO.Path]::GetExtension($new)
        $final = $new
        $i = 1
        while (Test-Path -LiteralPath (Join-Path $dir $final)) {
            $final = "${base}_$i$ext"
            $i++
        }
        Rename-Item -LiteralPath $_.FullName -NewName $final
        "$($_.FullName) -> $(Join-Path $dir $final)" | Out-File -FilePath .\rename_log.txt -Append
        Write-Host "Renamed: $($_.Name) -> $final"
    }
}
```

SHA-256 hash from the right-click menu: see [SHA256 Context Menu](SHA256-Context-Menu.md).
