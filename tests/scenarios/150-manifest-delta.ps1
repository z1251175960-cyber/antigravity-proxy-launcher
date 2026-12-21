# Compare inventories without opening any filenames from a reference

. (Join-Path $root 'scripts\ReleaseManifest.Common.ps1')
function Row([string]$Key,[object]$Size=1,[string]$Hex=('A'*64)) {
    [pscustomobject]@{path=$Key;bytes=$Size;sha256=$Hex}
}

Scenario 'Recognize an unchanged file list and keep empty detail fields as arrays' {
    $d = Compare-ManifestInventory @((Row 'one')) @((Row 'one')) -IncludePaths
    Equal $d.same $true
    Equal $d.added @()
    Equal $d.removed @()
    Equal $d.changed @()
}
