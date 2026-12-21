# Validate the portable ZIP directory without extraction

. (Join-Path $root 'scripts\LauncherPackage.Common.ps1')
function Entries {
    foreach ($key in (Get-LauncherPackageMap).psbase.Keys) {
        [pscustomobject]@{ FullName=$key; Length=19; ExternalAttributes=0 }
    }
}

Scenario 'Index the exact runtime entries independently of central directory order' {
    $items = @(Entries)
    [array]::Reverse($items)
    $index = Get-LauncherArchiveIndex $items
    Equal $index.Count 12
    Equal $index['scripts/diagnose.ps1'].FullName 'scripts/diagnose.ps1'
}
