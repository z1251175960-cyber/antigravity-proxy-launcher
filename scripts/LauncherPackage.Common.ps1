# Build and verification share the exact portable format. Do not discover
# files recursively: the source tree can also contain private user profiles.
function Get-LauncherPackageMap {
    [ordered]@{
        'LICENSE' = 'LICENSE'
        'README.md' = 'docs/WINDOWS.md'
        'VERSION' = 'VERSION'
        'launcher.example.json' = 'launcher.example.json'
        'scripts/Get-AntigravityProxyStatus.ps1' = 'scripts/Get-AntigravityProxyStatus.ps1'
        'scripts/Get-ShortcutMetadata.ps1' = 'scripts/Get-ShortcutMetadata.ps1'
        'scripts/ProxyDiagnostics.ps1' = 'scripts/ProxyDiagnostics.ps1'
        'scripts/ProxyLauncher.Common.ps1' = 'scripts/ProxyLauncher.Common.ps1'
        'scripts/Start-AntigravityWithCurrentProxy.ps1' = 'scripts/Start-AntigravityWithCurrentProxy.ps1'
        'scripts/diagnose.ps1' = 'scripts/diagnose.ps1'
        'scripts/install-auto.ps1' = 'scripts/install-auto.ps1'
        'scripts/uninstall-auto.ps1' = 'scripts/uninstall-auto.ps1'
    }
}

function Get-LauncherPayloadFile {
    param([string]$Root, [string]$Name)
    $map = Get-LauncherPackageMap
    if ([array]::IndexOf([string[]]@($map.psbase.Keys), $Name) -lt 0) { throw 'Unknown portable package entry.' }
    $relative = $map[$Name]
    $current = $Root
    foreach ($part in $relative.Split('/')) {
        $current = Join-Path $current $part
        try { $item = Get-Item -LiteralPath $current -Force -ErrorAction Stop }
        catch { throw "Missing portable source: $Name" }
        if ($item.Attributes -band [IO.FileAttributes]::ReparsePoint) { throw "Package source cannot use links: $Name" }
    }
    if ($item -isnot [IO.FileInfo]) { throw "Expected a regular package file: $Name" }
    if ($item.Length -le 0 -or $item.Length -gt 2MB) { throw "Package entry outside size limits: $Name" }
    return $item
}

function Get-LauncherArchiveIndex {
    param([AllowEmptyCollection()] [object[]]$Entries)
    $map = Get-LauncherPackageMap
    $byName = [Collections.Generic.Dictionary[string,object]]::new([StringComparer]::Ordinal)
    $total = [long]0
    foreach ($entry in $Entries) {
        $name = $entry.FullName
        if ([array]::IndexOf([string[]]@($map.psbase.Keys), $name) -lt 0) { throw 'Unexpected portable ZIP entry name.' }
        if ($byName.ContainsKey($name)) { throw 'Duplicate portable ZIP entry.' }
        if ($entry.Length -le 0 -or $entry.Length -gt 2MB) { throw 'Invalid portable ZIP entry size.' }
        if ($entry.PSObject.Properties['ExternalAttributes']) {
            $attributes = $entry.ExternalAttributes
            $kind = ($attributes -shr 16) -band 0xf000
            if (($kind -notin 0,0x8000) -or ($attributes -band 0x410)) { throw 'Non-regular portable ZIP entry.' }
        }
        $total += $entry.Length
        if ($total -gt 8MB) { throw 'Portable ZIP payload exceeds size limit.' }
        $byName.Add($name,$entry)
    }
    if ($byName.Count -ne $map.Count) { throw 'Incomplete portable ZIP inventory.' }
    return $byName
}
